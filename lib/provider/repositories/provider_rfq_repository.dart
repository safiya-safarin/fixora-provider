import 'package:flutter/foundation.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';
import '../../shared/constants/api_list.dart';
import '../models/provider_rfq_models.dart';
import '../services/provider_rfq_preview_data.dart';

/// Repository interface for Provider RFQ operations
abstract class IProviderRfqRepository {
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'});
  Future<ProviderRfqModel> getProviderRfqDetails(String rfqId);
  Future<void> declineRfq(String rfqId, {String? reason});
  Future<ProviderAssignedProjectModel> confirmAvailability(
      ProviderAvailabilitySubmission submission);
}

/// Real implementation of Provider RFQ operations connected to backend API.
/// Incorporates fallback to [ProviderRfqPreviewData] in development/preview mode
/// when backend endpoints are unavailable or return empty lists.
class ProviderRfqRepository implements IProviderRfqRepository {
  final ApiClient _apiClient;

  ProviderRfqRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  // In-memory cache for state transitions during active session
  static final Map<String, ProviderRfqModel> _sessionCache = {};
  static final Set<String> _declinedIds = {};
  static final Map<String, ProviderAssignedProjectModel> _assignedProjects = {};

  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async {
    final List<ProviderRfqModel> backendList = [];

    // 1. Attempt to fetch from confirmed Provider Jobs endpoint
    try {
      final response = await _apiClient.get(
        ApiList.providerJobsApi,
        queryParameters: {'category': 'All', 'page': 1, 'limit': 20},
      );
      final rawList = response is List
          ? response
          : (response is Map<String, dynamic> && response['data'] is List
              ? response['data'] as List
              : (response is Map<String, dynamic> && response['jobs'] is List
                  ? response['jobs'] as List
                  : null));
      if (rawList != null) {
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            final model = ProviderRfqModel.fromJson(item);
            _sessionCache[model.id] = model;
            backendList.add(model);
          }
        }
      }
    } on ApiException catch (e) {
      if (e.statusCode == 403) rethrow;
      debugPrint(
        'Provider RFQ fetch from backend: $e (handling according to backend availability)',
      );
    } catch (e) {
      debugPrint('Provider RFQ fetch from backend: $e (handling according to backend availability)');
    }

    // 2. Add any non-preview session-cached items not yet declined
    for (final cached in _sessionCache.values) {
      if (!_declinedIds.contains(cached.id) &&
          !backendList.any((r) => r.id == cached.id) &&
          !ProviderRfqPreviewData.isPreviewId(cached.id)) {
        backendList.add(cached);
      }
    }

    // 3. If real backend records are present, use real records exclusively
    if (backendList.isNotEmpty) {
      if (tab == 'new') {
        return backendList.where((r) {
          return !_declinedIds.contains(r.id) &&
              !_assignedProjects.containsKey(r.id) &&
              r.status != ProviderRfqStatus.declined &&
              r.status != ProviderRfqStatus.assigned;
        }).toList();
      } else {
        return backendList.where((r) {
          return !_declinedIds.contains(r.id) &&
              (r.status == ProviderRfqStatus.pending ||
                  r.status == ProviderRfqStatus.accepted ||
                  _assignedProjects.containsKey(r.id));
        }).toList();
      }
    }

    // 4. When backend records are not available, use local preview data in preview mode
    if (ProviderRfqPreviewData.isPreviewEnabled) {
      final previewList = ProviderRfqPreviewData.getPreviewRfqs(tab: tab);
      final filtered = <ProviderRfqModel>[];
      for (final rfq in previewList) {
        if (_declinedIds.contains(rfq.id)) continue;
        final current = _sessionCache[rfq.id] ?? rfq;

        if (tab == 'new') {
          if (!_assignedProjects.containsKey(current.id) &&
              current.status != ProviderRfqStatus.declined &&
              current.status != ProviderRfqStatus.assigned) {
            filtered.add(current);
          }
        } else {
          if (_assignedProjects.containsKey(current.id) ||
              current.status == ProviderRfqStatus.pending ||
              current.status == ProviderRfqStatus.accepted) {
            filtered.add(current);
          }
        }
      }
      return filtered;
    }

    return [];
  }

  @override
  Future<ProviderRfqModel> getProviderRfqDetails(String rfqId) async {
    if (_sessionCache.containsKey(rfqId)) {
      return _sessionCache[rfqId]!;
    }

    // Attempt backend fetch from Provider job details endpoint
    try {
      final response = await _apiClient.get(ApiList.providerJobDetailsApi(rfqId));
      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty && (raw['id'] != null || raw['_id'] != null)) {
          final model = ProviderRfqModel.fromJson(raw);
          _sessionCache[model.id] = model;
          return model;
        }
      }
    } catch (e) {
      debugPrint('Provider RFQ details fetch failed: $e');
    }

    // Fallback to preview data if preview mode is enabled
    if (ProviderRfqPreviewData.isPreviewEnabled) {
      final preview = ProviderRfqPreviewData.findPreviewRfq(rfqId) ??
          ProviderRfqPreviewData.previewRfqs.first.copyWith(id: rfqId);
      _sessionCache[preview.id] = preview;
      return preview;
    }

    throw Exception('RFQ details could not be found for ID: $rfqId');
  }

  @override
  Future<void> declineRfq(String rfqId, {String? reason}) async {
    _declinedIds.add(rfqId);

    // Call confirmed backend decline job endpoint if available
    try {
      await _apiClient.post(
        ApiList.providerDeclineJobApi(rfqId),
        data: reason != null ? {'reason': reason} : null,
      );
    } catch (e) {
      debugPrint('Server decline note: $e (declined locally in session)');
    }

    // Update in-memory session cache
    final old = _sessionCache[rfqId] ??
        (ProviderRfqPreviewData.isPreviewEnabled
            ? ProviderRfqPreviewData.findPreviewRfq(rfqId)
            : null);

    if (old != null) {
      _sessionCache[rfqId] = ProviderRfqModel(
        id: old.id,
        title: old.title,
        service: old.service,
        location: old.location,
        clientCompany: old.clientCompany,
        estimatedValue: old.estimatedValue,
        currency: old.currency,
        duration: old.duration,
        priority: old.priority,
        timeRemaining: old.timeRemaining,
        status: ProviderRfqStatus.declined,
        description: old.description,
        sitePhotos: old.sitePhotos,
        requirements: old.requirements,
        attachments: old.attachments,
        sentAt: old.sentAt,
      );
    }
  }

  @override
  Future<ProviderAssignedProjectModel> confirmAvailability(
      ProviderAvailabilitySubmission submission) async {
    try {
      final response = await _apiClient.post(
        ApiList.providerAcceptJobApi(submission.rfqId),
        data: submission.toJson(),
      );

      if (response is Map<String, dynamic> &&
          (response['success'] == true || response['data'] != null)) {
        final payload = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        final assigned = ProviderAssignedProjectModel.fromJson(payload);
        _assignedProjects[submission.rfqId] = assigned;
        return assigned;
      }
    } catch (e) {
      debugPrint('Confirm availability backend call: $e');
      if (!ProviderRfqPreviewData.isPreviewEnabled &&
          !ProviderRfqPreviewData.isPreviewId(submission.rfqId)) {
        rethrow;
      }
    }

    // Fallback in preview mode
    if (ProviderRfqPreviewData.isPreviewEnabled ||
        ProviderRfqPreviewData.isPreviewId(submission.rfqId)) {
      final preview = ProviderRfqPreviewData.findPreviewRfq(submission.rfqId);
      final dateStr =
          '${submission.startDate.day} ${_monthName(submission.startDate.month)} ${submission.startDate.year}';
      final assigned = ProviderAssignedProjectModel(
        projectId: submission.rfqId.replaceFirst('rfq-', 'proj-'),
        projectName: preview?.title ?? 'Office Cleaning Services',
        clientName: preview?.clientCompany ?? 'ABC Hotel Group',
        startDate: dateStr,
        completionDate: submission.estimatedCompletion,
        assignedTeam: 'ABC Facility Services Ltd.',
      );
      _assignedProjects[submission.rfqId] = assigned;

      final old = _sessionCache[submission.rfqId] ?? preview;
      if (old != null) {
        _sessionCache[submission.rfqId] = ProviderRfqModel(
          id: old.id,
          title: old.title,
          service: old.service,
          location: old.location,
          clientCompany: old.clientCompany,
          estimatedValue: old.estimatedValue,
          currency: old.currency,
          duration: old.duration,
          priority: old.priority,
          timeRemaining: old.timeRemaining,
          status: ProviderRfqStatus.assigned,
          description: old.description,
          sitePhotos: old.sitePhotos,
          requirements: old.requirements,
          attachments: old.attachments,
          sentAt: old.sentAt,
        );
      }
      return assigned;
    }

    throw Exception('Backend availability confirmation is currently unavailable.');
  }

  static String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return 'Aug';
  }

  /// Helper for testing to inject preloaded RFQ records into the session
  static void seedSessionRfqs(List<ProviderRfqModel> rfqs) {
    for (final rfq in rfqs) {
      _sessionCache[rfq.id] = rfq;
    }
  }

  /// Reset session cache for test isolation
  static void clearSession() {
    _sessionCache.clear();
    _declinedIds.clear();
    _assignedProjects.clear();
  }
}

