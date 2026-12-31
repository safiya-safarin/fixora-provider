import 'package:flutter/foundation.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';
import '../api/provider_api_service.dart';
import '../models/provider_project_model.dart';
import '../services/provider_project_preview_data.dart';
import 'provider_execution_repository.dart';

/// Repository interface for Provider Projects module
abstract class IProviderProjectRepository {
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  });

  Future<ProviderProjectModel> getProjectDetails(String projectId);

  Future<ProviderProjectModel> startJob(String projectId);

  Future<Map<String, int>> getProjectSummaryCounts();
}

/// Real implementation connected to the backend Provider Project API via [ProviderApiService].
/// Incorporates fallback to [ProviderProjectPreviewData] in development/preview mode
/// when backend endpoints are unavailable or return empty lists.
class ProviderProjectRepository implements IProviderProjectRepository {
  final ProviderApiService _apiService;

  ProviderProjectRepository({
    ApiClient? apiClient,
    ProviderApiService? apiService,
  }) : _apiService = apiService ?? ProviderApiService(client: apiClient);

  static final Map<String, ProviderProjectModel> _sessionCache = {};

  static Map<String, ProviderProjectModel> get sessionCache => _sessionCache;

  static ProviderProjectStatus? getProjectStatus(String projectId) {
    return _sessionCache[projectId]?.status;
  }

  static void updateCachedProjectStatus(
    String projectId,
    ProviderProjectStatus status, {
    int? progressPercentage,
  }) {
    final existing = _sessionCache[projectId];
    if (existing != null) {
      _sessionCache[projectId] = existing.copyWith(
        status: status,
        progressPercentage: progressPercentage ?? existing.progressPercentage,
      );
    }
  }

  String? _statusParamForTab(ProviderProjectTab tab) {
    switch (tab) {
      case ProviderProjectTab.all:
        return null;
      case ProviderProjectTab.active:
        return 'in_progress';
      case ProviderProjectTab.upcoming:
        return 'upcoming';
      case ProviderProjectTab.completed:
        return 'completed';
    }
  }

  List<ProviderProjectModel> _filterByTab(
    List<ProviderProjectModel> list,
    ProviderProjectTab tab,
  ) {
    switch (tab) {
      case ProviderProjectTab.all:
        return list;
      case ProviderProjectTab.active:
        return list
            .where(
              (p) =>
                  p.status == ProviderProjectStatus.inProgress ||
                  p.status == ProviderProjectStatus.onHold,
            )
            .toList();
      case ProviderProjectTab.upcoming:
        return list
            .where((p) => p.status == ProviderProjectStatus.upcoming)
            .toList();
      case ProviderProjectTab.completed:
        return list
            .where((p) => p.status == ProviderProjectStatus.completed)
            .toList();
    }
  }

