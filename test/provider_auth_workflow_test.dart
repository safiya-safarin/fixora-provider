import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';

import 'package:fixora_provider/shared/api/api_exception.dart';
import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/models/signup_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/auth/provider_login_screen.dart';
import 'package:fixora_provider/provider/screens/auth/provider_signup_screen.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfqs_screen.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class MockAuthRepository implements AuthRepository {
  LoginResponse? loginResponseToReturn;
  SignupResponse? signupResponseToReturn;
  Exception? loginErrorToThrow;
  Exception? signupErrorToThrow;

  int loginCallCount = 0;
  dynamic lastLoginRequest;
  bool? lastIsProviderLogin;

  int signupCallCount = 0;
  dynamic lastSignupRequest;
  bool? lastIsProviderSignup;

  bool googleLoginSuccess = false;
  int googleLoginCallCount = 0;

  @override
  Future<LoginResponse> login(
    dynamic request, {
    bool isProvider = false,
  }) async {
    loginCallCount++;
    lastLoginRequest = request;
    lastIsProviderLogin = isProvider;
    if (loginErrorToThrow != null) {
      throw loginErrorToThrow!;
    }
    return loginResponseToReturn ??
        LoginResponse(
          success: true,
          message: 'Login successful',
          token: 'mock-provider-jwt-token',
          user: {
            'accountType': 'Provider',
            'email': 'provider@example.com',
            'companyName': 'Fixora Services Ltd',
          },
          accountType: 'Provider',
        );
  }

  @override
  Future<SignupResponse> signup(
    dynamic request, {
    bool isProvider = false,
  }) async {
    signupCallCount++;
    lastSignupRequest = request;
    lastIsProviderSignup = isProvider;
    if (signupErrorToThrow != null) {
      throw signupErrorToThrow!;
    }
    return signupResponseToReturn ??
        SignupResponse(
          success: true,
          message: 'Provider registered successfully',
          company: {'email': 'provider@example.com'},
        );
  }

  @override
  Future<void> googleLogout() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockNotificationRepository implements NotificationRepository {
  @override
  Future<void> registerFcmToken(String token) async {}
  @override
  Future<void> unregisterFcmToken() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}


void initTestLocalization(String langCode) {
  try {
    final file = File('assets/translations/$langCode.json');
    if (file.existsSync()) {
      final map = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
      final stringMap = map.map((k, v) => MapEntry(k, v.toString()));
      Localization.load(
        Locale(langCode),
        translations: Translations(stringMap),
      );
    }
  } catch (_) {}
}

