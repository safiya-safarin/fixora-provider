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
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_verification_review_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_inspection_certification_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_subcontractors_service_delivery_step.dart';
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
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildTestApp({required Widget child}) {
  final notifRepo = MockNotificationRepository();
  final authRepo = MockAuthRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(authRepo, notifRepo),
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
    SharedPreferences.setMockInitialValues({
      'auth_token': 'mock-provider-jwt-token',
      'user_email': 'provider@example.com',
      'account_type': 'Provider',
    });
  });

  group('Provider Document Verification – Step 8 of 8: Subcontractors & Service Delivery Tests', () {
    testWidgets('1. Step 8 header and progress indicator', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Subcontractors & Service Delivery'), findsOneWidget);
      expect(find.text('STEP 8 OF 8'), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
    });

    testWidgets('2. Q48 Yes/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      // Tap No
      await tester.tap(find.byKey(const Key('provider_radio_q48_no')));
      await tester.pumpAndSettle();

      final state = tester.state<ProviderSubcontractorsServiceDeliveryStepState>(
        find.byType(ProviderSubcontractorsServiceDeliveryStep),
      );
      expect(state.buildCurrentDraftForTest().usesSubcontractors, 'No');

      // Tap Yes
      await tester.tap(find.byKey(const Key('provider_radio_q48_yes')));
      await tester.pumpAndSettle();
      expect(state.buildCurrentDraftForTest().usesSubcontractors, 'Yes');
    });

    testWidgets('3. Conditional subcontracted services field', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      // When Yes, services input is visible
      expect(find.byKey(const Key('provider_input_q48_services')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('provider_input_q48_services')),
        'Specialist Scaffolding and High Voltage Testing',
      );
      await tester.pumpAndSettle();

      // Switch to No -> field hides
      await tester.tap(find.byKey(const Key('provider_radio_q48_no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_input_q48_services')), findsNothing);

      // Switch back to Yes -> text is preserved
      await tester.tap(find.byKey(const Key('provider_radio_q48_yes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_input_q48_services')), findsOneWidget);
      expect(find.text('Specialist Scaffolding and High Voltage Testing'), findsOneWidget);
    });

    testWidgets('4. Q49 competence explanation', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q49_competence'));
      await tester.enterText(
        input,
        'All subcontractors must hold valid ECS gold cards, £5M PL insurance, and undergo induction.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'All subcontractors must hold valid ECS gold cards, £5M PL insurance, and undergo induction.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('5. Q49 Not applicable checkbox', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_q49_competence')),
        'Initial competence notes',
      );
      await tester.pumpAndSettle();

      final cb = find.byKey(const Key('provider_checkbox_q49_na'));
      await tester.tap(cb);
      await tester.pumpAndSettle();

      // Text preserved
      expect(find.text('Initial competence notes'), findsOneWidget);
    });

    testWidgets('6. Q48/Q49 logical consistency', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      // Selecting Q48 No automatically checks Q49 NA
      await tester.tap(find.byKey(const Key('provider_radio_q48_no')));
      await tester.pumpAndSettle();

      final Checkbox cb = tester.widget(find.byKey(const Key('provider_checkbox_q49_na')));
      expect(cb.value, isTrue);

      // Selecting Q48 Yes unchecks Q49 NA
      await tester.tap(find.byKey(const Key('provider_radio_q48_yes')));
      await tester.pumpAndSettle();

      final Checkbox cbYes = tester.widget(find.byKey(const Key('provider_checkbox_q49_na')));
      expect(cbYes.value, isFalse);
    });

    testWidgets('7. Q50 responsible person field', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q50_person'));
      await tester.enterText(input, 'Alex Wright - Technical Director');
      await tester.pumpAndSettle();

      expect(find.text('Alex Wright - Technical Director'), findsOneWidget);
    });

    testWidgets('8. Q50 supervision explanation', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q50_explanation'));
      await tester.enterText(
        input,
        'Site supervisors audit every project weekly with compliance checklists and RAMS validation.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Site supervisors audit every project weekly with compliance checklists and RAMS validation.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('9. Q51 normal working hours', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q51_hours'));
      await tester.enterText(input, 'Mon-Fri, 07:30 - 17:00');
      await tester.pumpAndSettle();

      expect(find.text('Mon-Fri, 07:30 - 17:00'), findsOneWidget);
    });

    testWidgets('10. Q51 emergency response arrangements', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q51_arrangements'));
      await tester.enterText(input, '24/7 on-call engineering dispatch desk');
      await tester.pumpAndSettle();

      expect(find.text('24/7 on-call engineering dispatch desk'), findsOneWidget);
    });

    testWidgets('11. Q51 response times', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q51_response_times'));
      await tester.enterText(input, 'Within 2 hours for critical power failure');
      await tester.pumpAndSettle();

      expect(find.text('Within 2 hours for critical power failure'), findsOneWidget);
    });

    testWidgets('12. Q51 additional explanation', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q51_additional'));
      await tester.enterText(input, 'Weekend maintenance scheduled in advance.');
      await tester.pumpAndSettle();

      expect(find.text('Weekend maintenance scheduled in advance.'), findsOneWidget);
    });

    testWidgets('13. Q52 quotations and variations explanation', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q52_quotations'));
      await tester.enterText(
        input,
        'Written variations signed by client before any deviation or extra works commence.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Written variations signed by client before any deviation or extra works commence.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('14. Q53 Yes/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_radio_q53_no')));
      await tester.pumpAndSettle();

      final state = tester.state<ProviderSubcontractorsServiceDeliveryStepState>(
        find.byType(ProviderSubcontractorsServiceDeliveryStep),
      );
      expect(state.buildCurrentDraftForTest().hasWorkmanshipGuarantee, 'No');
    });

    testWidgets('15. Q53 conditional guarantee explanation', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_q53_guarantee')),
        '12 months comprehensive guarantee on all parts and labour.',
      );
      await tester.pumpAndSettle();

      // Switch to No -> hides
      await tester.tap(find.byKey(const Key('provider_radio_q53_no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_input_q53_guarantee')), findsNothing);

      // Switch back to Yes -> text preserved
      await tester.tap(find.byKey(const Key('provider_radio_q53_yes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_input_q53_guarantee')), findsOneWidget);
      expect(find.text('12 months comprehensive guarantee on all parts and labour.'), findsOneWidget);
    });

    testWidgets('16. Q53 complaints procedure', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q53_complaints'));
      await tester.enterText(
        input,
        'Stage 1 customer service review within 24h, Stage 2 director escalation within 5 days.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Stage 1 customer service review within 24h, Stage 2 director escalation within 5 days.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('17. Q54 first reference fields', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('provider_input_q54_ref1_name')), 'Harbour Hotel London');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref1_contact')), 'manager@harbourhotel.co.uk');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref1_type')), 'Commercial Rewiring');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref1_desc')), 'Full distribution board replacement.');
      await tester.pumpAndSettle();

      expect(find.text('Harbour Hotel London'), findsOneWidget);
      expect(find.text('manager@harbourhotel.co.uk'), findsOneWidget);
    });

    testWidgets('18. Q54 second reference fields', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('provider_input_q54_ref2_name')), 'Oakwood Residences Ltd');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref2_contact')), '0207 946 0991');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref2_type')), 'EICR Periodic Inspection');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref2_desc')), 'Inspection across 24 residential units.');
      await tester.pumpAndSettle();

      expect(find.text('Oakwood Residences Ltd'), findsOneWidget);
      expect(find.text('0207 946 0991'), findsOneWidget);
    });

    testWidgets('19. Independent reference work type selections', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      // Ref 1 -> Domestic
      await tester.tap(find.byKey(const Key('provider_radio_q54_ref1_domestic')));
      // Ref 2 -> Commercial
      await tester.tap(find.byKey(const Key('provider_radio_q54_ref2_commercial')));
      await tester.pumpAndSettle();

      final state = tester.state<ProviderSubcontractorsServiceDeliveryStepState>(
        find.byType(ProviderSubcontractorsServiceDeliveryStep),
      );
      final draft = state.buildCurrentDraftForTest();
      expect(draft.firstReference.workType, 'Domestic');
      expect(draft.secondReference.workType, 'Commercial');
    });

    testWidgets('20. Reference data isolation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('provider_input_q54_ref1_name')), 'Client A');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref2_name')), 'Client B');
      await tester.pumpAndSettle();

      expect(find.text('Client A'), findsOneWidget);
      expect(find.text('Client B'), findsOneWidget);
    });

    testWidgets('21. Conditional validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      // Tap Review & Continue on empty form
      await tester.ensureVisible(find.byKey(const Key('provider_btn_review_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_review_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please complete all required fields.'), findsOneWidget);
      expect(find.text('Please specify subcontracted services or select No.'), findsOneWidget);
    });

    testWidgets('22. Auto-save and draft restoration across reopen', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_q50_person')),
        'Marcus Stone - Chief Engineer',
      );
      await tester.pump(const Duration(milliseconds: 700));

      final saved = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(saved, isNotNull);
      expect(saved!['supervisionResponsiblePerson'], 'Marcus Stone - Chief Engineer');

      // Reopen
      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Marcus Stone - Chief Engineer'), findsOneWidget);
    });

    testWidgets('23. Save as Draft with incomplete data', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_q50_person')),
        'Draft supervisor person',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);
    });

    testWidgets('24. Review & Continue validation and navigation to Review screen', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      // Populate valid fields
      await tester.tap(find.byKey(const Key('provider_radio_q48_no')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_q50_person')),
        'Jane Adams - Operations Lead',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_q51_hours')),
        'Mon-Fri, 08:00 - 18:00',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_q52_quotations')),
        'Quotes produced on Fixora portal with change request sign-offs.',
      );
      await tester.tap(find.byKey(const Key('provider_radio_q53_no')));
      await tester.pumpAndSettle();

      // Ref 1
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref1_name')), 'Ref One Org');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref1_contact')), 'ref1@test.com');
      // Ref 2
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref2_name')), 'Ref Two Org');
      await tester.enterText(find.byKey(const Key('provider_input_q54_ref2_contact')), '0161 999 0000');
      await tester.pumpAndSettle();

      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_review_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_review_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_review_continue')));
      await tester.pumpAndSettle();

      // Navigates to Review screen
      expect(find.byType(ProviderVerificationReviewScreen), findsOneWidget);
      expect(find.text('Verification Summary & Review'), findsOneWidget);
    });

    testWidgets('25. Step 7 ↔ Step 8 navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      // Check N/A on all required sections of Step 7
      await tester.tap(find.byKey(const Key('provider_checkbox_q41_na')));
      await tester.tap(find.byKey(const Key('provider_checkbox_q42_na')));
      await tester.tap(find.byKey(const Key('provider_checkbox_q44_na')));
      await tester.tap(find.byKey(const Key('provider_checkbox_q45_na')));
      await tester.tap(find.byKey(const Key('provider_checkbox_q46_na')));
      await tester.tap(find.byKey(const Key('provider_checkbox_q47_na')));
      await tester.pumpAndSettle();

      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigates to Step 8
      expect(find.byType(ProviderSubcontractorsServiceDeliveryStep), findsOneWidget);

      // Back navigation to Step 7
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderInspectionCertificationStep), findsOneWidget);
    });

    testWidgets('26. Steps 1–7 data preservation', (tester) async {
      final initial = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Premier Energy Services Ltd',
        bs7671Process: 'Continuous internal CPD',
        hasPublicLiability: 'Yes',
        inspectionEquipmentDetails: 'Calibrated Fluke 1664',
      );

      final step8 = initial.copyWith(
        supervisionResponsiblePerson: 'Helen Clark',
        usesSubcontractors: 'No',
      );

      expect(step8.companyName, 'Premier Energy Services Ltd');
      expect(step8.bs7671Process, 'Continuous internal CPD');
      expect(step8.hasPublicLiability, 'Yes');
      expect(step8.inspectionEquipmentDetails, 'Calibrated Fluke 1664');
      expect(step8.supervisionResponsiblePerson, 'Helen Clark');
    });

    testWidgets('27. Full draft serialization and restoration', (tester) async {
      final draft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Voltage Works Ltd',
        usesSubcontractors: 'Yes',
        subcontractedServicesDescription: 'Underground cabling specialists',
        supervisionResponsiblePerson: 'Tom Hardy',
        normalWorkingHours: 'Mon-Sat 07:00-19:00',
        hasWorkmanshipGuarantee: 'Yes',
        firstReference: const ProviderWorkReference(
          contactName: 'St. Jude Hospital',
          contactDetails: 'facilities@stjude.org',
          typeOfWork: 'HV Generator installation',
          workType: 'Commercial',
          briefDescription: 'Installed backup generator system.',
        ),
        secondReference: const ProviderWorkReference(
          contactName: 'Elm Court Residents',
          contactDetails: '07700 900123',
          typeOfWork: 'EV Charger installation',
          workType: 'Domestic',
          briefDescription: 'Installed 12 smart chargers.',
        ),
      );

      final json = draft.toJson();
      final restored = ProviderVerificationDraft.fromJson(json);

      expect(restored.companyName, 'Voltage Works Ltd');
      expect(restored.usesSubcontractors, 'Yes');
      expect(restored.subcontractedServicesDescription, 'Underground cabling specialists');
      expect(restored.firstReference.contactName, 'St. Jude Hospital');
      expect(restored.firstReference.workType, 'Commercial');
      expect(restored.secondReference.contactName, 'Elm Court Residents');
      expect(restored.secondReference.workType, 'Domestic');
    });

    testWidgets('28. Provider session isolation', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('account_type'), 'Provider');
      expect(prefs.containsKey('commercial_company_name'), isFalse);
    });

    testWidgets('29. Final review screen displays real saved draft data', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final testDraft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Apex Electrical Solutions',
        contactFullName: 'Samantha Cole',
        supervisionResponsiblePerson: 'Richard Green',
        firstReference: const ProviderWorkReference(
          contactName: 'Grand Plaza Hotel',
          workType: 'Commercial',
        ),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderVerificationReviewScreen(initialDraft: testDraft),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Apex Electrical Solutions'), findsOneWidget);
      expect(find.text('Richard Green'), findsOneWidget);
      expect(find.text('Grand Plaza Hotel (Commercial)'), findsOneWidget);
    });

    testWidgets('30. Edit navigation from review screen preserves values', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final testDraft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Apex Electrical Solutions',
        supervisionResponsiblePerson: 'Richard Green',
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderVerificationReviewScreen(initialDraft: testDraft),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Edit on Step 8
      final editBtn = find.byKey(const Key('provider_btn_edit_step_8'));
      await tester.ensureVisible(editBtn);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      // Opened Step 8 screen
      expect(find.byType(ProviderSubcontractorsServiceDeliveryStep), findsOneWidget);
      expect(find.text('Richard Green'), findsOneWidget);
    });

    testWidgets('31. No fake backend submission or verification status', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSubcontractorsServiceDeliveryStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Application Verified'), findsNothing);
      expect(find.text('NICEIC Approved'), findsNothing);
      expect(find.text('Provider Account Activated'), findsNothing);
    });
  });
}

extension TestDraftHelper on ProviderSubcontractorsServiceDeliveryStepState {
  ProviderVerificationDraft buildCurrentDraftForTest() => buildCurrentDraftForTesting();
}