  @override
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) async {
    final List<ProviderProjectModel> backendList = [];

    // 1. Attempt to fetch from backend provider projects endpoint with optional status param
    try {
      final response = await _apiService.getProjects(
        status: _statusParamForTab(tab),
      );
      final rawList = response is List
          ? response
          : (response is Map<String, dynamic> && response['data'] is List
              ? response['data'] as List
              : (response is Map<String, dynamic> &&
                      response['projects'] is List
                  ? response['projects'] as List
                  : null));
      if (rawList != null) {
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            final model = ProviderProjectModel.fromJson(item);
            _sessionCache[model.id] = model;
            backendList.add(model);
          }
        }
      }
    } on ApiException catch (e) {
      if (e.statusCode == 403) rethrow;
      debugPrint(
        'Provider projects fetch from backend: $e (handling according to backend availability)',
      );
    } catch (e) {
      debugPrint(
        'Provider projects fetch from backend: $e (handling according to backend availability)',
      );
    }

    // 2. Merge any non-preview session-cached projects matching the requested tab
    for (final cached in _sessionCache.values) {
      if (!backendList.any((p) => p.id == cached.id) &&
          !ProviderProjectPreviewData.isPreviewId(cached.id)) {
        backendList.add(cached);
      }
    }

    // 3. If real backend records are present, filter and return them
    if (backendList.isNotEmpty) {
      return _filterByTab(backendList, tab);
    }

    // 4. When backend records are not available, use local preview data in preview mode
    if (ProviderProjectPreviewData.isPreviewEnabled) {
      final previewList = ProviderProjectPreviewData.getPreviewProjects(tab: tab);
      return previewList.map((p) => _sessionCache[p.id] ?? p).toList();
    }

    return [];
  }

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async {
    // When preview/demo mode is enabled, resolve immediately without network latency
    if (ProviderProjectPreviewData.isPreviewEnabled ||
        ProviderProjectPreviewData.isPreviewId(projectId)) {
      if (_sessionCache.containsKey(projectId)) {
        return _sessionCache[projectId]!;
      }
      final preview = ProviderProjectPreviewData.findPreviewProject(projectId) ??
          ProviderProjectPreviewData.previewProjects.first.copyWith(id: projectId);
      _sessionCache[preview.id] = preview;
      return preview;
    }

    // Attempt backend fetch in production mode
    try {
      final response = await _apiService.getProjectDetails(projectId);
      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty && raw['id'] != null) {
          final model = ProviderProjectModel.fromJson(raw);
          _sessionCache[model.id] = model;
          return model;
        }
      }
    } catch (e) {
      debugPrint('Provider project details fetch failed: $e');
    }

    if (_sessionCache.containsKey(projectId)) {
      return _sessionCache[projectId]!;
    }

    throw Exception('Project details could not be found for ID: $projectId');
  }

  @override
  Future<ProviderProjectModel> startJob(String projectId) async {
    // If preview/demo mode is enabled, perform local simulation
    if (ProviderProjectPreviewData.isPreviewEnabled ||
        ProviderProjectPreviewData.isPreviewId(projectId)) {
      final current = _sessionCache[projectId] ??
          ProviderProjectPreviewData.findPreviewProject(projectId);

      if (current != null) {
        final updated = current.copyWith(
          status: ProviderProjectStatus.inProgress,
          progressPercentage: current.progressPercentage ?? 10,
          startDate: DateTime.now(),
        );
        _sessionCache[projectId] = updated;
        ProviderExecutionRepository.markSessionStarted(projectId);
        return updated;
      }
    }

    // Call backend start work endpoint via ProviderApiService
    try {
      final response = await _apiService.startWork(projectId);

      if (response is Map<String, dynamic>) {
        final data = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;

        if (data.isNotEmpty) {
          final parsed = ProviderProjectModel.fromJson(data);
          final updated =
              parsed.id.isEmpty ? parsed.copyWith(id: projectId) : parsed;
          _sessionCache[projectId] = updated;
          _sessionCache[updated.id] = updated;
          ProviderExecutionRepository.markSessionStarted(
            projectId,
            sessionData: data,
          );
          if (updated.id != projectId) {
            ProviderExecutionRepository.markSessionStarted(
              updated.id,
              sessionData: data,
            );
          }
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Start Job backend call failed: $e');
      rethrow;
    }

    throw Exception('Start Job operation failed on backend.');
  }

  @override
  Future<Map<String, int>> getProjectSummaryCounts() async {
    final all = await getProjects(tab: ProviderProjectTab.all);
    final inProgressCount = all
        .where(
          (p) =>
              p.status == ProviderProjectStatus.inProgress ||
              p.status == ProviderProjectStatus.onHold,
        )
        .length;
    final upcomingCount =
        all.where((p) => p.status == ProviderProjectStatus.upcoming).length;
    final completedCount =
        all.where((p) => p.status == ProviderProjectStatus.completed).length;

    return {
      'inProgress': inProgressCount,
      'upcoming': upcomingCount,
      'finished': completedCount,
      'total': all.length,
    };
  }

  /// Helper to seed preloaded project records into session for testing
  static void seedSessionProjects(List<ProviderProjectModel> projects) {
    for (final p in projects) {
      _sessionCache[p.id] = p;
    }
  }

  /// Reset session cache for clean test isolation
  static void clearSession() {
    _sessionCache.clear();
  }
}
