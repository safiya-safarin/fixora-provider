import '../api/api_client.dart';
import '../constants/api_list.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<dynamic> login(dynamic request, {bool isProvider = true}) async {
    final jsonData = request.toJson();
    final response = await _apiClient.post(
      ApiList.providerLoginApi,
      data: jsonData,
      returnFullResponse: true,
    );

    return response.data;
  }

  Future<dynamic> signup(dynamic request, {bool isProvider = true}) async {
    return await _apiClient.post(
      ApiList.providerSignupApi,
      data: request.toJson(),
    );
  }

  
}
