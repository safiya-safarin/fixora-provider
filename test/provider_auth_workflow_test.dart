import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';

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
      expect(find.text('fixora'), findsOneWidget);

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

    testWidgets('4. ProviderLoginScreen continue navigation navigates directly to ProviderHomeScreen without calling login API', (tester) async {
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

      // Verify Provider login API was NOT called
      expect(mockRepo.loginCallCount, 0);

      // Verify navigation landed on ProviderHomeScreen (NEVER Requester or LoginSuccess)
      expect(find.byType(ProviderHomeScreen), findsOneWidget);
            
      // Verify temporary local demo Provider mode and no fake access token created
      final savedRole = await SharedPreferencesHelper.getUserRole();
      final savedType = await SharedPreferencesHelper.getAccountType();
      final isDemo = await SharedPreferencesHelper.isProviderDemoSession();
      final token = await SharedPreferencesHelper.getToken();
      expect(savedRole, 'provider');
      expect(savedType, 'Provider');
      expect(isDemo, isTrue);
      expect(token, isNull);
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
      expect(find.text('fixora'), findsOneWidget);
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

      // Submit with short password (<6 chars)
      await tester.enterText(
        find.byKey(const Key('provider_signup_email_input')),
        'provider@fixora.com',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_password_input')),
        '12345',
      );
      await tester.enterText(
        find.byKey(const Key('provider_signup_confirm_password_input')),
        '12345',
      );
      await tester.tap(find.byKey(const Key('provider_signup_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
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

    testWidgets('8. ProviderSignupScreen submit returns to ProviderLoginScreen with email without calling signup API', (tester) async {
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

      // Verify Provider signup API was NOT called
      expect(mockRepo.signupCallCount, 0);

      // Verify replaced into ProviderLoginScreen with prefilled email
      expect(find.byType(ProviderLoginScreen), findsOneWidget);
      expect(find.text('handyman@fixora.com'), findsOneWidget);
      expect(find.text('Registration details captured. Please log in to continue.'), findsOneWidget);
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
      expect(find.text('Facility Services'), findsOneWidget);
      expect(find.byKey(const Key('provider_header_location')), findsOneWidget);
      expect(find.text('London, UK'), findsOneWidget);
      expect(find.byKey(const Key('provider_header_notification_button')), findsOneWidget);

      // Welcome / Verification card
      expect(find.byKey(const Key('provider_welcome_card')), findsOneWidget);
      expect(find.text('Welcome to Fixora'), findsOneWidget);
      expect(find.text('Complete your company verification to unlock premium jobs.'), findsOneWidget);
      expect(find.byKey(const Key('provider_profile_completion_text')), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);

      // Job Performance
      expect(find.text('JOB PERFORMANCE'), findsOneWidget);
      expect(find.byKey(const Key('provider_active_projects_card')), findsOneWidget);
      expect(find.text('Active Projects'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.byKey(const Key('provider_pending_quotes_card')), findsOneWidget);
      expect(find.text('Pending Quotes'), findsOneWidget);
      expect(find.text('Action Needed'), findsOneWidget);

      // Quick Actions
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.byKey(const Key('provider_action_schedule')), findsOneWidget);
      expect(find.text('Schedule'), findsWidgets);
      expect(find.byKey(const Key('provider_action_rfq_inbox')), findsOneWidget);
      expect(find.text('RFQ Inbox'), findsOneWidget);
      expect(find.byKey(const Key('provider_action_earnings')), findsOneWidget);
      expect(find.text('Earnings'), findsWidgets);
      expect(find.byKey(const Key('provider_action_projects')), findsOneWidget);
      expect(find.text('Projects'), findsWidgets);

      // Upcoming Jobs
      expect(find.text('Upcoming Jobs'), findsOneWidget);
      expect(find.text('View All'), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('ABC Hotel Group • London'), findsOneWidget);
      expect(find.text('Tomorrow at 9:00 AM'), findsOneWidget);
      expect(find.text('HVAC Maintenance'), findsOneWidget);
      expect(find.text('Global Prop • Manchester'), findsOneWidget);
      expect(find.text('In 2 hours'), findsOneWidget);
      expect(find.text('Confirmed'), findsNWidgets(2));

      // Provider Bottom Navigation (4 tabs: Home, Earnings, Schedule, Profile)
      expect(find.byKey(const Key('provider_bottom_nav_home')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_earnings')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_schedule')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_profile')), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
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

      expect(find.text('Apex Facility Solutions'), findsOneWidget);
      expect(find.text('Birmingham, UK'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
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

    testWidgets('15. Provider Login Continue removes LoginScreen from stack (cannot pop back) without calling API', (tester) async {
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

      // Verify NO login API was called
      expect(mockRepo.loginCallCount, 0);

      // Verify ProviderHomeScreen is shown
      expect(find.byType(ProviderHomeScreen), findsOneWidget);

      // Verify Navigator cannot pop (login screen removed from stack)
      final navigatorState = tester.state<NavigatorState>(find.byType(Navigator));
      expect(navigatorState.canPop(), isFalse);
    });

      });
}
