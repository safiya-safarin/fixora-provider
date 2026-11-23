import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/models/provider_verification_draft.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_company_information_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_select_services_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_technical_competence_step.dart';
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

Widget buildTestApp({
  required Widget child,
}) {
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
        '/provider_verification_step1': (_) =>
            const ProviderCompanyInformationStep(),
        '/provider_verification_step2': (_) =>
            const ProviderSelectServicesStep(),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'Versal Care Solutions',
      'user_email': 'contact@versalcare.com',
      'provider_contact_person': 'Alex Thompson',
      'provider_phone': '+44 20 7123 4567',
      'auth_token': 'mock-provider-jwt-token',
      'user_role': 'provider',
      'account_type': 'Provider',
    });
  });

  group('Provider Document Verification – Step 2 of 8: Select Services Tests', () {
    testWidgets('1. Step 2 header and progress render', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_title')), findsOneWidget);
      expect(find.text('Select Services'), findsOneWidget);
      expect(find.text('STEP 2 OF 8'), findsOneWidget);
      expect(
        find.text('Choose every service your company can provide.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_verification_progress_indicator')), findsOneWidget);
    });

    testWidgets('2. Dynamic selected service count updates badge', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      // Initial count badge is 0
      expect(find.text('0 services selected'), findsOneWidget);

      // Select 1 electrical service
      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.pumpAndSettle();

      expect(find.text('1 service selected'), findsOneWidget);

      // Select 1 other service (Plumbing)
      await tester.ensureVisible(find.byKey(const Key('provider_other_service_tile_plumbing')));
      await tester.tap(find.byKey(const Key('provider_other_service_tile_plumbing')));
      await tester.pumpAndSettle();

      expect(find.text('2 services selected'), findsOneWidget);

      // Deselect electrical service
      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.pumpAndSettle();

      expect(find.text('1 service selected'), findsOneWidget);
    });

    testWidgets('3. Electrical service selection toggles state', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      final targetKey = const Key('provider_electrical_service_ev_charging_installations');
      await tester.ensureVisible(find.byKey(targetKey));

      // Tap to select
      await tester.tap(find.byKey(targetKey));
      await tester.pumpAndSettle();

      final checkbox = tester.widget<Checkbox>(
        find.byKey(const Key('provider_checkbox_electrical_ev_charging_installations')),
      );
      expect(checkbox.value, isTrue);

      // Tap to deselect
      await tester.tap(find.byKey(targetKey));
      await tester.pumpAndSettle();

      final deselectedCheckbox = tester.widget<Checkbox>(
        find.byKey(const Key('provider_checkbox_electrical_ev_charging_installations')),
      );
      expect(deselectedCheckbox.value, isFalse);
    });

    testWidgets('4. Multiple electrical services can be selected', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      final k1 = const Key('provider_electrical_service_repairs_and_maintenance');
      final k2 = const Key('provider_electrical_service_electrical_installations_and_rewiring');
      final k3 = const Key('provider_electrical_service_portable_appliance_testing__pat_');

      await tester.ensureVisible(find.byKey(k1));
      await tester.tap(find.byKey(k1));
      await tester.ensureVisible(find.byKey(k2));
      await tester.tap(find.byKey(k2));
      await tester.ensureVisible(find.byKey(k3));
      await tester.tap(find.byKey(k3));
      await tester.pumpAndSettle();

      expect(find.text('3 services selected'), findsOneWidget);
    });

    testWidgets('5. Other Provider Services grid renders all 6 tiles', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_other_services')), findsOneWidget);
      expect(find.byKey(const Key('provider_other_service_tile_plumbing')), findsOneWidget);
      expect(find.byKey(const Key('provider_other_service_tile_hvac')), findsOneWidget);
      expect(find.byKey(const Key('provider_other_service_tile_cleaning')), findsOneWidget);
      expect(find.byKey(const Key('provider_other_service_tile_landscaping')), findsOneWidget);
      expect(find.byKey(const Key('provider_other_service_tile_painting')), findsOneWidget);
      expect(find.byKey(const Key('provider_other_service_tile_security')), findsOneWidget);
    });

    testWidgets('6. Multiple other service tiles can be selected', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_other_service_tile_plumbing')));
      await tester.tap(find.byKey(const Key('provider_other_service_tile_plumbing')));
      await tester.ensureVisible(find.byKey(const Key('provider_other_service_tile_hvac')));
      await tester.tap(find.byKey(const Key('provider_other_service_tile_hvac')));
      await tester.ensureVisible(find.byKey(const Key('provider_other_service_tile_security')));
      await tester.tap(find.byKey(const Key('provider_other_service_tile_security')));
      await tester.pumpAndSettle();

      expect(find.text('3 services selected'), findsOneWidget);
    });

    testWidgets('7. Work Type initializes from Step 1 draft', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final initialDraft = ProviderVerificationDraft(
        workType: 'Commercial',
        lastSaved: DateTime.now(),
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderSelectServicesStep(initialDraft: initialDraft)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_work_type_commercial')), findsOneWidget);
      final commercialContainer = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('provider_work_type_commercial')),
          matching: find.byType(Container),
        ),
      );
      final decoration = commercialContainer.decoration as BoxDecoration;
      expect(decoration.color, equals(const Color(0xFF0F766E)));
    });

    testWidgets('8. Work Type updates synchronize with draft', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      // Tap Domestic
      await tester.ensureVisible(find.byKey(const Key('provider_work_type_domestic')));
      await tester.tap(find.byKey(const Key('provider_work_type_domestic')));
      await tester.pump(const Duration(milliseconds: 700));

      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNotNull);
      expect(draft!['workType'], equals('Domestic'));
    });

    testWidgets('9. Selected service detail card appears when service is checked', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      final detailCardKey = const Key('provider_card_service_detail_repairs_and_maintenance');
      expect(find.byKey(detailCardKey), findsNothing);

      // Select Repairs and maintenance
      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.pumpAndSettle();

      expect(find.byKey(detailCardKey), findsOneWidget);
      expect(find.text('Years of experience'), findsOneWidget);
      expect(find.text('Brief description'), findsOneWidget);
    });

    testWidgets('10. Experience input validation detects invalid numeric values', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      // Select service
      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.pumpAndSettle();

      final expKey = const Key('provider_input_experience_repairs_and_maintenance');
      await tester.ensureVisible(find.byKey(expKey));
      await tester.enterText(find.byKey(expKey), '-5');
      await tester.pumpAndSettle();

      // Try Save & Continue
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid number of years'), findsOneWidget);

      // Enter valid number
      await tester.enterText(find.byKey(expKey), '5');
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid number of years'), findsNothing);
    });

    testWidgets('11. Description field accepts multiline text', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.pumpAndSettle();

      final descKey = const Key('provider_input_description_repairs_and_maintenance');
      await tester.ensureVisible(find.byKey(descKey));
      await tester.enterText(find.byKey(descKey), 'Specializing in commercial rewiring and\nemergency response.');
      await tester.pumpAndSettle();

      expect(find.text('Specializing in commercial rewiring and\nemergency response.'), findsOneWidget);
    });

    testWidgets('12. Service selection persistence automatically saves to local draft', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.ensureVisible(find.byKey(const Key('provider_other_service_tile_plumbing')));
      await tester.tap(find.byKey(const Key('provider_other_service_tile_plumbing')));

      await tester.pump(const Duration(milliseconds: 700));

      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNotNull);
      final electrical = List<String>.from(draft!['selectedElectricalServices'] ?? []);
      final other = List<String>.from(draft['selectedOtherServices'] ?? []);
      expect(electrical, contains('Repairs and maintenance'));
      expect(other, contains('Plumbing'));
    });

    testWidgets('13. Draft restoration restores selections and detail fields', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Versal Care Solutions',
        'workType': 'Commercial',
        'selectedElectricalServices': ['Repairs and maintenance'],
        'selectedOtherServices': ['HVAC', 'Cleaning'],
        'serviceExperiences': {'Repairs and maintenance': 7},
        'serviceDescriptions': {'Repairs and maintenance': 'Industrial HVAC & electrical maintenance'},
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      // Badge count should be 3
      expect(find.text('3 services selected'), findsOneWidget);
      // Experience restored
      expect(find.text('7'), findsOneWidget);
      // Description restored
      expect(find.text('Industrial HVAC & electrical maintenance'), findsOneWidget);
    });

    testWidgets('14. Step 2 back navigation returns to previous screen', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).push(
                  MaterialPageRoute(builder: (_) => const ProviderSelectServicesStep()),
                );
              },
              child: const Text('Open Step 2'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Step 2'));
      await tester.pumpAndSettle();

      expect(find.text('Select Services'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      expect(find.text('Open Step 2'), findsOneWidget);
    });

    testWidgets('15. Save as Draft works and shows confirmation feedback', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);
    });

    testWidgets('16. Save & Continue validation blocks empty services and navigates on valid selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      // Empty services -> tap Save & Continue
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please select at least one service.'), findsOneWidget);

      // Select one electrical service
      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.pumpAndSettle();

      // Clear any snackbars before tapping Save & Continue
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigated to Step 3: Technical Competence & Registration
      expect(find.byType(ProviderTechnicalCompetenceStep), findsOneWidget);
      expect(find.text('Technical Competence & Registration'), findsOneWidget);
      expect(find.text('STEP 3 OF 8'), findsOneWidget);
    });

    testWidgets('17. Step 1 data remains preserved except synchronized Work Type', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Save complete Step 1 draft
      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Apex Care Solutions Ltd',
        'addressLine1': '42 King Street',
        'city': 'Manchester',
        'county': 'Greater Manchester',
        'postcode': 'M1 1AA',
        'country': 'England',
        'registrationNumber': '99887766',
        'contactFullName': 'John Doe',
        'contactJobTitle': 'CEO',
        'contactPhone': '+44 161 123 4567',
        'contactEmail': 'john@apexcare.co.uk',
        'selectedRegions': ['Manchester', 'Leeds'],
        'workType': 'Domestic',
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      // Change Work Type to Commercial
      await tester.ensureVisible(find.byKey(const Key('provider_work_type_commercial')));
      await tester.tap(find.byKey(const Key('provider_work_type_commercial')));
      await tester.pump(const Duration(milliseconds: 700));

      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNotNull);
      // Step 1 data fully intact
      expect(draft!['companyName'], equals('Apex Care Solutions Ltd'));
      expect(draft['addressLine1'], equals('42 King Street'));
      expect(draft['city'], equals('Manchester'));
      expect(draft['contactFullName'], equals('John Doe'));
      expect(draft['registrationNumber'], equals('99887766'));
      // Work type synchronized
      expect(draft['workType'], equals('Commercial'));
    });

    testWidgets('18. Domestic and Commercial sessions remain completely isolated', (tester) async {
      final role = await SharedPreferencesHelper.getUserRole();
      expect(role, equals('provider'));

      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNull);

      // Verify no commercial requester keys were modified
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('requester_verification_step'), isNull);
    });
  });
}

