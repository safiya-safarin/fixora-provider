import 'dart:convert';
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
import 'package:fixora_provider/provider/screens/profile/bank_payout/provider_bank_payout_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_general_settings_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_help_support_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_company_information_step.dart';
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
      token: 'mock-provider-jwt',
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

Widget buildTestApp({required Widget child, AuthProvider? authProvider}) {
  final mockRepo = MockAuthRepository();
  final mockNotifRepo = MockNotificationRepository();
  final effectiveAuthProvider =
      authProvider ?? AuthProvider(mockRepo, mockNotifRepo);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: effectiveAuthProvider),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(mockNotifRepo),
      ),
    ],
    child: MaterialApp(
      home: child,
      routes: {'/provider_login': (_) => const ProviderLoginScreen()},
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider Profile Screen & Bottom Navigation Tests', () {
    testWidgets(
      '1. ProviderProfileScreen renders all header and company info card elements matching reference screenshot',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderProfileScreen()),
        );
        await tester.pumpAndSettle();

        // Header title and action
        expect(find.text('Profile'), findsWidgets);
        expect(
          find.byKey(const Key('provider_profile_edit_button')),
          findsOneWidget,
        );
        expect(find.text('Edit Profile'), findsOneWidget);

        // Company info card elements
        expect(
          find.byKey(const Key('provider_profile_company_name')),
          findsOneWidget,
        );
        expect(find.text('Versal Care Solutions'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_profile_contact_person')),
          findsOneWidget,
        );
        expect(find.text('Alex Thompson'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_profile_verified_badge')),
          findsOneWidget,
        );
        expect(find.text('VERIFIED'), findsOneWidget);

        // Email and phone
        expect(find.byKey(const Key('provider_profile_email')), findsOneWidget);
        expect(find.text('contact@versalcare.com'), findsOneWidget);
        expect(find.byKey(const Key('provider_profile_phone')), findsOneWidget);
        expect(find.text('+44 20 7123 4567'), findsOneWidget);
      },
    );

    testWidgets(
      '2. Edit Profile action navigates to Company Information in edit mode',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderProfileScreen()),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('provider_profile_edit_button')));
        await tester.pumpAndSettle();

        expect(find.text('Company Information'), findsOneWidget);
      },
    );

    testWidgets('3. Company Management menu items render and handle taps cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderProfileScreen()),
      );
      await tester.pumpAndSettle();

      // Section Header
      expect(find.text('COMPANY MANAGEMENT'), findsOneWidget);

      // 3 items
      expect(
        find.byKey(const Key('provider_menu_company_info')),
        findsOneWidget,
      );
      expect(find.text('Company Information'), findsOneWidget);
      expect(
        find.byKey(const Key('provider_menu_services_coverage')),
        findsOneWidget,
      );
      expect(find.text('Services & Coverage'), findsOneWidget);
      expect(
        find.byKey(const Key('provider_menu_documents_verification')),
        findsOneWidget,
      );
      expect(find.text('Documents & Verification'), findsOneWidget);

      // Tap Company Information -> Navigates to ProviderCompanyInformationScreen
      await tester.tap(find.byKey(const Key('provider_menu_company_info')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderCompanyInformationScreen), findsOneWidget);

      // Tap back button to return to Profile
      await tester.tap(
        find.byKey(const Key('provider_company_info_back_button')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProfileScreen), findsOneWidget);

      // Tap Services & Coverage -> Navigates to ProviderServicesCoverageScreen
      await tester.tap(
        find.byKey(const Key('provider_menu_services_coverage')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProviderServicesCoverageScreen), findsOneWidget);

      // Tap back button to return to Profile
      await tester.tap(find.byKey(const Key('provider_services_back_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProfileScreen), findsOneWidget);

      // Tap Documents & Verification -> Navigates to ProviderCompanyInformationStep
      await tester.tap(
        find.byKey(const Key('provider_menu_documents_verification')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProviderCompanyInformationStep), findsOneWidget);

      // Return to Profile
      await tester.tap(
        find.byKey(const Key('provider_verification_back_button')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProfileScreen), findsOneWidget);
    });

    testWidgets(
      '4. Settings & Finance menu items render and handle taps cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderProfileScreen()),
        );
        await tester.pumpAndSettle();

        // Section Header
        expect(find.text('SETTINGS & FINANCE'), findsOneWidget);

        // 3 items
        expect(
          find.byKey(const Key('provider_menu_bank_payout')),
          findsOneWidget,
        );
        expect(find.text('Bank & Payout Settings'), findsOneWidget);
        expect(find.text('Manage bank accounts and payments'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_menu_general_settings')),
          findsOneWidget,
        );
        expect(find.text('General Settings'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_menu_help_support')),
          findsOneWidget,
        );
        expect(find.text('Help & Support'), findsOneWidget);

        // Tap Bank & Payout -> Navigates to ProviderBankPayoutScreen
        await tester.tap(find.byKey(const Key('provider_menu_bank_payout')));
        await tester.pumpAndSettle();
        expect(find.byType(ProviderBankPayoutScreen), findsOneWidget);

        // Tap Back to return to Profile
        await tester.tap(
          find.byKey(const Key('provider_bank_payout_back_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ProviderProfileScreen), findsOneWidget);

        // Tap General Settings -> Navigates to ProviderGeneralSettingsScreen
        await tester.tap(
          find.byKey(const Key('provider_menu_general_settings')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ProviderGeneralSettingsScreen), findsOneWidget);

        // Tap Back to return to Profile
        await tester.tap(
          find.byKey(const Key('provider_settings_back_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ProviderProfileScreen), findsOneWidget);

        // Tap Help & Support -> Navigates to ProviderHelpSupportScreen
        await tester.tap(find.byKey(const Key('provider_menu_help_support')));
        await tester.pumpAndSettle();
        expect(find.byType(ProviderHelpSupportScreen), findsOneWidget);

        // Tap Back to return to Profile
        await tester.tap(
          find.byKey(const Key('provider_help_support_back_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ProviderProfileScreen), findsOneWidget);
      },
    );

    testWidgets('5. Footer renders security branding and version information', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderProfileScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_profile_footer')), findsOneWidget);
      expect(find.text('Securely managed by Versal Axis'), findsOneWidget);
    });

    testWidgets(
      '6. Dynamic session profile data loads into ProviderProfileScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        // Save custom provider session in SharedPreferences
        await SharedPreferencesHelper.saveProviderDemoSession(
          email: 'support@apexpro.co.uk',
          companyName: 'Apex Pro Services Ltd',
          contactPerson: 'David Miller',
          phone: '+44 7900 123456',
        );

        await tester.pumpWidget(
          buildTestApp(child: const ProviderProfileScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Apex Pro Services Ltd'), findsOneWidget);
        expect(find.text('David Miller'), findsOneWidget);
        expect(find.text('support@apexpro.co.uk'), findsOneWidget);
        expect(find.text('+44 7900 123456'), findsOneWidget);
      },
    );

    testWidgets('7. Unverified provider profile renders pending badge', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveUserInfo(
        jsonEncode({
          'companyName': 'Fresh Start Cleaning',
          'isVerified': false,
        }),
      );

      await tester.pumpWidget(
        buildTestApp(child: const ProviderProfileScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('PENDING VERIFICATION'), findsOneWidget);
      expect(find.text('VERIFIED'), findsNothing);
    });

    testWidgets('8. Provider Profile uses the five-tab navigation at 392x850', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderProfileScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
      final nav = tester.widget<ProviderBottomNavWidget>(
        find.byType(ProviderBottomNavWidget),
      );
      expect(nav.currentIndex, 4);
      for (final key in [
        const Key('provider_bottom_nav_home'),
        const Key('provider_bottom_nav_jobs'),
        const Key('provider_bottom_nav_projects'),
        const Key('provider_bottom_nav_earnings'),
        const Key('provider_bottom_nav_profile'),
      ]) {
        expect(find.byKey(key), findsOneWidget);
      }
      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('earnings'), findsOneWidget);
      expect(find.text('Schedule'), findsNothing);
      expect(find.text('Messages'), findsNothing);
      final activeProfileIcon = tester.widget<Icon>(
        find.descendant(
          of: find.byKey(const Key('provider_bottom_nav_profile')),
          matching: find.byIcon(Icons.person_rounded),
        ),
      );
      expect(activeProfileIcon.color, const Color(0xFF0F766E));
      final activeProfileLabel = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('provider_bottom_nav_profile')),
          matching: find.text('Profile'),
        ),
      );
      expect(activeProfileLabel.style?.color, const Color(0xFF0F766E));
      expect(tester.takeException(), isNull);
    });

    testWidgets('5-tab navigation shows Profile at index 4 without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const Scaffold(
            backgroundColor: Color(0xFFFAF6F0),
            bottomNavigationBar: ProviderBottomNavWidget(currentIndex: 4),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final key in [
        const Key('provider_bottom_nav_home'),
        const Key('provider_bottom_nav_jobs'),
        const Key('provider_bottom_nav_projects'),
        const Key('provider_bottom_nav_earnings'),
        const Key('provider_bottom_nav_profile'),
      ]) {
        expect(find.byKey(key), findsOneWidget);
      }

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Company'), findsNothing);
      final activeProfileIcon = tester.widget<Icon>(
        find.byIcon(Icons.person_rounded),
      );
      expect(activeProfileIcon.color, const Color(0xFF0F766E));
      final profileLabel = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('provider_bottom_nav_profile')),
          matching: find.text('Profile'),
        ),
      );
      expect(profileLabel.style?.color, const Color(0xFF0F766E));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        buildTestApp(
          child: const Scaffold(
            backgroundColor: Color(0xFFFAF6F0),
            bottomNavigationBar: ProviderBottomNavWidget(currentIndex: 2),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final inactiveProfileIcon = tester.widget<Icon>(
        find.byIcon(Icons.person_outline_rounded),
      );
      expect(inactiveProfileIcon.color, const Color(0xFF64748B));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '9. Bottom navigation transitions between ProviderHomeScreen and ProviderProfileScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderHomeScreen()),
        );
        await tester.pumpAndSettle();

        // Starts on ProviderHomeScreen
        expect(find.byType(ProviderHomeScreen), findsOneWidget);
        expect(find.byType(ProviderProfileScreen), findsNothing);

        // Tap Profile tab in bottom navigation
        await tester.tap(find.byKey(const Key('provider_bottom_nav_profile')));
        await tester.pumpAndSettle();

        // Navigated to ProviderProfileScreen
        expect(find.byType(ProviderProfileScreen), findsOneWidget);

        // Tap Home tab in bottom navigation
        await tester.tap(find.byKey(const Key('provider_bottom_nav_home')));
        await tester.pumpAndSettle();

        // Navigated back to ProviderHomeScreen
        expect(find.byType(ProviderHomeScreen), findsOneWidget);
      },
    );

    testWidgets(
      '10. ProviderHomeScreen header avatar navigates directly to ProviderProfileScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderHomeScreen()),
        );
        await tester.pumpAndSettle();

        // Tap Avatar in header
        await tester.tap(
          find.byKey(const Key('provider_header_avatar_button')),
        );
        await tester.pumpAndSettle();

        // Landed on ProviderProfileScreen
        expect(find.byType(ProviderProfileScreen), findsOneWidget);
      },
    );

    testWidgets(
      '11. Logout on ProviderProfileScreen cancels cleanly when Cancel is tapped',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await SharedPreferencesHelper.saveProviderDemoSession();

        await tester.pumpWidget(
          buildTestApp(child: const ProviderProfileScreen()),
        );
        await tester.pumpAndSettle();

        // Tap Logout button
        await tester.tap(
          find.byKey(const Key('provider_profile_logout_button')),
        );
        await tester.pumpAndSettle();

        // Confirmation dialog is displayed
        expect(
          find.text(
            'Are you sure you want to log out of your provider account?',
          ),
          findsOneWidget,
        );

        // Tap Cancel
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        // Dialog closed, session preserved
        expect(find.byType(ProviderProfileScreen), findsOneWidget);
        final isDemo = await SharedPreferencesHelper.isProviderDemoSession();
        expect(isDemo, isTrue);
      },
    );

    testWidgets(
      '12. Logout on ProviderProfileScreen clears ONLY provider session and navigates to ProviderLoginScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        // Save provider session
        await SharedPreferencesHelper.saveProviderDemoSession();
        // Also save some requester/domestic data to ensure complete isolation
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('landlord_email', 'domestic.owner@fixora.co.uk');

        await tester.pumpWidget(
          buildTestApp(child: const ProviderProfileScreen()),
        );
        await tester.pumpAndSettle();

        // Tap Logout button
        await tester.tap(
          find.byKey(const Key('provider_profile_logout_button')),
        );
        await tester.pumpAndSettle();

        // Tap Confirm in dialog
        await tester.tap(
          find.byKey(const Key('provider_profile_confirm_logout_button')),
        );
        await tester.pumpAndSettle();

        // Landed on ProviderLoginScreen
        expect(find.byType(ProviderLoginScreen), findsOneWidget);
        expect(find.byType(ProviderProfileScreen), findsNothing);

        // Navigation stack is cleared
        final navigatorState = tester.state<NavigatorState>(
          find.byType(Navigator),
        );
        expect(navigatorState.canPop(), isFalse);

        // Provider session is cleared
        final isDemo = await SharedPreferencesHelper.isProviderDemoSession();
        expect(isDemo, isFalse);
        final role = await SharedPreferencesHelper.getUserRole();
        expect(role, isNull);

        // Domestic data is completely unaffected
        final landlordEmail = await SharedPreferencesHelper.getLandlordEmail();
        expect(landlordEmail, 'domestic.owner@fixora.co.uk');
      },
    );
  });
}
