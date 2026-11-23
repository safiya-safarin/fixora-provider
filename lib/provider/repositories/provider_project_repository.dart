import 'package:flutter/foundation.dart';
import '../../shared/api/api_client.dart';
import '../../shared/constants/api_list.dart';
import '../models/provider_project_model.dart';
import '../services/provider_project_preview_data.dart';

/// Repository interface for Provider Projects module
abstract class IProviderProjectRepository {
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  });

  Future<ProviderProjectModel> getProjectDetails(String projectId);

  Future<ProviderProjectModel> startJob(String projectId);

  Future<Map<String, int>> getProjectSummaryCounts();
}

/// Real implementation connected to the backend Provider Project API.
/// Incorporates fallback to [ProviderProjectPreviewData] in development/preview mode
/// when backend endpoints are unavailable or return empty lists.
class ProviderProjectRepository implements IProviderProjectRepository {
  final ApiClient _apiClient;

  ProviderProjectRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  static final Map<String, ProviderProjectModel> _sessionCache = {};

  static Map<String, ProviderProjectModel> get sessionCache => _sessionCache;

  static ProviderProjectStatus? getProjectStatus(String projectId) {
    return _sessionCache[projectId]?.status;
  }

  @override
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) async {
    final List<ProviderProjectModel> backendList = [];

    // 1. Attempt to fetch from backend provider projects endpoint
    try {
      final response = await _apiClient.get('${ApiList.baseUrl}/api/provider/projects');
      if (response != null &&
          response['success'] == true &&
          response['data'] is List) {
        for (final item in response['data']) {
          if (item is Map<String, dynamic>) {
            final model = ProviderProjectModel.fromJson(item);
            _sessionCache[model.id] = model;
            backendList.add(model);
          }
        }
      }
    } catch (e) {
      debugPrint('Provider projects fetch from backend: $e (handling according to backend availability)');
    }

    // 2. Merge any non-preview session-cached projects not yet in list
    for (final cached in _sessionCache.values) {
      if (!backendList.any((p) => p.id == cached.id) &&
          !ProviderProjectPreviewData.isPreviewId(cached.id)) {
        backendList.add(cached);
      }
    }

    // 3. If real backend records are present, use real records exclusively
    if (backendList.isNotEmpty) {
      switch (tab) {
        case ProviderProjectTab.all:
          return backendList;
        case ProviderProjectTab.active:
          return backendList
              .where((p) =>
                  p.status == ProviderProjectStatus.inProgress ||
                  p.status == ProviderProjectStatus.onHold)
              .toList();
        case ProviderProjectTab.upcoming:
          return backendList
              .where((p) => p.status == ProviderProjectStatus.upcoming)
              .toList();
        case ProviderProjectTab.completed:
          return backendList
              .where((p) => p.status == ProviderProjectStatus.completed)
              .toList();
      }
    }

    // 4. When backend records are not available, use local preview data in preview mode
    if (ProviderProjectPreviewData.isPreviewEnabled) {
      final previewList = ProviderProjectPreviewData.getPreviewProjects(tab: tab);
      // Merge with any session-cached modifications (e.g. if startJob was called on a preview project)
      return previewList.map((p) => _sessionCache[p.id] ?? p).toList();
    }

    return [];
  }

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async {
    if (_sessionCache.containsKey(projectId)) {
      return _sessionCache[projectId]!;
    }

    // When preview/demo mode is enabled, resolve immediately without network latency
    if (ProviderProjectPreviewData.isPreviewEnabled ||
        ProviderProjectPreviewData.isPreviewId(projectId)) {
      final preview = ProviderProjectPreviewData.findPreviewProject(projectId) ??
          ProviderProjectPreviewData.previewProjects.first.copyWith(id: projectId);
      _sessionCache[preview.id] = preview;
      return preview;
    }

    // Attempt backend fetch in production mode
    try {
      final response =
          await _apiClient.get('${ApiList.baseUrl}/api/provider/projects/$projectId');
      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final model = ProviderProjectModel.fromJson(
            response['data'] as Map<String, dynamic>);
        _sessionCache[model.id] = model;
        return model;
      }
    } catch (e) {
      debugPrint('Provider project details fetch failed: $e');
    }

    throw Exception('Project details could not be found for ID: $projectId');
  }

  @override
  Future<ProviderProjectModel> startJob(String projectId) async {
    // If preview/demo mode is enabled, perform purely local simulation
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
        return updated;
      }
    }

    // Call backend start job endpoint in production mode
    try {
      final response = await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/start',
        data: {'startedAt': DateTime.now().toIso8601String()},
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : null;

        if (data != null) {
          final updated = ProviderProjectModel.fromJson(data);
          _sessionCache[updated.id] = updated;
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
        .where((p) =>
            p.status == ProviderProjectStatus.inProgress ||
            p.status == ProviderProjectStatus.onHold)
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

