import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_accidents_safety_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_health_safety_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_insurance_step.dart';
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
        '/provider_step4': (_) => const ProviderInsuranceStep(),
        '/provider_step5': (_) => const ProviderHealthSafetyStep(),
        '/provider_step6': (_) => const ProviderAccidentsSafetyStep(),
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

  group('Provider Document Verification – Step 5 of 8: Health & Safety Tests', () {
    testWidgets('1. Step 5 header and progress indicator render', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_title')), findsOneWidget);
      expect(find.text('Health & Safety'), findsOneWidget);
      expect(find.text('STEP 5 OF 8'), findsOneWidget);
      expect(
        find.text('Tell us how your company manages health and safety.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_verification_progress_indicator')), findsOneWidget);
    });

    testWidgets('2. Responsible Person / Adviser section rendering', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_responsible_person')), findsOneWidget);
      expect(find.text('Q26 & Q27  Responsible Person / Adviser'), findsOneWidget);
      expect(find.text('ADVISORY TYPE'), findsOneWidget);
      expect(find.byKey(const Key('provider_advisory_internal')), findsOneWidget);
      expect(find.byKey(const Key('provider_advisory_external')), findsOneWidget);
      expect(find.byKey(const Key('provider_advisory_none')), findsOneWidget);
    });

    testWidgets('3. Internal/External/None selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Initially Internal is active and fields are present
      expect(find.byKey(const Key('provider_input_adviser_full_name')), findsOneWidget);

      // Tap None
      await tester.tap(find.byKey(const Key('provider_advisory_none')));
      await tester.pumpAndSettle();

      // Person fields hidden
      expect(find.byKey(const Key('provider_input_adviser_full_name')), findsNothing);

      // Tap External
      await tester.tap(find.byKey(const Key('provider_advisory_external')));
      await tester.pumpAndSettle();

      // Person fields reappear
      expect(find.byKey(const Key('provider_input_adviser_full_name')), findsOneWidget);

      // Tap Internal
      await tester.tap(find.byKey(const Key('provider_advisory_internal')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_adviser_full_name')), findsOneWidget);
    });

    testWidgets('4. Conditional adviser fields', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_adviser_full_name')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_adviser_position')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_adviser_contact')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_adviser_qualifications')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_adviser_experience')), findsOneWidget);

      // Switch to None
      await tester.tap(find.byKey(const Key('provider_advisory_none')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_adviser_full_name')), findsNothing);
      expect(find.byKey(const Key('provider_input_adviser_position')), findsNothing);
      expect(find.byKey(const Key('provider_input_adviser_contact')), findsNothing);
      expect(find.byKey(const Key('provider_input_adviser_qualifications')), findsNothing);
      expect(find.byKey(const Key('provider_input_adviser_experience')), findsNothing);
    });

    testWidgets('5. Q28 Yes/No/N/A selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_health_safety_policy')), findsOneWidget);
      expect(find.text('Q28  Do you have a written Health & Safety Policy?'), findsOneWidget);
      expect(find.byKey(const Key('provider_policy_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_policy_no')), findsOneWidget);
      expect(find.byKey(const Key('provider_policy_n_a')), findsOneWidget);

      // Default is Yes -> upload box is visible
      expect(find.byKey(const Key('provider_upload_policy_doc')), findsOneWidget);

      // Tap No -> upload box is hidden
      await tester.tap(find.byKey(const Key('provider_policy_no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_upload_policy_doc')), findsNothing);

      // Tap N/A -> upload box is hidden
      await tester.tap(find.byKey(const Key('provider_policy_n_a')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_upload_policy_doc')), findsNothing);

      // Tap Yes again
      await tester.tap(find.byKey(const Key('provider_policy_yes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_upload_policy_doc')), findsOneWidget);
    });

    testWidgets('6. Policy document selection and validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      final state = tester.state<ProviderHealthSafetyStepState>(
        find.byType(ProviderHealthSafetyStep),
      );
      state.setAttachmentForTesting(
        target: 'policy',
        metadata: {
          'name': 'Company_HS_Policy_2025.pdf',
          'sizeInBytes': 1024 * 1024,
          'path': '/mock/Company_HS_Policy_2025.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_policy_attached_file')), findsOneWidget);
      expect(find.text('Company_HS_Policy_2025.pdf'), findsOneWidget);

      // Remove attachment
      await tester.tap(find.byKey(const Key('provider_btn_remove_policy_doc')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_policy_attached_file')), findsNothing);
    });

    testWidgets('7. All ten Q29 risk assessment categories render', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_risk_assessments')), findsOneWidget);
      expect(find.text('Q29  Risk Assessment Templates'), findsOneWidget);

      const expectedIds = [
        'electrical_testing',
        'safe_isolation',
        'live_electrical_work',
        'work_at_height',
        'asbestos',
        'drilling_hazardous',
        'manual_handling',
        'lone_working',
        'occupied_premises',
        'vulnerable_people',
      ];

      for (final id in expectedIds) {
        expect(find.byKey(Key('provider_ra_item_$id')), findsOneWidget);
      }
    });

    testWidgets('8. Multiple risk assessment selections', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Toggle lone_working (initially unchecked)
      await tester.ensureVisible(find.byKey(const Key('provider_ra_checkbox_lone_working')));
      await tester.tap(find.byKey(const Key('provider_ra_checkbox_lone_working')));
      await tester.pumpAndSettle();

      // Toggle electrical_testing (initially checked)
      await tester.ensureVisible(find.byKey(const Key('provider_ra_checkbox_electrical_testing')));
      await tester.tap(find.byKey(const Key('provider_ra_checkbox_electrical_testing')));
      await tester.pumpAndSettle();
    });

    testWidgets('9. Category-specific attachment selection/removal', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      final state = tester.state<ProviderHealthSafetyStepState>(
        find.byType(ProviderHealthSafetyStep),
      );

      state.setAttachmentForTesting(
        target: 'risk_assessment',
        categoryId: 'live_electrical_work',
        metadata: {
          'name': 'Live_Work_RA.pdf',
          'sizeInBytes': 1024 * 256,
          'path': '/mock/Live_Work_RA.pdf',
        },
      );
      await tester.pumpAndSettle();

      // Remove attachment
      state.setAttachmentForTesting(
        target: 'risk_assessment',
        categoryId: 'live_electrical_work',
        metadata: null,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('10. RAMS document selection', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_btn_upload_rams')), findsOneWidget);

      final state = tester.state<ProviderHealthSafetyStepState>(
        find.byType(ProviderHealthSafetyStep),
      );
      state.setAttachmentForTesting(
        target: 'rams',
        metadata: {
          'name': 'RAMS_Method_Statement.pdf',
          'sizeInBytes': 1024 * 512,
          'path': '/mock/RAMS_Method_Statement.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_rams_attached')), findsOneWidget);
      expect(find.text('RAMS_Method_Statement.pdf'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_btn_remove_rams')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_rams_attached')), findsNothing);
      expect(find.byKey(const Key('provider_btn_upload_rams')), findsOneWidget);
    });

    testWidgets('11. Safe Isolation Procedure upload', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_btn_upload_safe_isolation')), findsOneWidget);

      final state = tester.state<ProviderHealthSafetyStepState>(
        find.byType(ProviderHealthSafetyStep),
      );
      state.setAttachmentForTesting(
        target: 'safe_isolation',
        metadata: {
          'name': 'Safe_Isolation_SOP_2025.pdf',
          'sizeInBytes': 1024 * 768,
          'path': '/mock/Safe_Isolation_SOP_2025.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_safe_isolation_attached')), findsOneWidget);
      expect(find.text('Safe_Isolation_SOP_2025.pdf'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_btn_remove_safe_isolation')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_safe_isolation_attached')), findsNothing);
    });

    testWidgets('12. Q31 Risk Assessment Review input', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_input_q31_review')));
      await tester.enterText(
        find.byKey(const Key('provider_input_q31_review')),
        'Reviewed annually and immediately after any site incident or regulation update.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Reviewed annually and immediately after any site incident or regulation update.'),
        findsOneWidget,
      );
    });

    testWidgets('13. Q32 Live Electrical Work input', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_input_q32_live_work')));
      await tester.enterText(
        find.byKey(const Key('provider_input_q32_live_work')),
        'Strict permit-to-work system, insulated tools, cat IV meters, and PPE.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Strict permit-to-work system, insulated tools, cat IV meters, and PPE.'),
        findsOneWidget,
      );
    });

    testWidgets('14. Q33 Training & Supervision input', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_input_q33_training')));
      await tester.enterText(
        find.byKey(const Key('provider_input_q33_training')),
        'Induction on first day, monthly toolbox talks, and maximum 1:3 supervisor ratio.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Induction on first day, monthly toolbox talks, and maximum 1:3 supervisor ratio.'),
        findsOneWidget,
      );
    });

    testWidgets('15. Q34 First Aid & Emergencies input', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_input_q34_first_aid')));
      await tester.enterText(
        find.byKey(const Key('provider_input_q34_first_aid')),
        'First aid kits in all vans, appointed persons trained, and emergency contact lists.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('First aid kits in all vans, appointed persons trained, and emergency contact lists.'),
        findsOneWidget,
      );
    });

    testWidgets('16. Q35 Yes/Discuss/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_hs_support')), findsOneWidget);
      expect(find.text('Q35  Do you require any Health & Safety support?'), findsOneWidget);
      expect(find.byKey(const Key('provider_support_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_support_discuss')), findsOneWidget);
      expect(find.byKey(const Key('provider_support_no')), findsOneWidget);

      // Default is Discuss -> Areas of Interest visible
      expect(find.text('AREAS OF INTEREST'), findsOneWidget);

      // Tap No -> Areas of Interest hidden
      await tester.ensureVisible(find.byKey(const Key('provider_support_no')));
      await tester.tap(find.byKey(const Key('provider_support_no')));
      await tester.pumpAndSettle();
      expect(find.text('AREAS OF INTEREST'), findsNothing);

      // Tap Yes -> Areas of Interest visible
      await tester.tap(find.byKey(const Key('provider_support_yes')));
      await tester.pumpAndSettle();
      expect(find.text('AREAS OF INTEREST'), findsOneWidget);
    });

    testWidgets('17. Multiple Areas of Interest selection', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Check accident_investigation
      await tester.ensureVisible(find.byKey(const Key('provider_support_item_accident_investigation')));
      await tester.tap(find.byKey(const Key('provider_support_item_accident_investigation')));
      await tester.pumpAndSettle();

      // Uncheck site_inspections_audits
      await tester.ensureVisible(find.byKey(const Key('provider_support_item_site_inspections_audits')));
      await tester.tap(find.byKey(const Key('provider_support_item_site_inspections_audits')));
      await tester.pumpAndSettle();
    });

    testWidgets('18. Other support specification', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Select other
      await tester.ensureVisible(find.byKey(const Key('provider_support_item_other')));
      await tester.tap(find.byKey(const Key('provider_support_item_other')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_other_support')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('provider_input_other_support')),
        'ISO 45001 certification consulting',
      );
      await tester.pumpAndSettle();

      expect(find.text('ISO 45001 certification consulting'), findsOneWidget);
    });

    testWidgets('19. Auto-save and draft restoration across reopen', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_adviser_full_name')),
        'Marcus Vance',
      );
      await tester.pump(const Duration(milliseconds: 700));

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
      expect(savedMap!['adviserFullName'], equals('Marcus Vance'));

      // Reopen fresh instance
      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Marcus Vance'), findsOneWidget);
    });

    testWidgets('20. Save as Draft with incomplete data', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Clear required fields
      await tester.enterText(find.byKey(const Key('provider_input_adviser_full_name')), '');
      await tester.enterText(find.byKey(const Key('provider_input_adviser_position')), '');
      await tester.pumpAndSettle();

      // Tap Save as Draft
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
      expect(savedMap!['adviserFullName'], equals(''));
    });

    testWidgets('21. Conditional validation', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Clear required adviser fields while Internal is selected
      await tester.enterText(find.byKey(const Key('provider_input_adviser_full_name')), '');
      await tester.enterText(find.byKey(const Key('provider_input_adviser_position')), '');
      await tester.pumpAndSettle();

      // Clear snackbars before submitting
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Position is required'), findsOneWidget);

      // When switched to None, adviser fields are not required
      await tester.ensureVisible(find.byKey(const Key('provider_advisory_none')));
      await tester.tap(find.byKey(const Key('provider_advisory_none')));
      await tester.pumpAndSettle();

      // Clear snackbars
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigated to Step 6 Accidents & Safety Record
      expect(find.byType(ProviderAccidentsSafetyStep), findsOneWidget);
      expect(find.text('Accidents & Safety Record'), findsOneWidget);
    });

    testWidgets('22. Step 4 ↔ Step 5 navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInsuranceStep()),
      );
      await tester.pumpAndSettle();

      // Set valid state in Step 4
      await tester.enterText(find.byKey(const Key('provider_input_pl_insurer')), 'Aviva Ltd');
      await tester.enterText(find.byKey(const Key('provider_input_pl_policy_number')), 'PL-10101');
      await tester.enterText(find.byKey(const Key('provider_input_pl_limit')), '5,000,000');
      await tester.enterText(find.byKey(const Key('provider_input_pl_expiry')), '12/05/2026');

      await tester.ensureVisible(find.byKey(const Key('provider_el_exempt')));
      await tester.tap(find.byKey(const Key('provider_el_exempt')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_pi_n_a')));
      await tester.tap(find.byKey(const Key('provider_pi_n_a')));
      await tester.pumpAndSettle();

      // Clear snackbars
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // On Step 5
      expect(find.byType(ProviderHealthSafetyStep), findsOneWidget);

      // Back returns to Step 4
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderInsuranceStep), findsOneWidget);
    });

    testWidgets('23. Steps 1–4 data preservation', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Fixora Solutions Ltd',
        'registrationNumber': '12345678',
        'selectedServices': ['electrical_repairs_and_maintenance'],
        'technicalStandardsName': 'John Sparks',
        'publicLiabilityInsurer': 'Aviva Insurance Ltd',
        'currentStep': 4,
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Tap Save as Draft
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
      expect(savedMap!['companyName'], equals('Fixora Solutions Ltd'));
      expect(savedMap['registrationNumber'], equals('12345678'));
      expect(savedMap['selectedServices'], contains('electrical_repairs_and_maintenance'));
      expect(savedMap['technicalStandardsName'], equals('John Sparks'));
      expect(savedMap['publicLiabilityInsurer'], equals('Aviva Insurance Ltd'));
    });

    testWidgets('24. Provider session isolation', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_id', 'dom-12345');
      await prefs.setString('commercial_org_id', 'org-67890');

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(prefs.getString('domestic_user_id'), equals('dom-12345'));
      expect(prefs.getString('commercial_org_id'), equals('org-67890'));
      expect(prefs.getString('provider_verification_draft'), isNotNull);
    });

    testWidgets('25. No fake upload or verification success', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      final savedDraft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedDraft, isNotNull);
      expect(savedDraft!['isVerified'], isNull);
      expect(savedDraft['verificationStatus'], isNull);

      final policyAttachment = savedDraft['healthSafetyPolicyAttachment'];
      if (policyAttachment != null) {
        expect(policyAttachment, isA<Map>());
        expect(policyAttachment.containsKey('serverDocumentId'), isFalse);
      }
    });
  });
}
