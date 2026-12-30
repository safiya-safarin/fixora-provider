import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/auth/provider_login_screen.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_company_information_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_services_coverage_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_general_settings_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<LoginResponse> login(
    dynamic request, {
    bool isProvider = false,
  }) async {
    return LoginResponse(
      success: true,
      message: 'Login successful',
      token: 'mock-provider-token',
      user: {'accountType': 'Provider', 'email': 'contact@versalcare.com'},
      accountType: 'Provider',
    );
  }

  @override
  Future<String?> resolveAccountType(String token) async => 'Provider';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildTestApp({required Widget child}) {
  final mockRepo = MockAuthRepository();
  final mockNotifRepo = MockNotificationRepository();
  final authProvider = AuthProvider(mockRepo, mockNotifRepo);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(mockNotifRepo),
      ),
    ],
    child: MaterialApp(
      home: child,
      routes: {
        '/provider_login': (_) => const ProviderLoginScreen(),
        '/provider_home': (_) => const ProviderHomeScreen(),
        '/provider_profile': (_) => const ProviderProfileScreen(),
        '/provider_general_settings': (_) => const ProviderGeneralSettingsScreen(),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider General Settings Screen Tests', () {
    testWidgets('1. General Settings screen renders all 5 section cards, header and navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      // App Bar
      expect(find.byKey(const Key('provider_settings_title')), findsOneWidget);
      expect(find.text('General Settings'), findsOneWidget);
      expect(find.byKey(const Key('provider_settings_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_settings_search_button')), findsOneWidget);

      // Section Headers
      expect(find.byKey(const Key('provider_section_account')), findsOneWidget);
      expect(find.text('ACCOUNT'), findsOneWidget);

      // Divider below ACCOUNT heading
      expect(find.byKey(const Key('provider_account_heading_divider')), findsOneWidget);
      final headingDivider = tester.widget<Divider>(find.byKey(const Key('provider_account_heading_divider')));
      expect(headingDivider.color, equals(const Color(0xFFE2E8F0)));
      expect(headingDivider.thickness, equals(1));
      expect(headingDivider.height, equals(1));

      // Verify divider positioning: between heading and account card
      final headingBottom = tester.getBottomLeft(find.byKey(const Key('provider_section_account'))).dy;
      final dividerTop = tester.getTopLeft(find.byKey(const Key('provider_account_heading_divider'))).dy;
      final cardTop = tester.getTopLeft(find.byKey(const Key('provider_card_account'))).dy;
      expect(headingBottom, lessThan(dividerTop));
      expect(dividerTop, lessThan(cardTop));

      expect(find.byKey(const Key('provider_section_notifications')), findsOneWidget);
      expect(find.text('NOTIFICATIONS'), findsOneWidget);
      expect(find.byKey(const Key('provider_section_app_preferences')), findsOneWidget);
      expect(find.text('APP PREFERENCES'), findsOneWidget);
      expect(find.byKey(const Key('provider_section_company_preferences')), findsOneWidget);
      expect(find.text('COMPANY PREFERENCES'), findsOneWidget);
      expect(find.byKey(const Key('provider_section_legal_info')), findsOneWidget);
      expect(find.text('LEGAL & INFORMATION'), findsOneWidget);

      // Bottom Actions
      expect(find.byKey(const Key('provider_btn_contact_support')), findsOneWidget);
      expect(find.text('Contact MasonBees Support'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_logout')), findsOneWidget);
      expect(find.text('Log Out'), findsOneWidget);

      // Provider Bottom Navigation
      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });

    testWidgets('2. Account section contains all five options with correct titles', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_item_company_account')), findsOneWidget);
      expect(find.text('Company Account'), findsOneWidget);

      expect(find.byKey(const Key('provider_item_account_security')), findsOneWidget);
      expect(find.text('Account Security'), findsOneWidget);

      expect(find.byKey(const Key('provider_item_change_password')), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);

      expect(find.byKey(const Key('provider_item_two_factor_auth')), findsOneWidget);
      expect(find.text('Two-Factor Authentication'), findsOneWidget);

      expect(find.byKey(const Key('provider_item_manage_sessions')), findsOneWidget);
      expect(find.text('Manage Login Sessions'), findsOneWidget);
    });

    testWidgets('3. Account menu navigation works: Company Account opens ProviderCompanyInformationScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_item_company_account')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderCompanyInformationScreen), findsOneWidget);

      // Tap back to return
      await tester.tap(find.byKey(const Key('provider_company_info_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderGeneralSettingsScreen), findsOneWidget);
    });

    testWidgets('4. All five notification toggles work independently and match initial defaults', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      // Check defaults from Screenshot 1:
      // Job Request: ON, Job Updates: ON, Payment: ON, Email: OFF, Push: ON
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_job_requests'))).value, isTrue);
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_job_updates'))).value, isTrue);
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_payment_notifications'))).value, isTrue);
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_email_notifications'))).value, isFalse);
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_push_notifications'))).value, isTrue);

      // Toggle Email ON
      await tester.tap(find.byKey(const Key('provider_switch_email_notifications')));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_email_notifications'))).value, isTrue);

      // Toggle Job Requests OFF
      await tester.tap(find.byKey(const Key('provider_switch_job_requests')));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_job_requests'))).value, isFalse);
    });

    testWidgets('5. Notification preferences persist after reopening', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Pre-save custom preferences
      await SharedPreferencesHelper.saveProviderNotificationSetting(
          SharedPreferencesHelper.providerEmailNotifsKey, true);
      await SharedPreferencesHelper.saveProviderNotificationSetting(
          SharedPreferencesHelper.providerJobUpdatesNotifsKey, false);

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_email_notifications'))).value, isTrue);
      expect(tester.widget<Switch>(find.byKey(const Key('provider_switch_job_updates'))).value, isFalse);
    });

    testWidgets('6. Language selection opens dialog, updates value and persists', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_pref_language_value')), findsOneWidget);
      expect(find.text('English (UK)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_item_pref_language')));
      await tester.pumpAndSettle();

      expect(find.text('Select Language'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);

      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();

      expect(find.text('Français'), findsOneWidget);

      final pref = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerLanguageKey,
          defaultValue: '');
      expect(pref, equals('Français'));
    });

    testWidgets('7. Currency selection opens dialog, updates value and persists', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_pref_currency_value')), findsOneWidget);
      expect(find.text('GBP (£)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_item_pref_currency')));
      await tester.pumpAndSettle();

      expect(find.text('Select Currency'), findsOneWidget);
      expect(find.text('EUR (€)'), findsOneWidget);

      await tester.tap(find.text('EUR (€)'));
      await tester.pumpAndSettle();

      expect(find.text('EUR (€)'), findsOneWidget);

      final pref = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerCurrencyKey,
          defaultValue: '');
      expect(pref, equals('EUR (€)'));
    });

    testWidgets('8. Timezone selection opens dialog, updates value and persists', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_pref_timezone_value')), findsOneWidget);
      expect(find.text('Europe/London'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_item_pref_timezone')));
      await tester.pumpAndSettle();

      expect(find.text('Select Time Zone'), findsOneWidget);
      expect(find.text('Europe/Paris'), findsOneWidget);

      await tester.tap(find.text('Europe/Paris'));
      await tester.pumpAndSettle();

      expect(find.text('Europe/Paris'), findsOneWidget);

      final pref = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerTimezoneKey,
          defaultValue: '');
      expect(pref, equals('Europe/Paris'));
    });

    testWidgets('9. Date format selection opens dialog, updates value and persists', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_pref_date_format_value')), findsOneWidget);
      expect(find.text('DD/MM/YYYY'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_item_pref_date_format')));
      await tester.pumpAndSettle();

      expect(find.text('Select Date Format'), findsOneWidget);
      expect(find.text('YYYY-MM-DD'), findsOneWidget);

      await tester.tap(find.text('YYYY-MM-DD'));
      await tester.pumpAndSettle();

      expect(find.text('YYYY-MM-DD'), findsOneWidget);

      final pref = await SharedPreferencesHelper.getProviderAppPreference(
          SharedPreferencesHelper.providerDateFormatKey,
          defaultValue: '');
      expect(pref, equals('YYYY-MM-DD'));
    });

    testWidgets('10. Company Preferences navigation connects to ProviderServicesCoverageScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      // Tap Default Working Hours -> Navigates to ProviderServicesCoverageScreen
      await tester.tap(find.byKey(const Key('provider_item_default_working_hours')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderServicesCoverageScreen), findsOneWidget);

      // Back navigation returns
      await tester.tap(find.byKey(const Key('provider_services_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderGeneralSettingsScreen), findsOneWidget);
    });

    testWidgets('11. Terms & Conditions opens informative legal viewer dialog', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_item_terms_conditions')));
      await tester.pumpAndSettle();

      expect(find.text('Terms & Conditions'), findsWidgets);
      expect(find.text('Close'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('12. Privacy Policy opens informative privacy viewer dialog', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_item_privacy_policy')));
      await tester.pumpAndSettle();

      expect(find.text('Privacy Policy'), findsWidgets);
      expect(find.text('Close'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('13. App version displays dynamically', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_item_app_version')), findsOneWidget);
      expect(find.byKey(const Key('provider_app_version_value')), findsOneWidget);
    });

    testWidgets('14. Contact Support action opens provider support information dialog', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_contact_support')));
      await tester.pumpAndSettle();

      expect(find.text('Contact MasonBees Support'), findsWidgets);
      expect(find.text('Close'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('15. Logout button displays confirmation dialog and cancel keeps user on screen', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_logout')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_settings_confirm_logout_dialog')), findsOneWidget);
      expect(find.text('Are you sure you want to log out of your provider account?'), findsOneWidget);

      // Tap Cancel
      await tester.tap(find.byKey(const Key('provider_btn_cancel_logout')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderGeneralSettingsScreen), findsOneWidget);
    });

    testWidgets('16. Logout clears Provider-only data and demo session keys', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderDemoSession();
      await SharedPreferencesHelper.saveProviderBankDetails({'bankName': 'Barclays'});
      await SharedPreferencesHelper.saveProviderAppPreference(
          SharedPreferencesHelper.providerLanguageKey, 'Français');

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_logout')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_confirm_logout')));
      await tester.pumpAndSettle();

      // Verify provider keys cleared
      final bank = await SharedPreferencesHelper.getProviderBankDetails();
      expect(bank, isNull);
      final role = await SharedPreferencesHelper.getUserRole();
      expect(role, isNull);
    });

    testWidgets('17. Logout navigates to Role Selection and clears navigation stack', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderDemoSession();

      await tester.pumpWidget(
        buildTestApp(child: const ProviderGeneralSettingsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_logout')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_confirm_logout')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderLoginScreen), findsOneWidget);
      expect(find.byType(ProviderGeneralSettingsScreen), findsNothing);

      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      expect(nav.canPop(), isFalse);
    });

    testWidgets('18. Domestic and Commercial settings and sessions remain completely unaffected by Provider operations', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Save Domestic session & properties
      await SharedPreferencesHelper.saveToken('domestic-auth-token-12345');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_name', 'Domestic Homeowner');

      // Save Provider notification preference
      await SharedPreferencesHelper.saveProviderNotificationSetting(
          SharedPreferencesHelper.providerJobRequestNotifsKey, false);

      // Perform provider session clearing
      await SharedPreferencesHelper.clearProviderDemoSession();

      // Domestic session and preferences are completely intact
      final domesticToken = await SharedPreferencesHelper.getToken();
      expect(domesticToken, equals('domestic-auth-token-12345'));
      final domesticName = prefs.getString('domestic_user_name');
      expect(domesticName, equals('Domestic Homeowner'));
    });
  });
}

