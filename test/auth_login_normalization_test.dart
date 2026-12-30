import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/shared/api/api_client.dart';
import 'package:fixora_provider/shared/api/api_exception.dart';
import 'package:fixora_provider/shared/api/api_interceptor.dart';
import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/models/signup_response.dart';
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
    test('1. ProviderLoginRequest serializes strictly to {email, password} with email normalized and password preserved', () {
      const exactPassword = r'  Pa$$w0rd!@#_Mixed  ';
      final req = ProviderLoginRequest(
        companyEmail: '  Provider.Test@Example.COM  ',
        password: exactPassword,
      );

      final json = req.toJson();
      expect(json.keys.toList(), equals(['email', 'password']));
      expect(json['email'], equals('provider.test@example.com'), reason: 'Email must be trimmed and lowercased');
      expect(json['password'], equals(exactPassword), reason: 'Password must not be altered or stripped');
    });

    test('2. ProviderSignupRequest serializes to backend auth signup contract', () {
      final req = ProviderSignupRequest(
        companyName: 'ACME Corp',
        companyEmail: '  ACME.Provider@DOMAIN.COM  ',
        phone: '+44 7911 123456',
        password: 'Password123!',
        confirmPassword: 'Password123!',
        termsAccepted: true,
        serviceCategories: ['Electrical', 'Plumbing'],
      );

      final json = req.toJson();
      expect(json['companyName'], equals('ACME Corp'));
      expect(json['phone'], equals('+44 7911 123456'));
      expect(json['email'], equals('acme.provider@domain.com'));
      expect(json['password'], equals('Password123!'));
      expect(json['confirmPassword'], equals('Password123!'));
      expect(json['termsAccepted'], isTrue);
      expect(json['serviceCategories'], equals(['Electrical', 'Plumbing']));
      expect(json.containsKey('companyEmail'), isFalse);

      // Fallback defaults when 3-field signup omits companyName, phone, address, lat/lng & serviceCategories
      final minimalReq = ProviderSignupRequest(
        companyEmail: '  Solo.Pro@Example.COM ',
        password: 'Password123!',
      );
      final minimalJson = minimalReq.toJson();
      final minimalJsonSecondCall = minimalReq.toJson();
      final secondReq = ProviderSignupRequest(
        companyEmail: '  Solo.Pro2@Example.COM ',
        password: 'Password123!',
      );
      final secondJson = secondReq.toJson();

      expect(minimalJson['companyName'], equals('solo.pro'));
      expect(
        minimalJson['phone'],
        matches(RegExp(r'^\+447\d{9}$')),
        reason: 'Fallback phone must be valid UK mobile format',
      );
      expect(
        minimalJsonSecondCall['phone'],
        equals(minimalJson['phone']),
        reason: 'Repeated toJson() on same request instance stays stable',
      );
      expect(
        secondJson['phone'],
        isNot(equals(minimalJson['phone'])),
        reason: 'Each signup attempt generates a unique fallback phone',
      );
      expect(minimalJson['email'], equals('solo.pro@example.com'));
      expect(minimalJson['confirmPassword'], equals('Password123!'));
      expect(minimalJson['termsAccepted'], isTrue);
      expect(minimalJson['address'], equals(ProviderSignupRequest.defaultFallbackAddress));
      expect(minimalJson['latitude'], equals(ProviderSignupRequest.defaultFallbackLatitude));
      expect(minimalJson['longitude'], equals(ProviderSignupRequest.defaultFallbackLongitude));
      expect(
        minimalJson['serviceCategories'],
        equals(ProviderSignupRequest.defaultFallbackServiceCategories),
      );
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

    test('4. LoginResponse.fromJson extracts top-level and nested tokens cleanly', () {
      final topToken = LoginResponse.fromJson({'token': 'top-jwt'});
      expect(topToken.success, isTrue);
      expect(topToken.token, 'top-jwt');

      final topAccess = LoginResponse.fromJson({'accessToken': 'top-access'});
      expect(topAccess.success, isTrue);
      expect(topAccess.token, 'top-access');

      final nestedData = LoginResponse.fromJson({
        'success': true,
        'data': {
          'token': 'data-jwt',
          'user': {'email': 'pro@fixora.com', 'accountType': 'Provider'},
        },
      });
      expect(nestedData.success, isTrue);
      expect(nestedData.token, 'data-jwt');
      expect(nestedData.user?['email'], 'pro@fixora.com');

      final nestedDataAccess = LoginResponse.fromJson({
        'data': {'accessToken': 'data-access'},
      });
      expect(nestedDataAccess.success, isTrue);
      expect(nestedDataAccess.token, 'data-access');

      final nestedAccount = LoginResponse.fromJson({
        'account': {'accessToken': 'acc-access', 'accountType': 'Provider'},
      });
      expect(nestedAccount.success, isTrue);
      expect(nestedAccount.token, 'acc-access');
      expect(nestedAccount.accountType, 'Provider');

      final signupNested = SignupResponse.fromJson({
        'success': true,
        'data': {'token': 'signup-data-jwt'},
      });
      expect(signupNested.success, isTrue);
      expect(signupNested.token, 'signup-data-jwt');
    });

    test('5. ApiInterceptor attaches Bearer token to /api/provider/* requests after login', () async {
      final mockRepo = MockTestAuthRepository()
        ..successResponse = LoginResponse.fromJson({
          'success': true,
          'data': {
            'accessToken': 'nested-provider-jwt-123',
            'account': {'accountType': 'Provider', 'email': 'pro@fixora.com'},
          },
        });
      final authProvider = AuthProvider(mockRepo, MockTestNotificationRepository());

      final ok = await authProvider.login('pro@fixora.com', 'Secret123!', isProvider: true);
      expect(ok, isTrue);
      expect(await SharedPreferencesHelper.getToken(), 'nested-provider-jwt-123');

      final interceptor = ApiInterceptor();
      for (final url in [
        'https://fixora-api.versalaxis.com/api/provider/dashboard',
        'https://fixora-api.versalaxis.com/api/provider/profile',
        'https://fixora-api.versalaxis.com/api/provider/projects',
        'https://fixora-api.versalaxis.com/api/provider/jobs',
        'https://fixora-api.versalaxis.com/api/notifications/unread-count',
      ]) {
        final options = RequestOptions(path: url, method: 'GET');
        final handler = _RecordingRequestHandler();
        interceptor.onRequest(options, handler);
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(handler.rejected, isFalse, reason: '$url should not be blocked');
        expect(
          options.headers['Authorization'],
          'Bearer nested-provider-jwt-123',
          reason: '$url must carry Bearer token',
        );
      }
    });

    test('6. ApiInterceptor blocks unauthenticated protected calls locally and allows auth endpoints', () async {
      final interceptor = ApiInterceptor();

      final loginOptions = RequestOptions(
        path: 'https://fixora-api.versalaxis.com/api/provider/login',
        method: 'POST',
        headers: {'Authorization': 'Bearer stale-token'},
      );
      final loginHandler = _RecordingRequestHandler();
      interceptor.onRequest(loginOptions, loginHandler);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(loginHandler.rejected, isFalse);
      expect(loginOptions.headers.containsKey('Authorization'), isFalse);

      final signupOptions = RequestOptions(
        path: 'https://fixora-api.versalaxis.com/api/provider/signup',
        method: 'POST',
      );
      final signupHandler = _RecordingRequestHandler();
      interceptor.onRequest(signupOptions, signupHandler);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(signupHandler.rejected, isFalse);

      final protectedOptions = RequestOptions(
        path: 'https://fixora-api.versalaxis.com/api/provider/projects',
        method: 'GET',
      );
      final protectedHandler = _RecordingRequestHandler();
      interceptor.onRequest(protectedOptions, protectedHandler);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(protectedHandler.rejected, isTrue);
      expect(protectedHandler.rejectedError?.response?.statusCode, 401);
    });

    test('7. ApiInterceptor excludes login/signup 401 from session expiry and fires once for protected 401', () async {
      await SharedPreferencesHelper.saveToken('active-jwt-token');
      int sessionExpiredCalls = 0;
      ApiInterceptor.resetSessionGuard();
      ApiInterceptor.onSessionExpired = () {
        sessionExpiredCalls++;
      };

      final interceptor = ApiInterceptor();

      // Login 401 must NOT trigger session expiry or clear token
      final loginErr = DioException(
        requestOptions: RequestOptions(
          path: 'https://fixora-api.versalaxis.com/api/provider/login',
          method: 'POST',
        ),
        response: Response(
          requestOptions: RequestOptions(path: '/api/provider/login'),
          statusCode: 401,
          data: {'success': false, 'message': 'Invalid Email or Password'},
        ),
        type: DioExceptionType.badResponse,
      );
      interceptor.onError(loginErr, _RecordingErrorHandler());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(sessionExpiredCalls, 0);
      expect(await SharedPreferencesHelper.getToken(), 'active-jwt-token');

      // Protected 401 WITH Authorization triggers session expiry ONCE and clears token
      final reqOpts = RequestOptions(
        path: 'https://fixora-api.versalaxis.com/api/provider/dashboard',
        method: 'GET',
        headers: {'Authorization': 'Bearer active-jwt-token'},
      );
      final protectedErr = DioException(
        requestOptions: reqOpts,
        response: Response(
          requestOptions: reqOpts,
          statusCode: 401,
          data: {'success': false, 'message': 'Token expired'},
        ),
        type: DioExceptionType.badResponse,
      );
      interceptor.onError(protectedErr, _RecordingErrorHandler());
      interceptor.onError(protectedErr, _RecordingErrorHandler());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(sessionExpiredCalls, 1);
      expect(await SharedPreferencesHelper.getToken(), isNull);

      ApiInterceptor.onSessionExpired = null;
      ApiInterceptor.resetSessionGuard();
    });

    test('8. ApiClient.extractErrorMessage surfaces 400/422 backend validation messages cleanly', () {
      expect(
        ApiClient.extractErrorMessage({
          'success': false,
          'message': 'Company name is required',
        }),
        equals('Company name is required'),
      );

      expect(
        ApiClient.extractErrorMessage({
          'errors': [
            {'path': 'companyName', 'msg': 'Company name is required'},
          ],
        }),
        equals('companyName: Company name is required'),
      );

      expect(
        ApiClient.extractErrorMessage({
          'success': false,
          'message': 'A provider account with these details already exists',
        }),
        equals('A provider account with these details already exists'),
      );
    });

    test('9. AuthProvider.login sends a single request on 401 and surfaces Invalid Email or Password', () async {
      await SharedPreferencesHelper.saveToken('stale-jwt-token');
      final mockRepo = MockTestAuthRepository()
        ..emailExceptions['mixed.user@example.com'] =
            ApiException('Invalid Email or Password', 401);
      final authProvider = AuthProvider(mockRepo, MockTestNotificationRepository());

      final ok = await authProvider.login(
        '  Mixed.User@Example.COM  ',
        'Exact!Pass#99',
        isProvider: true,
      );

      expect(ok, isFalse);
      expect(mockRepo.loginRequests.length, equals(1), reason: 'Must not send duplicate retry request on 401');
      final payload = mockRepo.loginRequests.first.toJson();
      expect(payload, equals({'email': 'mixed.user@example.com', 'password': 'Exact!Pass#99'}));
      expect(authProvider.errorMessage, equals('Invalid Email or Password'));
      expect(authProvider.errorStatusCode, equals(401));
      expect(authProvider.isLoading, isFalse);
      expect(await SharedPreferencesHelper.getToken(), isNull);
    });

    test('10. AuthProvider.login surfaces 429 rate-limit message cleanly', () async {
      const rateLimitMsg =
          'Too many failed login attempts. Please try again in 15 minutes.';
      final mockRepo = MockTestAuthRepository()
        ..emailExceptions['locked@example.com'] = ApiException(rateLimitMsg, 429);
      final authProvider = AuthProvider(mockRepo, MockTestNotificationRepository());

      final ok = await authProvider.login('locked@example.com', 'Wrong123!');
      expect(ok, isFalse);
      expect(authProvider.errorMessage, equals(rateLimitMsg));
      expect(authProvider.errorStatusCode, equals(429));
      expect(authProvider.isLoading, isFalse);
    });

    test('11. ApiInterceptor.sanitizeForLog redacts raw passwords and JWT tokens recursively', () {
      final sanitized = ApiInterceptor.sanitizeForLog({
        'email': 'pro@masonbees.co.uk',
        'password': 'SecretPassword123!',
        'confirmPassword': 'SecretPassword123!',
        'token': 'top-secret-jwt',
        'data': {
          'accessToken': 'nested-jwt',
          'refreshToken': 'nested-refresh',
          'provider': {'email': 'pro@masonbees.co.uk', 'isApproved': true},
        },
      }) as Map<String, dynamic>;

      expect(sanitized['email'], equals('pro@masonbees.co.uk'));
      expect(sanitized['password'], equals('[REDACTED]'));
      expect(sanitized['confirmPassword'], equals('[REDACTED]'));
      expect(sanitized['token'], equals('[REDACTED]'));
      expect(sanitized['data']['accessToken'], equals('[REDACTED]'));
      expect(sanitized['data']['refreshToken'], equals('[REDACTED]'));
      expect(sanitized['data']['provider']['isApproved'], isTrue);
    });
  });
}

class _RecordingRequestHandler extends RequestInterceptorHandler {
  bool rejected = false;
  DioException? rejectedError;

  @override
  void reject(DioException error, [bool callFollowingErrorInterceptor = false]) {
    rejected = true;
    rejectedError = error;
  }

  @override
  void next(RequestOptions requestOptions) {}
}

class _RecordingErrorHandler extends ErrorInterceptorHandler {
  @override
  void next(DioException err) {}
}
