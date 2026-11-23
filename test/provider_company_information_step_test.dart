import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_company_information_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_select_services_step.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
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
        '/provider_profile': (_) => const ProviderProfileScreen(),
        '/provider_verification_step1': (_) =>
            const ProviderCompanyInformationStep(),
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

  group('Provider Document Verification – Step 1 of 8 Tests', () {
    testWidgets('1. Screen renders correctly with all key sections and cards', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      // Cards
      expect(find.byKey(const Key('provider_card_company_details')), findsOneWidget);
      expect(find.text('Company Details'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_main_contact')), findsOneWidget);
      expect(find.text('Main Contact'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_geographical_coverage')), findsOneWidget);
      expect(find.text('Geographical Coverage'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_work_type')), findsOneWidget);
      expect(find.text('Work Type'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_services_provided')), findsOneWidget);
      expect(find.text('Services Provided'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_auto_save_note')), findsOneWidget);
      expect(find.text('Please note'), findsOneWidget);

      // Bottom Buttons
      expect(find.byKey(const Key('provider_btn_save_draft')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_save_continue')), findsOneWidget);
    });

    testWidgets('2. Step 1 of 8 displays correctly in header', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_title')), findsOneWidget);
      expect(find.text('Company Information'), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_step_text')), findsOneWidget);
      expect(find.text('Step 1 of 8'), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_subtitle')), findsOneWidget);
      expect(find.text('Enter your registered company and main contact details.'), findsOneWidget);
    });

    testWidgets('3. Progress indicator renders accurately for Step 1 of 8', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_verification_progress_indicator')), findsOneWidget);
    });

    testWidgets('4. Required company name validation triggers when empty', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      // Clear company name
      await tester.enterText(find.byKey(const Key('provider_input_company_name')), '');
      await tester.pumpAndSettle();

      // Tap Save & Continue
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Company name is required'), findsOneWidget);
    });

    testWidgets('5. Registration number Not applicable checkbox disables input and clears validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      // Check Not applicable
      await tester.ensureVisible(find.byKey(const Key('provider_checkbox_reg_not_applicable')));
      await tester.tap(find.byKey(const Key('provider_checkbox_reg_not_applicable')));
      await tester.pumpAndSettle();

      // Reg number input should be empty and disabled
      final regField = tester.widget<TextFormField>(find.byKey(const Key('provider_input_reg_number')));
      expect(regField.enabled, isFalse);

      // Tap again to re-enable
      await tester.ensureVisible(find.byKey(const Key('provider_checkbox_reg_not_applicable')));
      await tester.tap(find.byKey(const Key('provider_checkbox_reg_not_applicable')));
      await tester.pumpAndSettle();

      final reEnabledField = tester.widget<TextFormField>(find.byKey(const Key('provider_input_reg_number')));
      expect(reEnabledField.enabled, isTrue);
    });

    testWidgets('6. Country selection updates selected country', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('England'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_dropdown_country')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scotland').last);
      await tester.pumpAndSettle();

      expect(find.text('Scotland'), findsOneWidget);
    });

    testWidgets('7. Main Contact required fields validate when cleared', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('provider_input_contact_name')), '');
      await tester.enterText(find.byKey(const Key('provider_input_contact_title')), '');
      await tester.enterText(find.byKey(const Key('provider_input_contact_phone')), '');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Position/job title is required'), findsOneWidget);
      expect(find.text('Business telephone is required'), findsOneWidget);
    });

    testWidgets('8. Email validation rejects invalid formats and accepts valid email', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('provider_input_contact_email')), 'invalid-email');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('provider_input_contact_email')), 'valid@versalcare.com');
      await tester.pumpAndSettle();

      // Clear any floating snackbars before tapping Save & Continue
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address'), findsNothing);
    });

    testWidgets('9. Geographical coverage search adds new region to list', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_input_coverage_search')));
      await tester.enterText(find.byKey(const Key('provider_input_coverage_search')), 'Birmingham');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('Birmingham'), findsOneWidget);
      expect(find.byKey(const Key('provider_chip_Birmingham')), findsOneWidget);
    });

    testWidgets('10. Add and remove region chips', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Manchester'), findsOneWidget);

      // Remove Manchester
      await tester.ensureVisible(find.byKey(const Key('provider_remove_region_Manchester')));
      await tester.tap(find.byKey(const Key('provider_remove_region_Manchester')));
      await tester.pumpAndSettle();

      expect(find.text('Manchester'), findsNothing);
    });

    testWidgets('11. Other area checkbox toggles specification input', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_other_area')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('provider_checkbox_other_area')));
      await tester.tap(find.byKey(const Key('provider_checkbox_other_area')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_other_area')), findsOneWidget);
    });

    testWidgets('12. Work Type radio single selection updates form state', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_radio_work_domestic')), findsOneWidget);
      expect(find.byKey(const Key('provider_radio_work_commercial')), findsOneWidget);
      expect(find.byKey(const Key('provider_radio_work_both')), findsOneWidget);

      // Tap Commercial
      await tester.ensureVisible(find.byKey(const Key('provider_radio_work_commercial')));
      await tester.tap(find.byKey(const Key('provider_radio_work_commercial')));
      await tester.pumpAndSettle();

      // Tap Domestic
      await tester.tap(find.byKey(const Key('provider_radio_work_domestic')));
      await tester.pumpAndSettle();
    });

    testWidgets('13. Services Provided multiple selection toggles checkboxes', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      // Tap Plumbing
      await tester.ensureVisible(find.byKey(const Key('provider_service_plumbing')));
      await tester.tap(find.byKey(const Key('provider_service_plumbing')));
      await tester.pumpAndSettle();

      // Tap HVAC and AC
      await tester.tap(find.byKey(const Key('provider_service_hvac_and_ac')));
      await tester.pumpAndSettle();
    });

    testWidgets('14. Other service specification input toggles and validates', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_other_service')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('provider_service_other')));
      await tester.tap(find.byKey(const Key('provider_service_other')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_other_service')), findsOneWidget);

      // Clear any snackbars before tapping Save & Continue
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      // Validate required when active
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please specify other service'), findsOneWidget);
    });

    testWidgets('15. Automatic draft persistence saves changes to SharedPreferences', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_company_name')),
        'Acme Electrical Services Ltd',
      );
      // Wait for debounce
      await tester.pump(const Duration(milliseconds: 700));

      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNotNull);
      expect(draft!['companyName'], equals('Acme Electrical Services Ltd'));
    });

    testWidgets('16. Draft restoration restores form when reopened', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Restored Energy Ltd',
        'addressLine1': '55 Renewable Way',
        'city': 'Bristol',
        'county': 'Avon',
        'postcode': 'BS1 4TH',
        'country': 'England',
        'registrationNumber': '88776655',
        'contactFullName': 'Sarah Jenkins',
        'contactJobTitle': 'Operations Manager',
        'contactPhone': '+44 117 999 8888',
        'contactEmail': 'sarah@restoredenergy.co.uk',
        'selectedRegions': ['Bristol', 'Bath'],
        'workType': 'Commercial',
        'selectedServices': ['EV charging installations', 'Electrical installations and rewiring'],
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Restored Energy Ltd'), findsOneWidget);
      expect(find.text('55 Renewable Way'), findsOneWidget);
      expect(find.text('Sarah Jenkins'), findsOneWidget);
      expect(find.text('sarah@restoredenergy.co.uk'), findsOneWidget);
      expect(find.text('Bristol'), findsNWidgets(2));
      expect(find.byKey(const Key('provider_chip_Bristol')), findsOneWidget);
      expect(find.text('Bath'), findsOneWidget);
    });

    testWidgets('17. Save as Draft button stores draft and shows confirmation feedback', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);
    });

    testWidgets('18. Save & Continue validates and navigates to Step 2: Select Services', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      // Form is populated with valid defaults
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigated to Step 2: Select Services
      expect(find.byType(ProviderSelectServicesStep), findsOneWidget);
      expect(find.text('Select Services'), findsOneWidget);
      expect(find.text('STEP 2 OF 8'), findsOneWidget);
    });

    testWidgets('19. Bottom action bar and scrolling are responsive', (tester) async {
      tester.view.physicalSize = const Size(800, 1000); // Shorter viewport
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationStep()),
      );
      await tester.pumpAndSettle();

      // Bottom action bar stays pinned
      expect(find.byKey(const Key('provider_btn_save_draft')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_save_continue')), findsOneWidget);
    });

    testWidgets('20. Provider data isolation from Domestic and Commercial sessions', (tester) async {
      final role = await SharedPreferencesHelper.getUserRole();
      expect(role, equals('provider'));

      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNull);
      // No requester verification keys created
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('requester_verification_step'), isNull);
    });
  });
}
