import 'package:flutter/foundation.dart';
import '../../shared/api/api_client.dart';
import '../../shared/constants/api_list.dart';
import '../models/provider_execution_models.dart';
import '../models/provider_project_model.dart';
import 'provider_project_repository.dart';

/// Repository interface for Provider Project Execution, Completion, and Payment Workflow
abstract class IProviderExecutionRepository {
  Future<ProviderProjectModel> getProject(String projectId);

  Future<ProviderWorkSessionModel> startWork(String projectId);

  Future<ProviderWorkSessionModel?> getActiveSession(String projectId);

  Future<ProviderProjectActivityModel> uploadPhoto(
      String projectId, String filePath);

  Future<ProviderProjectActivityModel> addNote(String projectId, String note);

  Future<ProviderProjectMaterialModel> addMaterial(
      String projectId, ProviderProjectMaterialModel material);

  Future<ProviderProjectActivityModel> reportIssue(
      String projectId, String title, String description);

  Future<List<ProviderProjectActivityModel>> getActivities(String projectId);

  Future<ProviderCompletionReportModel> completeWork(String projectId);

  Future<ProviderCompletionReportModel> getCompletionReport(String projectId);

  Future<ProviderCompletionReportModel> submitVerification(
      String projectId, ProviderCompletionReportModel report);

  Future<ProviderPaymentStatusModel> requestPayment(
      ProviderPaymentRequestModel request);

  Future<ProviderPaymentStatusModel> getPaymentStatus(String projectId);
}

/// Concrete implementation communicating with backend endpoints and managing local session states
class ProviderExecutionRepository implements IProviderExecutionRepository {
  final ApiClient _apiClient;
  final IProviderProjectRepository _projectRepo;

  ProviderExecutionRepository({
    ApiClient? apiClient,
    IProviderProjectRepository? projectRepo,
  })  : _apiClient = apiClient ?? ApiClient(),
        _projectRepo = projectRepo ?? ProviderProjectRepository();

  // In-memory session caches to preserve state during navigation
  static final Map<String, ProviderWorkSessionModel> _sessionCache = {};
  static final Map<String, List<ProviderProjectActivityModel>> _activitiesCache =
      {};
  static final Map<String, List<ProviderProjectMaterialModel>> _materialsCache =
      {};
  static final Map<String, ProviderCompletionReportModel> _completionCache = {};
  static final Map<String, ProviderPaymentStatusModel> _paymentStatusCache = {};

  static void clearSession() {
    _sessionCache.clear();
    _activitiesCache.clear();
    _materialsCache.clear();
    _completionCache.clear();
    _paymentStatusCache.clear();
  }

