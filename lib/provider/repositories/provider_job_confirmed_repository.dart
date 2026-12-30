import 'package:flutter/foundation.dart';
import '../../shared/api/api_client.dart';
import '../../shared/constants/api_list.dart';
import '../models/provider_job_confirmed_model.dart';

/// Repository interface for fetching confirmed job assignment details and handling notification actions
abstract class IProviderJobConfirmedRepository {
  Future<ProviderJobConfirmedModel> getConfirmedJobDetails({
    required String projectId,
    Map<String, dynamic>? initialData,
  });

  Future<void> markNotificationAsRead(String notificationId);
}

/// Real implementation connected to the backend API with graceful session fallback
class ProviderJobConfirmedRepository implements IProviderJobConfirmedRepository {
  final ApiClient _apiClient;

  ProviderJobConfirmedRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  static final Map<String, ProviderJobConfirmedModel> _sessionCache = {};

  @override
  Future<ProviderJobConfirmedModel> getConfirmedJobDetails({
    required String projectId,
    Map<String, dynamic>? initialData,
  }) async {
    // 1. Check if injected in session cache
    if (_sessionCache.containsKey(projectId)) {
      return _sessionCache[projectId]!;
    }

    // 2. If initial data was provided in notification payload and has details, store and return
    if (initialData != null &&
        initialData.isNotEmpty &&
        (initialData.containsKey('projectName') ||
            initialData.containsKey('title') ||
            initialData.containsKey('clientName') ||
            initialData.containsKey('agreedValue'))) {
      final model = ProviderJobConfirmedModel.fromJson({
        'projectId': projectId,
        ...initialData,
      });
      _sessionCache[projectId] = model;
      return model;
    }

    // 3. Attempt to fetch from Provider job details endpoint
    try {
      final response =
          await _apiClient.get(ApiList.providerJobDetailsApi(projectId));
      if (response is Map<String, dynamic> &&
          response['data'] is Map<String, dynamic>) {
        final model = ProviderJobConfirmedModel.fromJson(
          response['data'] as Map<String, dynamic>,
        );
        _sessionCache[projectId] = model;
        return model;
      }
    } catch (e) {
      debugPrint(
        'Provider assigned job fetch from backend: $e (attempting project details endpoint)',
      );
    }

    // 4. Attempt fallback to Provider project details endpoint
    try {
      final response =
          await _apiClient.get(ApiList.providerProjectDetailsApi(projectId));
      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final model = ProviderJobConfirmedModel.fromJson(
          response['data'] as Map<String, dynamic>,
        );
        _sessionCache[projectId] = model;
        return model;
      }
    } catch (e) {
      debugPrint('Provider project fallback fetch: $e');
    }

    // 5. If initialData has at least projectId, construct minimal model
    if (initialData != null && initialData.isNotEmpty) {
      final model = ProviderJobConfirmedModel.fromJson({
        'projectId': projectId,
        ...initialData,
      });
      _sessionCache[projectId] = model;
      return model;
    }

    throw Exception('Project details could not be found for ID: $projectId');
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _apiClient.put(ApiList.markNotificationAsReadApi(notificationId));
    } catch (e) {
      debugPrint('Mark notification read API failed: $e');
    }
  }

  /// Inject preloaded job model into session cache (useful for testing)
  static void seedSession(ProviderJobConfirmedModel model) {
    _sessionCache[model.projectId] = model;
  }

  /// Clear session cache for clean test isolation
  static void clearSession() {
    _sessionCache.clear();
  }
}

