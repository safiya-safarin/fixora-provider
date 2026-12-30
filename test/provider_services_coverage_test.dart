import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_services_coverage_screen.dart';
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
      token: 'mock-provider-jwt-token',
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
        '/provider_home': (_) => const ProviderHomeScreen(),
        '/provider_profile': (_) => const ProviderProfileScreen(),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider Services & Coverage Screen Tests', () {
    testWidgets('1. Services & Coverage screen renders all cards, headers, and footer matching designs', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // App Bar
      expect(find.text('Services & Coverage'), findsOneWidget);
      expect(find.byKey(const Key('provider_services_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_services_header_save_button')), findsOneWidget);

      // Section Headings
      expect(find.text('SERVICES OFFERED'), findsOneWidget);
      expect(find.text('SERVICE COVERAGE'), findsOneWidget);
      expect(find.text('ADDITIONAL DETAILS'), findsOneWidget);

      // Bottom Actions
      expect(find.byKey(const Key('provider_btn_save_changes')), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_cancel')), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Security Footer
      expect(find.byKey(const Key('provider_services_coverage_footer')), findsOneWidget);
      expect(find.text('Securely managed by Versal Axis'), findsOneWidget);

      // Bottom Navigation Bar with the shared five-tab layout
      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_home')), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_jobs')), findsOneWidget);
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_projects')), findsOneWidget);
      expect(find.text('Projects'), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_earnings')), findsOneWidget);
      expect(find.text('earnings'), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_profile')), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('2. Initial 3 services render with exact default switch states', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // Plumbing: ON
      final plumbingSwitch = tester.widget<Switch>(find.byKey(const Key('provider_service_switch_plumbing')));
      expect(plumbingSwitch.value, isTrue);
      expect(find.text('Plumbing'), findsOneWidget);

      // Electrical: ON
      final electricalSwitch = tester.widget<Switch>(find.byKey(const Key('provider_service_switch_electrical')));
      expect(electricalSwitch.value, isTrue);
      expect(find.text('Electrical'), findsOneWidget);

      // HVAC & Air Conditioning: OFF
      final hvacSwitch = tester.widget<Switch>(find.byKey(const Key('provider_service_switch_hvac')));
      expect(hvacSwitch.value, isFalse);
      expect(find.text('HVAC & Air Conditioning'), findsOneWidget);
    });

    testWidgets('3. Service switches toggle state immediately', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // Toggle HVAC ON
      await tester.tap(find.byKey(const Key('provider_service_switch_hvac')));
      await tester.pumpAndSettle();
      var hvacSwitch = tester.widget<Switch>(find.byKey(const Key('provider_service_switch_hvac')));
      expect(hvacSwitch.value, isTrue);

      // Toggle Plumbing OFF
      await tester.tap(find.byKey(const Key('provider_service_switch_plumbing')));
      await tester.pumpAndSettle();
      var plumbingSwitch = tester.widget<Switch>(find.byKey(const Key('provider_service_switch_plumbing')));
      expect(plumbingSwitch.value, isFalse);
    });

    testWidgets('4. Show 5 More Services expands and collapses cleanly', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // Initially additional services are hidden
      expect(find.text('Carpentry & Joinery'), findsNothing);
      expect(find.text('Painting & Decorating'), findsNothing);
      expect(find.text('Roofing & Guttering'), findsNothing);
      expect(find.text('Cleaning & Janitorial'), findsNothing);
      expect(find.text('Security & Fire Safety'), findsNothing);
      expect(find.text('Show 5 More Services'), findsOneWidget);

      // Tap to expand
      await tester.tap(find.byKey(const Key('provider_btn_toggle_more_services')));
      await tester.pumpAndSettle();

      // Additional services are now visible
      expect(find.text('Carpentry & Joinery'), findsOneWidget);
      expect(find.text('Painting & Decorating'), findsOneWidget);
      expect(find.text('Roofing & Guttering'), findsOneWidget);
      expect(find.text('Cleaning & Janitorial'), findsOneWidget);
      expect(find.text('Security & Fire Safety'), findsOneWidget);
      expect(find.text('Show Less Services'), findsOneWidget);

      // Toggle one of the expanded services
      await tester.tap(find.byKey(const Key('provider_service_switch_carpentry')));
      await tester.pumpAndSettle();
      final carpentrySwitch = tester.widget<Switch>(find.byKey(const Key('provider_service_switch_carpentry')));
      expect(carpentrySwitch.value, isTrue);

      // Tap to collapse
      await tester.tap(find.byKey(const Key('provider_btn_toggle_more_services')));
      await tester.pumpAndSettle();

      expect(find.text('Carpentry & Joinery'), findsNothing);
      expect(find.text('Show 5 More Services'), findsOneWidget);
    });

    testWidgets('5. Plumbing description textarea accepts and retains multiline text', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Residential and commercial plumbing repairs, leak detection, and installations.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('provider_service_desc_plumbing')),
        'Emergency 24hr commercial plumbing, pipe relining, boiler servicing.',
      );
      await tester.pumpAndSettle();

      expect(find.text('Emergency 24hr commercial plumbing, pipe relining, boiler servicing.'), findsOneWidget);
    });

    testWidgets('6. Coverage chips render and delete on close icon tap', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // 3 initial chips
      expect(find.text('London (Central)'), findsOneWidget);
      expect(find.text('Greater London'), findsOneWidget);
      expect(find.text('W1B, W1C'), findsOneWidget);

      // Delete first chip 'London (Central)'
      await tester.tap(find.byKey(const Key('provider_chip_remove_0')));
      await tester.pumpAndSettle();

      expect(find.text('London (Central)'), findsNothing);
      expect(find.text('Greater London'), findsOneWidget);
      expect(find.text('W1B, W1C'), findsOneWidget);
    });

    testWidgets('7. Region dropdown updates selection cleanly', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Select Region'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_dropdown_region')));
      await tester.pumpAndSettle();

      // Tap 'Midlands' in dropdown
      await tester.tap(find.text('Midlands').last);
      await tester.pumpAndSettle();

      expect(find.text('Midlands'), findsOneWidget);
    });

    testWidgets('8. Adding city or postcode creates new chip and clears input field', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_city_postcode')),
        'Birmingham B1',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_add_location')));
      await tester.pumpAndSettle();

      expect(find.text('Birmingham B1'), findsOneWidget);

      final inputField = tester.widget<TextFormField>(find.byKey(const Key('provider_input_city_postcode')));
      expect(inputField.controller?.text, isEmpty);
    });

    testWidgets('9. Adding duplicate coverage location is rejected with clear error', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // Try adding 'greater london' which already exists (case-insensitive)
      await tester.enterText(
        find.byKey(const Key('provider_input_city_postcode')),
        'greater london',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_add_location')));
      await tester.pumpAndSettle();

      expect(find.text('Location already added to coverage areas.'), findsOneWidget);
    });

    testWidgets('10. Adding empty coverage location displays validation error', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_add_location')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a postcode or city.'), findsOneWidget);
    });

    testWidgets('11. Emergency Services toggle updates state immediately', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      var emergencySwitch = tester.widget<Switch>(find.byKey(const Key('provider_switch_emergency_services')));
      expect(emergencySwitch.value, isTrue);

      await tester.tap(find.byKey(const Key('provider_switch_emergency_services')));
      await tester.pumpAndSettle();

      emergencySwitch = tester.widget<Switch>(find.byKey(const Key('provider_switch_emergency_services')));
      expect(emergencySwitch.value, isFalse);
    });

    testWidgets('12. Operating hours display renders and Edit opens hours dialog', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_operating_hours_display')), findsOneWidget);
      expect(find.text('08:00 - 18:00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_btn_edit_hours')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_hours_dialog')), findsOneWidget);
      expect(find.text('Edit Operating Hours'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_pick_opening_time')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_pick_closing_time')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_save_hours_dialog')), findsOneWidget);

      // Tap Apply to close dialog
      await tester.tap(find.byKey(const Key('provider_btn_save_hours_dialog')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_hours_dialog')), findsNothing);
    });

    testWidgets('13. Provider notes textarea accepts and retains multiline text', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_notes')),
        'We require 24 hours advance notice for scheduled commercial inspections.\nCallout fee applies after 20:00.',
      );
      await tester.pumpAndSettle();

      expect(find.text('We require 24 hours advance notice for scheduled commercial inspections.\nCallout fee applies after 20:00.'), findsOneWidget);
    });

    testWidgets('14. Validating at least one service offered must be enabled before saving', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // Turn off Plumbing and Electrical (the only two initially on)
      await tester.tap(find.byKey(const Key('provider_service_switch_plumbing')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('provider_service_switch_electrical')));
      await tester.pumpAndSettle();

      // Tap Save Changes
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_changes')));
      await tester.tap(find.byKey(const Key('provider_btn_save_changes')));
      await tester.pumpAndSettle();

      expect(find.text('Please enable at least one service offered.'), findsOneWidget);
    });

    testWidgets('15. Save Changes persists state locally and displays pending backend message', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      // Change notes
      await tester.enterText(
        find.byKey(const Key('provider_input_notes')),
        'Test provider coverage notes persistence.',
      );
      await tester.pumpAndSettle();

      // Tap Save Changes
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_changes')));
      await tester.tap(find.byKey(const Key('provider_btn_save_changes')));
      await tester.pumpAndSettle();

      // Check snackbar
      expect(find.text('Services & coverage saved successfully.'), findsOneWidget);

      // Verify SharedPreferencesHelper has stored the data
      final savedData = await SharedPreferencesHelper.getProviderServicesCoverage();
      expect(savedData, isNotNull);
      expect(savedData!['notes'], equals('Test provider coverage notes persistence.'));
    });

    testWidgets('16. Cancel button shows discard confirmation dialog when dirty', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProviderServicesCoverageScreen()),
              ),
              child: const Text('Open Services Coverage'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open screen
      await tester.tap(find.text('Open Services Coverage'));
      await tester.pumpAndSettle();

      // Modify something to mark dirty
      await tester.tap(find.byKey(const Key('provider_service_switch_hvac')));
      await tester.pumpAndSettle();

      // Tap Cancel
      await tester.ensureVisible(find.byKey(const Key('provider_btn_cancel')));
      await tester.tap(find.byKey(const Key('provider_btn_cancel')));
      await tester.pumpAndSettle();

      // Discard Dialog appears
      expect(find.text('Discard Changes?'), findsOneWidget);
      expect(find.text('Keep Editing'), findsOneWidget);
      expect(find.byKey(const Key('provider_services_confirm_discard_button')), findsOneWidget);

      // Tap Discard
      await tester.tap(find.byKey(const Key('provider_services_confirm_discard_button')));
      await tester.pumpAndSettle();

      // Screen popped back to parent
      expect(find.byType(ProviderServicesCoverageScreen), findsNothing);
    });

    testWidgets('17. Header Save button triggers save and persists data', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderServicesCoverageScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_services_header_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Services & coverage saved successfully.'), findsOneWidget);
    });
  });
}
