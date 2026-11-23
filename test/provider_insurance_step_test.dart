import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_insurance_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_technical_competence_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_health_safety_step.dart';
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
        '/provider_step3': (_) => const ProviderTechnicalCompetenceStep(),
        '/provider_step4': (_) => const ProviderInsuranceStep(),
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

  group('Provider Document Verification – Step 4 of 8: Insurance Tests', () {
    testWidgets('1. Step 4 header and progress indicator render', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_title')), findsOneWidget);
      expect(find.text('Insurance'), findsOneWidget);
      expect(find.text('STEP 4 OF 8'), findsOneWidget);
      expect(
        find.text('Provide your current insurance details and supporting documents.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_verification_progress_indicator')), findsOneWidget);
    });

    testWidgets('2. Public Liability section rendering', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_public_liability')), findsOneWidget);
      expect(find.text('Public Liability'), findsOneWidget);
      expect(
        find.text('Q22. Do you hold public liability insurance?'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_pl_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_pl_no')), findsOneWidget);
    });

    testWidgets('3. Public Liability Yes/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Initially Yes is active and fields are present
      expect(find.byKey(const Key('provider_input_pl_insurer')), findsOneWidget);

      // Tap No
      await tester.tap(find.byKey(const Key('provider_pl_no')));
      await tester.pumpAndSettle();

      // Fields should now be hidden
      expect(find.byKey(const Key('provider_input_pl_insurer')), findsNothing);

      // Tap Yes again
      await tester.tap(find.byKey(const Key('provider_pl_yes')));
      await tester.pumpAndSettle();

      // Fields reappear
      expect(find.byKey(const Key('provider_input_pl_insurer')), findsOneWidget);
    });

    testWidgets('4. Conditional Public Liability fields', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_pl_insurer')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_pl_policy_number')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_pl_limit')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_pl_expiry')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_pl_activities')), findsOneWidget);
      expect(find.byKey(const Key('provider_upload_pl_cert')), findsOneWidget);

      // Switching to No removes all these conditional inputs
      await tester.tap(find.byKey(const Key('provider_pl_no')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_pl_insurer')), findsNothing);
      expect(find.byKey(const Key('provider_input_pl_policy_number')), findsNothing);
      expect(find.byKey(const Key('provider_input_pl_limit')), findsNothing);
      expect(find.byKey(const Key('provider_input_pl_expiry')), findsNothing);
      expect(find.byKey(const Key('provider_input_pl_activities')), findsNothing);
      expect(find.byKey(const Key('provider_upload_pl_cert')), findsNothing);
    });

    testWidgets('5. Public Liability validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Set EL to Exempt so only PL is tested for validation
      await tester.ensureVisible(find.byKey(const Key('provider_el_exempt')));
      await tester.tap(find.byKey(const Key('provider_el_exempt')));
      await tester.pumpAndSettle();

      // Clear required PL fields
      await tester.enterText(find.byKey(const Key('provider_input_pl_insurer')), '');
      await tester.enterText(find.byKey(const Key('provider_input_pl_policy_number')), '');
      await tester.enterText(find.byKey(const Key('provider_input_pl_limit')), '');
      await tester.enterText(find.byKey(const Key('provider_input_pl_expiry')), '');
      await tester.pumpAndSettle();

      // Clear any snackbars before tapping Save & Continue
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Insurer name is required'), findsOneWidget);
      expect(find.text('Policy number is required'), findsOneWidget);
      expect(find.text('Limit is required'), findsOneWidget);
      expect(find.text('Expiry required'), findsOneWidget);
    });

    testWidgets('6. Certificate selection and removal', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Attached file is displayed initially
      expect(find.byKey(const Key('provider_card_pl_attached_file')), findsOneWidget);
      expect(find.text('Public_Liability_Cert_2024.pdf'), findsOneWidget);

      // Tap remove button
      await tester.tap(find.byKey(const Key('provider_btn_remove_pl_cert')));
      await tester.pumpAndSettle();

      // File card removed
      expect(find.byKey(const Key('provider_card_pl_attached_file')), findsNothing);

      // Programmatically set attachment via test hook
      final state = tester.state<ProviderInsuranceStepState>(find.byType(ProviderInsuranceStep));
      state.setAttachmentForTesting(
        target: 'pl',
        metadata: {
          'name': 'New_PL_Policy_2025.pdf',
          'sizeInBytes': 1024 * 500,
          'path': '/mock/New_PL_Policy_2025.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_pl_attached_file')), findsOneWidget);
      expect(find.text('New_PL_Policy_2025.pdf'), findsOneWidget);
    });

    testWidgets('7. Employers\' Liability Yes/No/Exempt selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_el_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_el_no')), findsOneWidget);
      expect(find.byKey(const Key('provider_el_exempt')), findsOneWidget);

      // Tap Exempt
      await tester.ensureVisible(find.byKey(const Key('provider_el_exempt')));
      await tester.tap(find.byKey(const Key('provider_el_exempt')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_el_insurer')), findsNothing);

      // Tap Yes
      await tester.tap(find.byKey(const Key('provider_el_yes')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_el_insurer')), findsOneWidget);
    });

    testWidgets('8. Conditional Employers\' Liability fields', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // On Yes: Insurer, Limit, Expiry, and Upload box are visible
      expect(find.byKey(const Key('provider_input_el_insurer')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_el_limit')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_el_expiry')), findsOneWidget);
      expect(find.byKey(const Key('provider_upload_el_cert')), findsOneWidget);

      // On No: all are hidden
      await tester.tap(find.byKey(const Key('provider_el_no')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_el_insurer')), findsNothing);
      expect(find.byKey(const Key('provider_input_el_limit')), findsNothing);
      expect(find.byKey(const Key('provider_input_el_expiry')), findsNothing);
      expect(find.byKey(const Key('provider_upload_el_cert')), findsNothing);
    });

    testWidgets('9. Professional Indemnity Yes/No/N/A selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_pi_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_pi_no')), findsOneWidget);
      expect(find.byKey(const Key('provider_pi_n_a')), findsOneWidget);

      // Default is N/A -> neutral note visible
      expect(find.byKey(const Key('provider_card_pi_explanation')), findsOneWidget);

      // Tap Yes
      await tester.ensureVisible(find.byKey(const Key('provider_pi_yes')));
      await tester.tap(find.byKey(const Key('provider_pi_yes')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_pi_explanation')), findsNothing);
      expect(find.byKey(const Key('provider_input_pi_insurer')), findsOneWidget);
    });

    testWidgets('10. Conditional PI fields & explanatory note', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Check default N/A explanatory note text
      expect(
        find.text(
          'Services provided do not involve design-based consultancy or high-value reporting that requires PI cover according to our current client contracts.',
        ),
        findsOneWidget,
      );

      // Tap No -> still shows explanatory card
      await tester.tap(find.byKey(const Key('provider_pi_no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_card_pi_explanation')), findsOneWidget);

      // Tap Yes -> shows PI input fields
      await tester.tap(find.byKey(const Key('provider_pi_yes')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_pi_insurer')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_pi_policy_number')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_pi_limit')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_pi_expiry')), findsOneWidget);
      expect(find.byKey(const Key('provider_upload_pi_cert')), findsOneWidget);
    });

    testWidgets('11. Coverage Details Yes/No/Partially selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Q25. Does your insurance cover all activities including subcontractors?'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_subcontractor_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_subcontractor_no')), findsOneWidget);
      expect(find.byKey(const Key('provider_subcontractor_partially')), findsOneWidget);

      // Tap Partially
      await tester.ensureVisible(find.byKey(const Key('provider_subcontractor_partially')));
      await tester.tap(find.byKey(const Key('provider_subcontractor_partially')));
      await tester.pumpAndSettle();

      // Tap No
      await tester.tap(find.byKey(const Key('provider_subcontractor_no')));
      await tester.pumpAndSettle();

      // Tap Yes
      await tester.tap(find.byKey(const Key('provider_subcontractor_yes')));
      await tester.pumpAndSettle();
    });

    testWidgets('12. Restrictions and Limitations input', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_coverage_restrictions')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('provider_input_coverage_restrictions')),
        'All subcontractors must provide proof of £5,000,000 liability insurance.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('All subcontractors must provide proof of £5,000,000 liability insurance.'),
        findsOneWidget,
      );
    });

    testWidgets('13. Optional supporting document selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_upload_supporting_docs')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_select_supporting_docs')), findsOneWidget);
      expect(find.text('SELECT FILE'), findsOneWidget);

      // Attach file via test hook
      final state = tester.state<ProviderInsuranceStepState>(find.byType(ProviderInsuranceStep));
      state.setAttachmentForTesting(
        target: 'coverage',
        metadata: {
          'name': 'Endorsements_Schedule.pdf',
          'sizeInBytes': 1024 * 300,
          'path': '/mock/Endorsements_Schedule.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('Endorsements_Schedule.pdf'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_remove_supporting_doc')), findsOneWidget);

      // Tap remove
      await tester.tap(find.byKey(const Key('provider_btn_remove_supporting_doc')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_btn_select_supporting_docs')), findsOneWidget);
    });

    testWidgets('14. Expiry date validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Enter invalid date format
      await tester.enterText(find.byKey(const Key('provider_input_pl_expiry')), '35/13/2025');
      await tester.pumpAndSettle();

      // Clear snackbars and submit
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Use DD/MM/YYYY'), findsOneWidget);
    });

    testWidgets('15. Insurance limit validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Enter non-numeric / zero limit
      await tester.enterText(find.byKey(const Key('provider_input_pl_limit')), '0');
      await tester.pumpAndSettle();

      // Clear snackbars and submit
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Enter valid amount'), findsOneWidget);
    });

    testWidgets('16. Auto-save and draft restoration across reopen', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Edit insurer
      await tester.enterText(
        find.byKey(const Key('provider_input_pl_insurer')),
        'Zurich Insurance Group',
      );
      await tester.pump(const Duration(milliseconds: 700));

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
      expect(savedMap!['publicLiabilityInsurer'], equals('Zurich Insurance Group'));

      // Reopen fresh instance without initialDraft
      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Zurich Insurance Group'), findsOneWidget);
    });

    testWidgets('17. Save as Draft works even with incomplete fields', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Clear required fields
      await tester.enterText(find.byKey(const Key('provider_input_pl_insurer')), '');
      await tester.enterText(find.byKey(const Key('provider_input_pl_limit')), '');
      await tester.pumpAndSettle();

      // Save as Draft
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
      expect(savedMap!['publicLiabilityInsurer'], equals(''));
    });

    testWidgets('18. Save & Continue validates required fields and navigates to Step 5 placeholder', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Set valid state:
      // PL: Yes, valid insurer, policy, limit, expiry
      await tester.enterText(find.byKey(const Key('provider_input_pl_insurer')), 'Aviva Insurance Ltd');
      await tester.enterText(find.byKey(const Key('provider_input_pl_policy_number')), 'PL-99283-01');
      await tester.enterText(find.byKey(const Key('provider_input_pl_limit')), '5,000,000');
      await tester.enterText(find.byKey(const Key('provider_input_pl_expiry')), '12/05/2026');

      // EL: Exempt
      await tester.ensureVisible(find.byKey(const Key('provider_el_exempt')));
      await tester.tap(find.byKey(const Key('provider_el_exempt')));
      await tester.pumpAndSettle();

      // PI: N/A
      await tester.ensureVisible(find.byKey(const Key('provider_pi_n_a')));
      await tester.tap(find.byKey(const Key('provider_pi_n_a')));
      await tester.pumpAndSettle();

      // Clear snackbars before submitting
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      // Tap Save & Continue
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigated to Step 5 Health & Safety
      expect(find.byType(ProviderHealthSafetyStep), findsOneWidget);
      expect(find.text('Health & Safety'), findsOneWidget);
    });

    testWidgets('19. Step 3 to Step 4 navigation and Back navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Ensure Step 3 required fields are set
      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_name')),
        'Alex Thompson',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_position')),
        'Technical Director',
      );
      await tester.pumpAndSettle();

      // Clear snackbars before tapping Save & Continue
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // On Step 4
      expect(find.byType(ProviderInsuranceStep), findsOneWidget);

      // Back button returns to Step 3
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderTechnicalCompetenceStep), findsOneWidget);
      expect(find.text('Technical Competence & Registration'), findsOneWidget);
    });

    testWidgets('20. Steps 1–3 data preserved in draft after Step 4 save', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Pre-seed draft with Step 1, 2, and 3 data
      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Fixora Solutions Ltd',
        'registrationNumber': '12345678',
        'addressLine1': '10 Downing Street',
        'city': 'London',
        'postcode': 'SW1A 2AA',
        'country': 'England',
        'selectedServices': ['electrical_repairs_and_maintenance'],
        'technicalStandardsName': 'John Sparks',
        'currentStep': 3,
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Save as Draft
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
      expect(savedMap!['companyName'], equals('Fixora Solutions Ltd'));
      expect(savedMap['registrationNumber'], equals('12345678'));
      expect(savedMap['selectedServices'], contains('electrical_repairs_and_maintenance'));
      expect(savedMap['technicalStandardsName'], equals('John Sparks'));
    });

    testWidgets('21. Provider-only session isolation from Domestic and Commercial requester data', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Set requester keys in prefs
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_id', 'dom-12345');
      await prefs.setString('commercial_org_id', 'org-67890');

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Trigger save
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      // Check domestic and commercial values are untouched
      expect(prefs.getString('domestic_user_id'), equals('dom-12345'));
      expect(prefs.getString('commercial_org_id'), equals('org-67890'));
      expect(prefs.getString('provider_verification_draft'), isNotNull);
    });

    testWidgets('22. No fake verification or upload success', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Save draft
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      final savedDraft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedDraft, isNotNull);
      expect(savedDraft!['isVerified'], isNull); // Never verified prematurely
      expect(savedDraft['verificationStatus'], isNull);

      // Verify file metadata only stores local structure (no server binary upload IDs)
      final plAttachment = savedDraft['publicLiabilityAttachment'];
      if (plAttachment != null) {
        expect(plAttachment, isA<Map>());
        expect(plAttachment.containsKey('name'), isTrue);
        expect(plAttachment.containsKey('serverDocumentId'), isFalse);
      }
    });
  });
}
