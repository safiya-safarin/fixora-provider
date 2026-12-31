import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../shared/api/api_client.dart';
import '../../shared/constants/api_list.dart';
import '../api/provider_api_service.dart';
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

/// Optional live-session pause/resume capability interface so existing mocks
/// implementing [IProviderExecutionRepository] remain compatible.
abstract class IProviderLiveWorkControls implements IProviderExecutionRepository {
  Future<ProviderWorkSessionModel> pauseWork(String projectId);

  Future<ProviderWorkSessionModel> resumeWork(String projectId);
}

/// Optional payment requests list/detail capability interface.
abstract class IProviderPaymentRequestsControls
    implements IProviderExecutionRepository {
  Future<List<ProviderPaymentStatusModel>> getPaymentRequests();

  Future<ProviderPaymentStatusModel> getPaymentRequestDetails(String requestId);
}

/// Concrete implementation communicating with backend endpoints via [ProviderApiService]
/// and managing local session states with graceful offline fallback.
class ProviderExecutionRepository
    implements IProviderLiveWorkControls, IProviderPaymentRequestsControls {
  final ApiClient _apiClient;
  final ProviderApiService _apiService;
  final IProviderProjectRepository _projectRepo;

  ProviderExecutionRepository({
    ApiClient? apiClient,
    ProviderApiService? apiService,
    IProviderProjectRepository? projectRepo,
  })  : _apiClient = apiClient ?? ApiClient(),
        _apiService = apiService ?? ProviderApiService(client: apiClient),
        _projectRepo = projectRepo ??
            ProviderProjectRepository(
              apiClient: apiClient,
              apiService: apiService,
            );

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

  /// Registers a session already started via `POST /api/provider/projects/:id/start`
  /// (e.g., from [ProviderProjectRepository.startJob]) so entering Live Work
  /// does not trigger a duplicate `/start` call.
  static void markSessionStarted(
    String projectId, {
    Map<String, dynamic>? sessionData,
  }) {
    final startedAt = DateTime.now();
    final session = (sessionData != null &&
            (sessionData['sessionId'] != null ||
                sessionData['startedAt'] != null))
        ? ProviderWorkSessionModel.fromJson({
            ...sessionData,
            'projectId': sessionData['projectId'] ?? projectId,
          })
        : ProviderWorkSessionModel(
            projectId: projectId,
            sessionId: 'SES-${startedAt.millisecondsSinceEpoch}',
            startedAt: startedAt,
          );
    _sessionCache[projectId] = session;
    final list = _activitiesCache.putIfAbsent(projectId, () => []);
    if (!list.any((a) => a.type == 'start')) {
      list.insert(
        0,
        ProviderProjectActivityModel(
          id: 'ACT-START-${startedAt.millisecondsSinceEpoch}',
          projectId: projectId,
          title: 'Work started by team',
          description: 'Session initiated from site',
          timestamp: session.startedAt,
          type: 'start',
        ),
      );
    }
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

    final startedAt = DateTime.now();

    try {
      final response = await _apiService.startWork(projectId);
      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty &&
            (raw['sessionId'] != null || raw['startedAt'] != null)) {
          final session = ProviderWorkSessionModel.fromJson({
            ...raw,
            'projectId': raw['projectId'] ?? projectId,
          });
          _sessionCache[projectId] = session;
          _addInitialActivity(projectId, session.startedAt);
          ProviderProjectRepository.updateCachedProjectStatus(
            projectId,
            ProviderProjectStatus.inProgress,
          );
          return session;
        }
      }
    } catch (e) {
      debugPrint(
        'Start work backend call: $e (local work session created for continuity)',
      );
    }

    if (_sessionCache.containsKey(projectId)) {
      return _sessionCache[projectId]!;
    }

    final session = ProviderWorkSessionModel(
      projectId: projectId,
      sessionId: 'SES-${DateTime.now().millisecondsSinceEpoch}',
      startedAt: startedAt,
      sessionLocation: '124 Victoria St, London, SW1E 5JL',
    );
    _sessionCache[projectId] = session;
    _addInitialActivity(projectId, startedAt);
    ProviderProjectRepository.updateCachedProjectStatus(
      projectId,
      ProviderProjectStatus.inProgress,
    );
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
          description: 'Session initiated from site',
          timestamp: startedAt,
          type: 'start',
        ),
      );
    }
  }

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async {
    try {
      final response = await _apiService.getLiveWork(projectId);
      if (response is Map<String, dynamic>) {
        final data = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        final sessionJson = data['session'] is Map<String, dynamic>
            ? data['session'] as Map<String, dynamic>
            : data;
        if (sessionJson['sessionId'] != null ||
            sessionJson['startedAt'] != null) {
          final session = ProviderWorkSessionModel.fromJson({
            ...sessionJson,
            'projectId': sessionJson['projectId'] ?? projectId,
          });
          _sessionCache[projectId] = session;
          if (data['activities'] is List) {
            final parsedActivities = (data['activities'] as List)
                .whereType<Map<String, dynamic>>()
                .map(ProviderProjectActivityModel.fromJson)
                .toList();
            if (parsedActivities.isNotEmpty) {
              _activitiesCache[projectId] = parsedActivities;
            }
          }
          return session;
        }
      }
    } catch (e) {
      debugPrint('Get live work backend call: $e');
    }

    if (_sessionCache.containsKey(projectId)) {
      return _sessionCache[projectId];
    }
    return null;
  }

  @override
  Future<ProviderWorkSessionModel> pauseWork(String projectId) async {
    try {
      final response = await _apiService.pauseWork(projectId);
      if (response is Map<String, dynamic>) {
        final data = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (data['sessionId'] != null || data['startedAt'] != null) {
          final updated = ProviderWorkSessionModel.fromJson({
            ...data,
            'projectId': data['projectId'] ?? projectId,
            'isPaused': true,
          });
          _sessionCache[projectId] = updated;
          ProviderProjectRepository.updateCachedProjectStatus(
            projectId,
            ProviderProjectStatus.onHold,
          );
          _recordPauseResumeActivity(projectId, isPaused: true);
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Pause work backend call: $e');
    }

    final current = _sessionCache[projectId] ??
        ProviderWorkSessionModel(
          projectId: projectId,
          sessionId: 'SES-${DateTime.now().millisecondsSinceEpoch}',
          startedAt: DateTime.now(),
        );
    final paused = current.copyWith(isPaused: true);
    _sessionCache[projectId] = paused;
    ProviderProjectRepository.updateCachedProjectStatus(
      projectId,
      ProviderProjectStatus.onHold,
    );
    _recordPauseResumeActivity(projectId, isPaused: true);
    return paused;
  }

  @override
  Future<ProviderWorkSessionModel> resumeWork(String projectId) async {
    try {
      final response = await _apiService.resumeWork(projectId);
      if (response is Map<String, dynamic>) {
        final data = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (data['sessionId'] != null || data['startedAt'] != null) {
          final updated = ProviderWorkSessionModel.fromJson({
            ...data,
            'projectId': data['projectId'] ?? projectId,
            'isPaused': false,
          });
          _sessionCache[projectId] = updated;
          ProviderProjectRepository.updateCachedProjectStatus(
            projectId,
            ProviderProjectStatus.inProgress,
          );
          _recordPauseResumeActivity(projectId, isPaused: false);
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Resume work backend call: $e');
    }

    final current = _sessionCache[projectId] ??
        ProviderWorkSessionModel(
          projectId: projectId,
          sessionId: 'SES-${DateTime.now().millisecondsSinceEpoch}',
          startedAt: DateTime.now(),
        );
    final resumed = current.copyWith(isPaused: false);
    _sessionCache[projectId] = resumed;
    ProviderProjectRepository.updateCachedProjectStatus(
      projectId,
      ProviderProjectStatus.inProgress,
    );
    _recordPauseResumeActivity(projectId, isPaused: false);
    return resumed;
  }

  void _recordPauseResumeActivity(String projectId, {required bool isPaused}) {
    final activity = ProviderProjectActivityModel(
      id: 'ACT-${isPaused ? 'PAUSE' : 'RESUME'}-${DateTime.now().millisecondsSinceEpoch}',
      projectId: projectId,
      title: isPaused ? 'Work session paused' : 'Work session resumed',
      description: isPaused
          ? 'Session placed on hold by provider'
          : 'Work resumed on site',
      timestamp: DateTime.now(),
      type: 'start',
    );
    _activitiesCache.putIfAbsent(projectId, () => []).insert(0, activity);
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
      if (filePath.isNotEmpty && File(filePath).existsSync()) {
        await _apiService.uploadWorkPhotos(projectId, [filePath]);
      } else {
        await _apiClient.post(
          '${ApiList.baseUrl}/api/provider/projects/$projectId/photos',
          data: activity.toJson(),
        );
      }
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
      await _apiService.addWorkNote(projectId, note);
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
      await _apiService.addWorkMaterials(projectId, material.toJson());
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
      await _apiService.reportWorkIssue(projectId, {
        'title': title,
        'description': description,
      });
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
      final response = await _apiService.completeWork(projectId);

      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty && raw['durationText'] != null) {
          final parsed = ProviderCompletionReportModel.fromJson(raw);
          _completionCache[projectId] = parsed;
          ProviderProjectRepository.updateCachedProjectStatus(
            projectId,
            ProviderProjectStatus.completed,
            progressPercentage: 100,
          );
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('Complete work backend call: $e');
    }

    _completionCache[projectId] = report;
    ProviderProjectRepository.updateCachedProjectStatus(
      projectId,
      ProviderProjectStatus.completed,
      progressPercentage: 100,
    );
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
    final formMap = <String, dynamic>{
      'invoiceNumber': request.invoiceNumber,
      'invoiceDate': request.invoiceDate.toIso8601String(),
      'paymentDescription': request.paymentDescription,
      'totalProjectAmount': request.totalProjectAmount,
      'advanceReceived': request.advanceReceived,
      'remainingBalance': request.remainingBalance,
      'amountRequested': request.amountRequested,
      'currency': request.currency,
      'requestedAt': request.requestedAt.toIso8601String(),
    };
    if (request.invoiceFilePath != null &&
        request.invoiceFilePath!.isNotEmpty &&
        File(request.invoiceFilePath!).existsSync()) {
      formMap['invoice'] =
          await MultipartFile.fromFile(request.invoiceFilePath!);
    }

    try {
      final response = await _apiService.createPaymentRequest(
        request.projectId,
        FormData.fromMap(formMap),
      );

      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty) {
          final parsed = ProviderPaymentStatusModel.fromJson({
            ...raw,
            'projectId': raw['projectId'] ?? request.projectId,
            'invoiceNumber': raw['invoiceNumber'] ?? request.invoiceNumber,
          });
          _paymentStatusCache[request.projectId] = parsed;
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('Request payment backend call: $e');
      rethrow;
    }

    final fallbackStatus = ProviderPaymentStatusModel(
      projectId: request.projectId,
      projectName: 'ABC Business Centre',
      invoiceNumber: request.invoiceNumber,
      requestDate: request.invoiceDate,
      amountRequested: request.amountRequested,
      totalProjectAmount: request.totalProjectAmount,
      advanceReceived: request.advanceReceived,
      remainingPayment: request.remainingBalance,
      status: 'Pending',
      timeline: const [],
      invoiceDownloadUrl: request.invoiceFilePath,
    );
    _paymentStatusCache[request.projectId] = fallbackStatus;
    return fallbackStatus;
  }

  @override
  Future<List<ProviderPaymentStatusModel>> getPaymentRequests() async {
    try {
      final response = await _apiService.getPaymentRequests();
      final rawList = response is List
          ? response
          : (response is Map<String, dynamic> && response['data'] is List
              ? response['data'] as List
              : null);
      if (rawList != null) {
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ProviderPaymentStatusModel.fromJson)
            .toList();
      }
    } catch (e) {
      debugPrint('Get payment requests backend call: $e');
    }
    return _paymentStatusCache.values.toList();
  }

  @override
  Future<ProviderPaymentStatusModel> getPaymentRequestDetails(
      String requestId) async {
    try {
      final response = await _apiService.getPaymentRequestDetails(requestId);
      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty) {
          final parsed = ProviderPaymentStatusModel.fromJson(raw);
          _paymentStatusCache[parsed.projectId] = parsed;
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('Get payment request details backend call: $e');
    }
    return getPaymentStatus(requestId);
  }

  @override
  Future<ProviderPaymentStatusModel> getPaymentStatus(String projectId) async {
    try {
      final response = await _apiService.getPaymentRequestDetails(projectId);
      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty && raw['invoiceNumber'] != null) {
          final parsed = ProviderPaymentStatusModel.fromJson(raw);
          _paymentStatusCache[projectId] = parsed;
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('Get payment status backend call: $e');
    }

    if (_paymentStatusCache.containsKey(projectId)) {
      return _paymentStatusCache[projectId]!;
    }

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
