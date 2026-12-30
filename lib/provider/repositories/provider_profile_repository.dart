import 'package:dio/dio.dart';
import '../../shared/api/api_exception.dart';
import '../api/provider_api_service.dart';

abstract class IProviderProfileRepository {
  Future<Map<String, dynamic>> getProfile();
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> payload);
  Future<Map<String, dynamic>> getCompany();
  Future<Map<String, dynamic>> updateCompanyInfo(Map<String, dynamic> payload);
  Future<String?> uploadAvatar(String filePath);
  Future<void> deleteAvatar();
}

class ProviderProfileRepository implements IProviderProfileRepository {
  final ProviderApiService _apiService;

  ProviderProfileRepository({ProviderApiService? apiService})
      : _apiService = apiService ?? ProviderApiService();

  Map<String, dynamic> _unwrapMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
    }
    return {};
  }

  @override
  Future<Map<String, dynamic>> getProfile() async =>
      _unwrapMap(await _apiService.getProfile());

  @override
  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> payload,
  ) async =>
      _unwrapMap(await _apiService.updateProfile(payload));

  @override
  Future<Map<String, dynamic>> getCompany() async =>
      _unwrapMap(await _apiService.getCompany());

  @override
  Future<Map<String, dynamic>> updateCompanyInfo(
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _apiService.updateCompany(payload);
      final data = _unwrapMap(response);
      return data.isNotEmpty ? data : {'success': true};
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Validation failed. Please check your company details.';
        throw ApiException(msg, 422);
      }
      rethrow;
    }
  }

  @override
  Future<String?> uploadAvatar(String filePath) async {
    final data = _unwrapMap(await _apiService.uploadAvatar(filePath));
    return data['avatarUrl']?.toString() ?? data['url']?.toString();
  }

  @override
  Future<void> deleteAvatar() => _apiService.deleteAvatar();
}