  @override
  Future<ProviderProjectModel> getProject(String projectId) async {
    return _projectRepo.getProjectDetails(projectId);
  }

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async {
    if (_sessionCache.containsKey(projectId)) {
      return _sessionCache[projectId]!;
    }

    DateTime startedAt = DateTime.now();

    try {
      final response = await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/start-work',
        data: {'startedAt': startedAt.toIso8601String()},
      );

      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final session = ProviderWorkSessionModel.fromJson(
            response['data'] as Map<String, dynamic>);
        _sessionCache[projectId] = session;
        _addInitialActivity(projectId, session.startedAt);
        return session;
      }
    } catch (e) {
      debugPrint(
          'Start work backend call: $e (local work session created for continuity)');
    }

    final session = ProviderWorkSessionModel(
      projectId: projectId,
      sessionId: 'SES-${DateTime.now().millisecondsSinceEpoch}',
      startedAt: startedAt,
      sessionLocation: '124 Victoria St, London, SW1E 5JL',
    );
    _sessionCache[projectId] = session;
    _addInitialActivity(projectId, startedAt);
    return session;
  }

  void _addInitialActivity(String projectId, DateTime startedAt) {
    final list = _activitiesCache.putIfAbsent(projectId, () => []);
    if (!list.any((a) => a.type == 'start')) {
      list.insert(
        0,
        ProviderProjectActivityModel(
          id: 'ACT-START-${DateTime.now().millisecondsSinceEpoch}',
          projectId: projectId,
          title: 'Work started by team',
          description: 'Session initiated from 124 Victoria St',
          timestamp: startedAt,
          type: 'start',
        ),
      );
    }
  }

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async {
    if (_sessionCache.containsKey(projectId)) {
      return _sessionCache[projectId];
    }
    return null;
  }

  @override
  Future<ProviderProjectActivityModel> uploadPhoto(
      String projectId, String filePath) async {
    final activity = ProviderProjectActivityModel(
      id: 'ACT-PHOTO-${DateTime.now().millisecondsSinceEpoch}',
      projectId: projectId,
      title: 'Provider uploaded 1 photo',
      description: 'Site progress photo recorded',
      timestamp: DateTime.now(),
      type: 'photo',
      attachments: [filePath],
    );

    try {
      await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/photos',
        data: activity.toJson(),
      );
    } catch (e) {
      debugPrint('Upload photo backend call: $e');
    }

    _activitiesCache.putIfAbsent(projectId, () => []).insert(0, activity);
    return activity;
  }

  @override
  Future<ProviderProjectActivityModel> addNote(
      String projectId, String note) async {
    final activity = ProviderProjectActivityModel(
      id: 'ACT-NOTE-${DateTime.now().millisecondsSinceEpoch}',
      projectId: projectId,
      title: 'Note added by provider',
      description: note,
      timestamp: DateTime.now(),
      type: 'note',
    );

    try {
      await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/notes',
        data: {'note': note},
      );
    } catch (e) {
      debugPrint('Add note backend call: $e');
    }

    _activitiesCache.putIfAbsent(projectId, () => []).insert(0, activity);
    return activity;
  }

  @override
  Future<ProviderProjectMaterialModel> addMaterial(
      String projectId, ProviderProjectMaterialModel material) async {
    try {
      await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/materials',
        data: material.toJson(),
      );
    } catch (e) {
      debugPrint('Add material backend call: $e');
    }

    _materialsCache.putIfAbsent(projectId, () => []).add(material);

    final activity = ProviderProjectActivityModel(
      id: 'ACT-MAT-${DateTime.now().millisecondsSinceEpoch}',
      projectId: projectId,
      title: 'Material recorded: ${material.name}',
      description:
          'Quantity: ${material.quantity.toStringAsFixed(1)} ${material.unit}',
      timestamp: DateTime.now(),
      type: 'material',
    );
    _activitiesCache.putIfAbsent(projectId, () => []).insert(0, activity);

    return material;
  }

  @override
  Future<ProviderProjectActivityModel> reportIssue(
      String projectId, String title, String description) async {
    final activity = ProviderProjectActivityModel(
      id: 'ACT-ISSUE-${DateTime.now().millisecondsSinceEpoch}',
      projectId: projectId,
      title: 'Issue reported: $title',
      description: description,
      timestamp: DateTime.now(),
      type: 'issue',
    );

    try {
      await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/issues',
        data: {'title': title, 'description': description},
      );
    } catch (e) {
      debugPrint('Report issue backend call: $e');
    }

    _activitiesCache.putIfAbsent(projectId, () => []).insert(0, activity);
    return activity;
  }

  @override
  Future<List<ProviderProjectActivityModel>> getActivities(
      String projectId) async {
    return _activitiesCache[projectId] ?? [];
  }

  @override
  Future<ProviderCompletionReportModel> completeWork(String projectId) async {
    final session = _sessionCache[projectId];
    final duration = session != null ? session.formattedElapsed : '5h 45m';

    final report = ProviderCompletionReportModel(
      projectId: projectId,
      durationText: duration,
      teamCount: 3,
      tasksPercentage: 100,
      photoUrls: [
        'assets/images/job_clean_1.jpg',
        'assets/images/job_clean_2.jpg',
        'assets/images/job_clean_3.jpg',
        'assets/images/job_clean_4.jpg',
      ],
      providerNotes:
          'Full deep clean completed as per requirements. All areas inspected and verified. Special attention was given to the high-traffic lobby area and glass partitions.',
      submittedAt: DateTime.now(),
      status: 'pending_verification',
    );

    try {
      final response = await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/complete-work',
        data: report.toJson(),
      );

      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final parsed = ProviderCompletionReportModel.fromJson(
            response['data'] as Map<String, dynamic>);
        _completionCache[projectId] = parsed;
        return parsed;
      }
    } catch (e) {
      debugPrint('Complete work backend call: $e');
    }

    _completionCache[projectId] = report;
    return report;
  }

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(
      String projectId) async {
    if (_completionCache.containsKey(projectId)) {
      return _completionCache[projectId]!;
    }
    return completeWork(projectId);
  }

  @override
  Future<ProviderCompletionReportModel> submitVerification(
      String projectId, ProviderCompletionReportModel report) async {
    try {
      final response = await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/projects/$projectId/submit-verification',
        data: report.toJson(),
      );

      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final parsed = ProviderCompletionReportModel.fromJson(
            response['data'] as Map<String, dynamic>);
        _completionCache[projectId] = parsed;
        return parsed;
      }
    } catch (e) {
      debugPrint('Submit verification backend call: $e');
      rethrow;
    }

    final updated = ProviderCompletionReportModel(
      projectId: report.projectId,
      durationText: report.durationText,
      teamCount: report.teamCount,
      tasksPercentage: report.tasksPercentage,
      photoUrls: report.photoUrls,
      providerNotes: report.providerNotes,
      submittedAt: DateTime.now(),
      status: 'pending_verification',
    );
    _completionCache[projectId] = updated;
    return updated;
  }

  @override
  Future<ProviderPaymentStatusModel> requestPayment(
      ProviderPaymentRequestModel request) async {
    final status = ProviderPaymentStatusModel(
      projectId: request.projectId,
      projectName: 'ABC Business Centre',
      invoiceNumber: request.invoiceNumber,
      requestDate: request.invoiceDate,
      amountRequested: request.amountRequested,
      totalProjectAmount: request.totalProjectAmount,
      advanceReceived: request.advanceReceived,
      remainingPayment: request.remainingBalance,
      status: 'Pending',
      timeline: [
        ProviderTimelineStageModel(
          title: 'Work Completed',
          subtitle: 'Verified by Site Supervisor',
          date: DateTime(2026, 10, 28),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Evaluation Approved',
          subtitle: 'Quality check passed',
          date: DateTime(2026, 11, 2),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Requested',
          subtitle: 'Invoice submitted for processing',
          date: DateTime(2026, 11, 10),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Processing',
          subtitle: 'Awaiting Treasury department release',
          date: null,
          stageStatus: 'inProgress',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Received',
          subtitle: 'Funds credited to your account',
          date: null,
          stageStatus: 'pending',
        ),
      ],
      invoiceDownloadUrl: request.invoiceFilePath,
    );

    try {
      final response = await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/payments/request',
        data: request.toJson(),
      );

      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final parsed = ProviderPaymentStatusModel.fromJson(
            response['data'] as Map<String, dynamic>);
        _paymentStatusCache[request.projectId] = parsed;
        return parsed;
      }
    } catch (e) {
      debugPrint('Request payment backend call: $e');
      rethrow;
    }

    _paymentStatusCache[request.projectId] = status;
    return status;
  }

  @override
  Future<ProviderPaymentStatusModel> getPaymentStatus(String projectId) async {
    if (_paymentStatusCache.containsKey(projectId)) {
      return _paymentStatusCache[projectId]!;
    }

    try {
      final response = await _apiClient.get(
        '${ApiList.baseUrl}/api/provider/payments/$projectId/status',
      );

      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final parsed = ProviderPaymentStatusModel.fromJson(
            response['data'] as Map<String, dynamic>);
        _paymentStatusCache[projectId] = parsed;
        return parsed;
      }
    } catch (e) {
      debugPrint('Get payment status backend call: $e');
    }

    // Default timeline status matching reference
    final status = ProviderPaymentStatusModel(
      projectId: projectId,
      projectName: 'ABC Business Centre',
      invoiceNumber: 'INV-2026-001',
      requestDate: DateTime(2026, 11, 10),
      amountRequested: 600.0,
      totalProjectAmount: 1500.0,
      advanceReceived: 900.0,
      remainingPayment: 600.0,
      status: 'Pending',
      timeline: [
        ProviderTimelineStageModel(
          title: 'Work Completed',
          subtitle: 'Verified by Site Supervisor',
          date: DateTime(2026, 10, 28),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Evaluation Approved',
          subtitle: 'Quality check passed',
          date: DateTime(2026, 11, 2),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Requested',
          subtitle: 'Invoice submitted for processing',
          date: DateTime(2026, 11, 10),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Processing',
          subtitle: 'Awaiting Treasury department release',
          date: null,
          stageStatus: 'inProgress',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Received',
          subtitle: 'Funds credited to your account',
          date: null,
          stageStatus: 'pending',
        ),
      ],
    );
    _paymentStatusCache[projectId] = status;
    return status;
  }
}

