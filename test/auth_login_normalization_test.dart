import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/provider/models/provider_login_request.dart';
import 'package:fixora_provider/provider/models/provider_signup_request.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class MockTestAuthRepository implements AuthRepository {
  List<dynamic> loginRequests = [];
  LoginResponse? successResponse;
  Map<String, Exception> emailExceptions = {};

  @override
  Future<LoginResponse> login(dynamic request, {bool isProvider = true}) async {
    loginRequests.add(request);
    final email = request.toJson()['email'] as String?;
    if (email != null && emailExceptions.containsKey(email)) {
      throw emailExceptions[email]!;
    }
    return successResponse ??
        LoginResponse(
          success: true,
          message: 'Login successful',
          token: 'mock-provider-valid-token',
          accountType: 'Provider',
          user: {'accountType': 'Provider', 'email': email},
        );
  }

  @override
  Future<String?> resolveAccountType(String token) async => 'Provider';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockTestNotificationRepository implements NotificationRepository {
  @override
  Future<void> registerFcmToken(String token) async {}

  @override
  Future<void> unregisterFcmToken() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Fixora Provider – Login Normalization & Provider Payload Fix Tests', () {
    test('1. ProviderLoginRequest serializes to email (not companyEmail) and is lowercased', () {
      final req = ProviderLoginRequest(
        companyEmail: '  Provider.Test@Example.COM  ',
        password: 'Password123!',
      );

      final json = req.toJson();
      expect(json.containsKey('email'), isTrue, reason: 'Must send email key to backend');
      expect(json.containsKey('companyEmail'), isFalse, reason: 'Must not send companyEmail key');
      expect(json['email'], equals('provider.test@example.com'), reason: 'Email must be trimmed and lowercased');
    });

    test('2. ProviderSignupRequest serializes to email (not companyEmail) and is lowercased', () {
      final req = ProviderSignupRequest(
        companyName: 'ACME Corp',
        companyEmail: '  ACME.Provider@DOMAIN.COM  ',
        phone: '+44 7911 123456',
        password: 'Password123!',
        serviceCategories: ['Electrical', 'Plumbing'],
      );

      final json = req.toJson();
      expect(json.containsKey('email'), isTrue, reason: 'Must send email key to backend');
      expect(json.containsKey('companyEmail'), isFalse, reason: 'Must not send companyEmail key');
      expect(json['email'], equals('acme.provider@domain.com'), reason: 'Email must be trimmed and lowercased');
    });

    test('3. AuthProvider.login with Provider credentials serializes cleanly and saves provider token', () async {
      final mockRepo = MockTestAuthRepository();
      final mockNotif = MockTestNotificationRepository();
      final authProvider = AuthProvider(mockRepo, mockNotif);

      final result = await authProvider.login(
        '  Facility.Services@Provider.COM ',
        'Password123!',
        isProvider: true,
      );

      expect(result, isTrue);
      expect(mockRepo.loginRequests.length, equals(1));
      final serialized = mockRepo.loginRequests.first.toJson();
      expect(serialized['email'], equals('facility.services@provider.com'));

      final savedToken = await SharedPreferencesHelper.getToken();
      expect(savedToken, equals('mock-provider-valid-token'));
      final userRole = await SharedPreferencesHelper.getUserRole();
      expect(userRole, equals('provider'));
    });
  });
}
