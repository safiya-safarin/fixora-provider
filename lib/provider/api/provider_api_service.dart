import 'package:dio/dio.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';
import '../../shared/constants/api_list.dart';

/// Centralized Provider API Service using confirmed endpoints in [ApiList]
/// with graceful 404 fallback handling for unprovisioned provider-only routes.
/// Uses [ApiClient] which automatically injects `Authorization: Bearer <token>` via [ApiInterceptor].
class ProviderApiService {
  final ApiClient _client;

  ProviderApiService({ApiClient? client}) : _client = client ?? ApiClient();

  String get _base => ApiList.baseUrl;

  bool _isNotFound(Object e) => e is ApiException && e.statusCode == 404;

  // ── HOME / DASHBOARD ──
  Future<dynamic> getDashboard() => _client.get(ApiList.providerDashboardApi);

  Future<dynamic> updateOnlineStatus(bool isOnline) async {
    try {
      return await _client.patch(
        ApiList.providerOnlineStatusApi,
        data: {'isOnline': isOnline},
      );
    } catch (e) {
      if (_isNotFound(e)) {
        return {'success': true, 'isOnline': isOnline, 'localOnly': true};
      }
      rethrow;
    }
  }

  // ── JOBS & ACCEPT / DECLINE ──
  Future<dynamic> getJobs({String? category, int page = 1, int limit = 20}) {
    final params = <String, dynamic>{
      'category': (category != null && category.isNotEmpty) ? category : 'All',
      'page': page,
      'limit': limit,
    };
    return _client.get(ApiList.providerJobsApi, queryParameters: params);
  }

  Future<dynamic> getJobDetails(String id) =>
      _client.get(ApiList.providerJobDetailsApi(id));

  Future<dynamic> acceptJob(String id, Map<String, dynamic> payload) =>
      _client.post(ApiList.providerAcceptJobApi(id), data: payload);

  Future<dynamic> declineJob(String id, {String? reason}) => _client.post(
        ApiList.providerDeclineJobApi(id),
        data: reason != null ? {'reason': reason} : null,
      );