Widget buildTestApp({
  required Widget child,
  required AuthProvider authProvider,
}) {
  final notifRepo = MockNotificationRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
    ],
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    initTestLocalization('en');
  });

  group('Provider Authentication Flow - UI & Architecture Tests', () {
    testWidgets('1. ProviderLoginScreen renders all visual elements from UI reference', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Top circular back button
      expect(find.byKey(const Key('provider_login_back_button')), findsOneWidget);

      // Brand text
      expect(find.text('masonbees'), findsOneWidget);

      // Heading & Subtitle
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Enter your information on field below'), findsOneWidget);

      // Social buttons
      expect(find.byKey(const Key('provider_apple_button')), findsOneWidget);
      expect(find.text('Apple'), findsOneWidget);
      expect(find.byKey(const Key('provider_google_button')), findsOneWidget);
      expect(find.text('Google'), findsOneWidget);

      // Divider
      expect(find.text('Or login with'), findsOneWidget);

      // Email & Password Fields
      expect(find.text('Email'), findsOneWidget);
      expect(find.byKey(const Key('provider_login_email_input')), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.byKey(const Key('provider_login_password_input')), findsOneWidget);

      // Terms & Conditions Checkbox
      expect(find.byKey(const Key('provider_login_terms_checkbox')), findsOneWidget);
      expect(find.textContaining('Term & Condition', findRichText: true), findsOneWidget);
      expect(find.textContaining('Privacy', findRichText: true), findsOneWidget);

      // Primary "Log in" pill button
      expect(find.byKey(const Key('provider_login_submit_button')), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);

      // Sign up link
      expect(find.byKey(const Key('provider_goto_signup_button')), findsOneWidget);
      expect(find.textContaining("Don't have an account?", findRichText: true), findsOneWidget);
    });

    testWidgets('2. ProviderLoginScreen validation: empty fields & terms require user input', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap Log in with nothing filled
      await tester.tap(find.byKey(const Key('provider_login_submit_button')));
      await tester.pumpAndSettle();

      // Validation errors should appear
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(mockRepo.loginCallCount, 0);

      // Enter invalid email format
      await tester.enterText(
        find.byKey(const Key('provider_login_email_input')),
        'invalid-email-format',
      );
      await tester.enterText(
        find.byKey(const Key('provider_login_password_input')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('provider_login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address'), findsOneWidget);
      expect(mockRepo.loginCallCount, 0);

      // Enter valid email but do not check terms
      await tester.enterText(
        find.byKey(const Key('provider_login_email_input')),
        'electrician@fixora.com',
      );
      await tester.tap(find.byKey(const Key('provider_login_submit_button')));
      await tester.pumpAndSettle();

      // Terms required SnackBar
      expect(
        find.text('Please agree to the Terms & Conditions and Privacy Policy'),
        findsOneWidget,
      );
      expect(mockRepo.loginCallCount, 0);
    });

    testWidgets('3. ProviderLoginScreen password toggle obscures and reveals text', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      final pwdFinder = find.byKey(const Key('provider_login_password_input'));
      EditableText editableText = tester.widget<EditableText>(
        find.descendant(of: pwdFinder, matching: find.byType(EditableText)),
      );
      expect(editableText.obscureText, isTrue);

      // Tap visibility toggle
      await tester.tap(find.byKey(const Key('provider_login_toggle_password_visibility')));
      await tester.pumpAndSettle();

      editableText = tester.widget<EditableText>(
        find.descendant(of: pwdFinder, matching: find.byType(EditableText)),
      );
      expect(editableText.obscureText, isFalse);
    });

    testWidgets('4. ProviderLoginScreen submits to AuthProvider login API, saves token, and navigates to ProviderHomeScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Fill in valid credentials
      await tester.enterText(
        find.byKey(const Key('provider_login_email_input')),
        'plumber@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_login_password_input')),
        'Secret123!',
      );

      // Check Terms checkbox
      await tester.tap(find.byKey(const Key('provider_login_terms_checkbox')));
      await tester.pumpAndSettle();

      // Tap Log in
      await tester.tap(find.byKey(const Key('provider_login_submit_button')));
      await tester.pumpAndSettle();

      // Verify Provider login API WAS called with isProvider: true
      expect(mockRepo.loginCallCount, 1);
      expect(mockRepo.lastIsProviderLogin, isTrue);

      // Verify navigation landed on ProviderHomeScreen
      expect(find.byType(ProviderHomeScreen), findsOneWidget);

      // Verify real JWT token and role/accountType saved (not demo mode)
      final savedRole = await SharedPreferencesHelper.getUserRole();
      final savedType = await SharedPreferencesHelper.getAccountType();
      final isDemo = await SharedPreferencesHelper.isProviderDemoSession();
      final token = await SharedPreferencesHelper.getToken();
      expect(savedRole, 'provider');
      expect(savedType, 'Provider');
      expect(isDemo, isFalse);
      expect(token, 'mock-provider-jwt-token');
    });

    testWidgets('4b. Failed login or missing token shows error and stays on ProviderLoginScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository()
        ..loginResponseToReturn = LoginResponse(
          success: false,
          message: 'Invalid email or password',
        );
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_login_email_input')),
        'plumber@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_login_password_input')),
        'WrongPass!',
      );
      await tester.tap(find.byKey(const Key('provider_login_terms_checkbox')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_login_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.loginCallCount, 1);
      expect(find.byType(ProviderLoginScreen), findsOneWidget);
      expect(find.byType(ProviderHomeScreen), findsNothing);
      expect(find.byKey(const Key('provider_login_auth_error')), findsOneWidget);
      expect(find.text('Invalid email or password'), findsNWidgets(2));
      expect(await SharedPreferencesHelper.getToken(), isNull);
    });

    testWidgets('4c. Login 401 preserves exact password, displays Invalid Email or Password, and allows retry', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository()
        ..loginErrorToThrow = ApiException('Invalid Email or Password', 401);
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      const exactPassword = 'Exact\$Pass_2026!';
      await tester.enterText(
        find.byKey(const Key('provider_login_email_input')),
        '  Plumber.User@Fixora.COM  ',
      );
      await tester.enterText(
        find.byKey(const Key('provider_login_password_input')),
        exactPassword,
      );
      await tester.tap(find.byKey(const Key('provider_login_terms_checkbox')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_login_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.loginCallCount, 1);
      final sentJson = mockRepo.lastLoginRequest.toJson() as Map<String, dynamic>;
      expect(sentJson, equals({'email': 'plumber.user@fixora.com', 'password': exactPassword}));
      expect(find.byKey(const Key('provider_login_auth_error')), findsOneWidget);
      expect(find.text('Invalid Email or Password'), findsNWidgets(2));
      expect(authProvider.isLoading, isFalse);

      final submitButton = tester.widget<ElevatedButton>(
        find.byKey(const Key('provider_login_submit_button')),
      );
      expect(submitButton.onPressed, isNotNull);

      // Switching to Sign Up and popping back clears stale error banner & SnackBar
      await tester.tap(find.byKey(const Key('provider_goto_signup_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderSignupScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_signup_back_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderLoginScreen), findsOneWidget);
      expect(find.byKey(const Key('provider_login_auth_error')), findsNothing);
    });

    testWidgets('5. ProviderLoginScreen navigates to ProviderSignupScreen via bottom link', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Don't have an account? Sign up"
      await tester.tap(find.byKey(const Key('provider_goto_signup_button')));
      await tester.pumpAndSettle();

      // Verify ProviderSignupScreen is displayed
      expect(find.byType(ProviderSignupScreen), findsOneWidget);
      expect(find.text('Start Your Journey'), findsOneWidget);
      expect(find.text('Join us for match your unique style'), findsOneWidget);
    });

    testWidgets('6. ProviderSignupScreen renders all visual elements from UI reference', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderSignupScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Top circular back button
      expect(find.byKey(const Key('provider_signup_back_button')), findsOneWidget);

      // Brand logo & title
      expect(find.text('masonbees'), findsOneWidget);
      expect(find.text('Start Your Journey'), findsOneWidget);
      expect(find.text('Join us for match your unique style'), findsOneWidget);

      // Social buttons
      expect(find.byKey(const Key('provider_signup_apple_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_signup_google_button')), findsOneWidget);

      // Divider
      expect(find.text('OR LOGIN WITH'), findsOneWidget);

      // Email, Password, Confirm Password fields
      expect(find.byKey(const Key('provider_signup_email_input')), findsOneWidget);
      expect(find.byKey(const Key('provider_signup_password_input')), findsOneWidget);
      expect(find.byKey(const Key('provider_signup_confirm_password_input')), findsOneWidget);

      // Terms & Conditions Checkbox
      expect(find.byKey(const Key('provider_signup_terms_checkbox')), findsOneWidget);

      // Primary "Sign in" / Sign Up pill button inside card
      expect(find.byKey(const Key('provider_signup_submit_button')), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);

      // Bottom "Already have an account? Log in" switcher
      expect(find.byKey(const Key('provider_goto_login_button')), findsOneWidget);
      expect(find.textContaining('Already have an account?', findRichText: true), findsOneWidget);
    });

    testWidgets('7. ProviderSignupScreen validation: password length and mismatch checks', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderSignupScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Submit with empty inputs
      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
      expect(mockRepo.signupCallCount, 0);

      // Submit with short password (<8 chars)
      await tester.enterText(
        find.byKey(const Key('provider_signup_email_input')),
        'provider@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        '1234567',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        '1234567',
      );
      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Password must be at least 8 characters'), findsOneWidget);
      expect(mockRepo.signupCallCount, 0);

      // Submit with letters-only password (no number)
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        'PasswordOnly',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        'PasswordOnly',
      );
      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Password must contain at least one letter and one number'),
        findsOneWidget,
      );
      expect(mockRepo.signupCallCount, 0);

      // Submit with >128 chars password
      final longPassword = 'A1${'b' * 127}';
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        longPassword,
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        longPassword,
      );
      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Password must be at most 128 characters'), findsOneWidget);
      expect(mockRepo.signupCallCount, 0);

      // Submit with password mismatch
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        'password999',
      );
      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(mockRepo.signupCallCount, 0);
    });

    testWidgets('8. ProviderSignupScreen submits to AuthProvider signup API and returns to ProviderLoginScreen with email', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderSignupScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Enter valid fields
      await tester.enterText(
        find.byKey(const Key('provider_signup_email_input')),
        'handyman@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        'SecurePass123!',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        'SecurePass123!',
      );

      // Check Terms
      await tester.tap(find.byKey(const Key('provider_signup_terms_checkbox')));
      await tester.pumpAndSettle();

      // Tap Sign in / Sign Up button
      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      // Verify Provider signup API WAS called with isProvider: true and serialized companyName
      expect(mockRepo.signupCallCount, 1);
      expect(mockRepo.lastIsProviderSignup, isTrue);
      final signupJson = mockRepo.lastSignupRequest.toJson() as Map<String, dynamic>;
      expect(signupJson['companyName'], 'handyman');
      expect(signupJson['phone'], matches(RegExp(r'^\+447\d{9}$')));
      expect(signupJson['email'], 'handyman@fixora.com');
      expect(signupJson['confirmPassword'], 'SecurePass123!');
      expect(signupJson['termsAccepted'], isTrue);
      expect(signupJson['address'], 'Address pending update');
      expect(signupJson['latitude'], isA<double>());
      expect(signupJson['longitude'], isA<double>());
      expect(signupJson['serviceCategories'], equals(['Plumbing']));

      // Verify replaced into ProviderLoginScreen with prefilled email
      expect(find.byType(ProviderLoginScreen), findsOneWidget);
      expect(find.text('handyman@fixora.com'), findsOneWidget);
      expect(find.text('Provider registered successfully'), findsOneWidget);
    });

    testWidgets('8b. ProviderSignupScreen displays backend 400 validation error cleanly', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository()
        ..signupErrorToThrow = ApiException('Company name is required', 400);
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderSignupScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_signup_email_input')),
        'handyman@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        'SecurePass123!',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        'SecurePass123!',
      );
      await tester.tap(find.byKey(const Key('provider_signup_terms_checkbox')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_signup_auth_error')), findsOneWidget);
      expect(find.text('Company name is required'), findsNWidgets(2));
    });

    testWidgets('8c. ProviderSignupScreen handles 500 Server Error cleanly and resets loading state', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository()
        ..signupErrorToThrow = ApiException('Server Error', 500);
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderSignupScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_signup_email_input')),
        'handyman@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        'SecurePass123!',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        'SecurePass123!',
      );
      await tester.tap(find.byKey(const Key('provider_signup_terms_checkbox')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      const friendly500 =
          'Unable to complete sign up right now. Please try again shortly.';
      expect(find.byKey(const Key('provider_signup_auth_error')), findsOneWidget);
      expect(find.text(friendly500), findsNWidgets(2));
      expect(authProvider.isLoading, isFalse);
      final submitButton = tester.widget<ElevatedButton>(
        find.byKey(const Key('provider_signup_submit_button')),
      );
      expect(submitButton.onPressed, isNotNull);
    });

    testWidgets('8d. ProviderSignupScreen displays 409 conflict message and navigates to login with email', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const conflictMessage =
          'A provider account with these details already exists';
      final mockRepo = MockAuthRepository()
        ..signupErrorToThrow = ApiException(conflictMessage, 409);
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderSignupScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_signup_email_input')),
        'existing.pro@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        'SecurePass123!',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        'SecurePass123!',
      );
      await tester.tap(find.byKey(const Key('provider_signup_terms_checkbox')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(authProvider.errorStatusCode, 409);
      expect(find.byKey(const Key('provider_signup_auth_error')), findsOneWidget);
      expect(find.text(conflictMessage), findsNWidgets(2));
      expect(find.widgetWithText(SnackBarAction, 'Log in'), findsOneWidget);
      expect(
        find.byKey(const Key('provider_signup_conflict_login_button')),
        findsOneWidget,
      );

      // Scroll above floating SnackBar before tapping inline conflict link
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('provider_signup_conflict_login_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderLoginScreen), findsOneWidget);
      expect(find.text('existing.pro@fixora.com'), findsOneWidget);
    });

    testWidgets('11. ProviderHomeScreen renders all UI sections matching reference screenshot', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderHomeScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Header elements
      expect(find.byKey(const Key('provider_header_avatar_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_header_company_name')), findsOneWidget);
      expect(find.byKey(const Key('provider_header_location')), findsOneWidget);
      expect(find.byKey(const Key('provider_header_notification_button')), findsOneWidget);

      // Hero headline & status
      expect(find.text('Your Business,'), findsOneWidget);
      expect(find.text('Our Priority.'), findsOneWidget);
      expect(find.text('Online & Dispatch Ready'), findsOneWidget);

      // Welcome / Verification card
      expect(find.byKey(const Key('provider_welcome_card')), findsOneWidget);
      expect(find.byKey(const Key('provider_profile_completion_text')), findsOneWidget);

      // Quick Actions
      expect(find.byKey(const Key('provider_action_schedule')), findsOneWidget);
      expect(find.byKey(const Key('provider_action_rfq_inbox')), findsOneWidget);
      expect(find.byKey(const Key('provider_action_earnings')), findsOneWidget);
      expect(find.byKey(const Key('provider_action_projects')), findsOneWidget);

      // Upcoming Jobs
      expect(find.text('Upcoming Jobs'), findsOneWidget);
      expect(find.text('See All'), findsOneWidget);

      // Provider Bottom Navigation
      expect(find.byKey(const Key('provider_bottom_nav_home')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_jobs')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_projects')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_earnings')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_profile')), findsOneWidget);
    });

    testWidgets('12. ProviderHomeScreen dynamically loads company profile from SharedPreferences', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveUserName('Apex Facility Solutions');
      await SharedPreferencesHelper.saveUserEmail('ops@apexfacility.com');
      await SharedPreferencesHelper.saveUserInfo(jsonEncode({
        'city': 'Birmingham, UK',
        'completionPercentage': 75,
        'activeProjects': 4,
        'pendingQuotes': 2,
      }));

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderHomeScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Apex Facility Solutions'), findsOneWidget);
      expect(find.text('Birmingham, UK'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
    });

    testWidgets('13. Quick actions and bottom nav interaction show appropriate module alerts', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderHomeScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap Schedule
      await tester.tap(find.byKey(const Key('provider_action_schedule')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderScheduleScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(ProviderScheduleScreen))).pop();
      await tester.pumpAndSettle();

      // Tap RFQ Inbox
      await tester.tap(find.byKey(const Key('provider_action_rfq_inbox')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderRfqsScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(ProviderRfqsScreen))).pop();
      await tester.pumpAndSettle();
    });

    testWidgets('14. ProviderHomeScreen logout clears session and navigates to ProviderLoginScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveToken('valid-provider-token-999');
      await SharedPreferencesHelper.saveUserRole('provider');
      await SharedPreferencesHelper.saveAccountType('Provider');

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderHomeScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap Profile in bottom nav to navigate to ProviderProfileScreen
      await tester.tap(find.byKey(const Key('provider_bottom_nav_profile')));
      await tester.pumpAndSettle();

      // Verify ProviderProfileScreen opened
      expect(find.byType(ProviderProfileScreen), findsOneWidget);

      // Tap Logout button on Profile screen
      await tester.tap(find.byKey(const Key('provider_profile_logout_button')));
      await tester.pumpAndSettle();

      // Confirm in dialog
      expect(find.text('Are you sure you want to log out of your provider account?'), findsOneWidget);
      final confirmBtn = find.byKey(const Key('provider_profile_confirm_logout_button'));
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Verify session cleared
      final token = await SharedPreferencesHelper.getToken();
      expect(token, isNull);

      // Verify navigated to ProviderLoginScreen
      expect(find.byType(ProviderLoginScreen), findsOneWidget);
      expect(find.byType(ProviderHomeScreen), findsNothing);
    });

    testWidgets('15. Provider Login success removes LoginScreen from stack (cannot pop back)', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(mockRepo, MockNotificationRepository());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderLoginScreen(),
          authProvider: authProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Enter credentials and check terms
      await tester.enterText(
        find.byKey(const Key('provider_login_email_input')),
        'plumber@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_login_password_input')),
        'Secret123!',
      );
      await tester.tap(find.byKey(const Key('provider_login_terms_checkbox')));
      await tester.pumpAndSettle();

      // Tap Log in
      await tester.tap(find.byKey(const Key('provider_login_submit_button')));
      await tester.pumpAndSettle();

      // Verify login API was called
      expect(mockRepo.loginCallCount, 1);

      // Verify ProviderHomeScreen is shown
      expect(find.byType(ProviderHomeScreen), findsOneWidget);

      // Verify Navigator cannot pop (login screen removed from stack)
      final navigatorState = tester.state<NavigatorState>(find.byType(Navigator));
      expect(navigatorState.canPop(), isFalse);
    });

      });
}