  // ── PROJECTS ──
  Future<dynamic> getProjects({String? status, int page = 1, int limit = 20}) {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }
    return _client.get(ApiList.providerProjectsApi, queryParameters: params);
  }

  Future<dynamic> getProjectDetails(String id) =>
      _client.get(ApiList.providerProjectDetailsApi(id));

  // ── LIVE WORK ──
  Future<dynamic> getLiveWork(String id) =>
      _client.get('$_base/api/provider/projects/$id/live');

  Future<dynamic> startWork(String id) =>
      _client.post('$_base/api/provider/projects/$id/start');

  Future<dynamic> pauseWork(String id) =>
      _client.post('$_base/api/provider/projects/$id/pause');

  Future<dynamic> resumeWork(String id) =>
      _client.post('$_base/api/provider/projects/$id/resume');

  Future<dynamic> uploadWorkPhotos(String id, List<String> filePaths) async {
    final files = await Future.wait(
      filePaths.map((p) => MultipartFile.fromFile(p)),
    );
    return _client.post(
      '$_base/api/provider/projects/$id/photos',
      data: FormData.fromMap({'photos': files}),
    );
  }

  Future<dynamic> addWorkNote(String id, String note) => _client.post(
        '$_base/api/provider/projects/$id/notes',
        data: {'note': note},
      );

  Future<dynamic> addWorkMaterials(String id, Map<String, dynamic> payload) =>
      _client.post('$_base/api/provider/projects/$id/materials', data: payload);

  Future<dynamic> reportWorkIssue(String id, Map<String, dynamic> payload) =>
      _client.post('$_base/api/provider/projects/$id/issues', data: payload);

  Future<dynamic> completeWork(String id) =>
      _client.post('$_base/api/provider/projects/$id/complete');

  // ── PAYMENT REQUESTS ──
  Future<dynamic> createPaymentRequest(String projectId, FormData formData) =>
      _client.post(
        '$_base/api/provider/projects/$projectId/payment-requests',
        data: formData,
      );

  Future<dynamic> getPaymentRequests() =>
      _client.get('$_base/api/provider/payment-requests');

  Future<dynamic> getPaymentRequestDetails(String id) =>
      _client.get('$_base/api/provider/payment-requests/$id');

  // ── EARNINGS & PAYOUTS ──
  Future<dynamic> getEarnings() async {
    try {
      return await _client.get('$_base/api/provider/earnings');
    } catch (e) {
      if (_isNotFound(e)) {
        return <String, dynamic>{
          'availableForPayout': 0.0,
          'totalEarnings': 0.0,
          'pendingClearance': 0.0,
          'thisMonth': 0.0,
          'localOnly': true,
        };
      }
      rethrow;
    }
  }

  Future<dynamic> getPaymentHistory() =>
      _client.get('$_base/api/provider/payment-history');

  Future<dynamic> requestPayout(Map<String, dynamic> payload) =>
      _client.post('$_base/api/provider/payouts', data: payload);

  Future<dynamic> getPayouts() => _client.get('$_base/api/provider/payouts');

  // ── BANK ACCOUNTS ──
  Future<dynamic> getBankAccounts() =>
      _client.get('$_base/api/provider/bank-accounts');

  Future<dynamic> addBankAccount(Map<String, dynamic> payload) =>
      _client.post('$_base/api/provider/bank-accounts', data: payload);

  Future<dynamic> updateBankAccount(String id, Map<String, dynamic> payload) =>
      _client.put('$_base/api/provider/bank-accounts/$id', data: payload);

  Future<dynamic> deleteBankAccount(String id) =>
      _client.delete('$_base/api/provider/bank-accounts/$id');

  Future<dynamic> setDefaultBankAccount(String id) =>
      _client.patch('$_base/api/provider/bank-accounts/$id/default');

  // ── PROFILE & COMPANY ──
  Future<dynamic> getProfile() => _client.get('$_base/api/provider/profile');

  Future<dynamic> updateProfile(Map<String, dynamic> payload) =>
      _client.put('$_base/api/provider/profile', data: payload);

  Future<dynamic> uploadAvatar(String filePath) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(filePath),
    });
    return _client.post('$_base/api/provider/profile/avatar', data: formData);
  }

  Future<dynamic> deleteAvatar() =>
      _client.delete('$_base/api/provider/profile/avatar');

  Future<dynamic> getCompany() => _client.get('$_base/api/provider/company');

  Future<dynamic> updateCompany(Map<String, dynamic> payload) =>
      _client.put('$_base/api/provider/company', data: payload);

  // ── SERVICES & AREA ──
  Future<dynamic> getServices() => _client.get('$_base/api/provider/services');

  Future<dynamic> updateServices(Map<String, dynamic> payload) =>
      _client.put('$_base/api/provider/services', data: payload);

  Future<dynamic> getServiceArea() =>
      _client.get('$_base/api/provider/service-area');

  Future<dynamic> updateServiceArea(Map<String, dynamic> payload) =>
      _client.put('$_base/api/provider/service-area', data: payload);

  // ── VERIFICATION ──
  Future<dynamic> getVerificationStatus() =>
      _client.get('$_base/api/provider/verification');

  Future<dynamic> uploadVerificationDocument(
    String docType,
    String filePath,
  ) async {
    final formData = FormData.fromMap({
      'type': docType,
      'document': await MultipartFile.fromFile(filePath),
    });
    return _client.post(
      '$_base/api/provider/verification/documents',
      data: formData,
    );
  }

  // ── REVIEWS ──
  Future<dynamic> getReviews() => _client.get('$_base/api/provider/reviews');

  Future<dynamic> replyToReview(String id, String reply) => _client.post(
        '$_base/api/provider/reviews/$id/reply',
        data: {'reply': reply},
      );

  // ── SECURITY & SETTINGS ──
  Future<dynamic> updatePassword(Map<String, dynamic> payload) =>
      _client.put('$_base/api/provider/security/password', data: payload);

  Future<dynamic> getSettings() => _client.get('$_base/api/provider/settings');

  Future<dynamic> updateSettings(Map<String, dynamic> payload) =>
      _client.put('$_base/api/provider/settings', data: payload);

  // ── HELP & SUPPORT ──
  Future<dynamic> getSupportFaqs() =>
      _client.get('$_base/api/provider/support/faqs');

  Future<dynamic> submitFaqFeedback(String id, bool helpful) => _client.post(
        '$_base/api/provider/support/faqs/$id/feedback',
        data: {'helpful': helpful},
      );

  Future<dynamic> createSupportTicket(Map<String, dynamic> payload) =>
      _client.post('$_base/api/provider/support/tickets', data: payload);

  Future<dynamic> getSupportTickets() =>
      _client.get('$_base/api/provider/support/tickets');

  // ── NOTIFICATIONS ──
  Future<dynamic> getNotifications() => _client.get('$_base/api/notifications');

  Future<dynamic> getUnreadNotificationsCount() =>
      _client.get('$_base/api/notifications/unread-count');

  Future<dynamic> markNotificationRead(String id) =>
      _client.put('$_base/api/notifications/$id/read');
}
