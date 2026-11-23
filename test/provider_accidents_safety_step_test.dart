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
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_accidents_safety_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_health_safety_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_inspection_certification_step.dart';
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

  group('Provider Document Verification – Step 6 of 8: Accidents & Safety Record Tests', () {
    testWidgets('1. Step 6 header and progress indicator render', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_title')), findsOneWidget);
      expect(find.text('STEP 6 OF 8'), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_progress_indicator')), findsOneWidget);
    });

    testWidgets('2. Screen title and subtitle', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Accidents & Safety Record'), findsOneWidget);
      expect(
        find.text("Tell us about your company's accident history, reporting and safety improvements."),
        findsOneWidget,
      );
    });

    testWidgets('3. Q36 Yes/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Q36'), findsOneWidget);
      expect(
        find.text('Have there been any accidents, injuries, or occupational ill health reported in the last 3 years?'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_q36_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_q36_no')), findsOneWidget);

      // Default is Yes -> Incident card is visible
      expect(find.byKey(const Key('provider_card_incident_0')), findsOneWidget);

      // Tap No -> Incident card is hidden
      await tester.tap(find.byKey(const Key('provider_q36_no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_card_incident_0')), findsNothing);

      // Tap Yes again -> Incident card reappears
      await tester.tap(find.byKey(const Key('provider_q36_yes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_card_incident_0')), findsOneWidget);
    });

    testWidgets('4. Incident card visibility when Yes is selected', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_incident_0')), findsOneWidget);
      expect(find.text('INCIDENT #1'), findsOneWidget);
      expect(find.text('Do not include personally identifying information.'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_add_incident')), findsOneWidget);
    });

    testWidgets('5. Incident fields and date selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_incident_date_0')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_incident_details_0')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_incident_corrective_0')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('provider_input_incident_details_0')),
        'Updated slip and fall record for warehouse.',
      );
      await tester.pumpAndSettle();

      expect(find.text('Updated slip and fall record for warehouse.'), findsOneWidget);
    });

    testWidgets('6. Add another incident', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_incident_0')), findsOneWidget);
      expect(find.byKey(const Key('provider_card_incident_1')), findsNothing);

      // Tap + Add another incident
      await tester.ensureVisible(find.byKey(const Key('provider_btn_add_incident')));
      await tester.tap(find.byKey(const Key('provider_btn_add_incident')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_incident_1')), findsOneWidget);
    });

    testWidgets('7. Sequential incident numbering', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('INCIDENT #1'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('provider_btn_add_incident')));
      await tester.tap(find.byKey(const Key('provider_btn_add_incident')));
      await tester.pumpAndSettle();

      expect(find.text('INCIDENT #1'), findsOneWidget);
      expect(find.text('INCIDENT #2'), findsOneWidget);
    });

    testWidgets('8. Delete an individual incident', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Add a second incident
      await tester.ensureVisible(find.byKey(const Key('provider_btn_add_incident')));
      await tester.tap(find.byKey(const Key('provider_btn_add_incident')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_incident_1')), findsOneWidget);

      // Delete the second incident
      await tester.tap(find.byKey(const Key('provider_btn_delete_incident_1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_incident_1')), findsNothing);
      expect(find.byKey(const Key('provider_card_incident_0')), findsOneWidget);
    });

    testWidgets('9. Remaining incidents preserve their data after deletion', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Set text in incident 0
      await tester.enterText(
        find.byKey(const Key('provider_input_incident_details_0')),
        'First incident details stay preserved',
      );
      await tester.pumpAndSettle();

      // Add incident 1
      await tester.ensureVisible(find.byKey(const Key('provider_btn_add_incident')));
      await tester.tap(find.byKey(const Key('provider_btn_add_incident')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_incident_details_1')),
        'Second incident to be deleted',
      );
      await tester.pumpAndSettle();

      // Delete incident 1
      await tester.tap(find.byKey(const Key('provider_btn_delete_incident_1')));
      await tester.pumpAndSettle();

      // Incident 0 data remains intact
      expect(find.text('First incident details stay preserved'), findsOneWidget);
    });

    testWidgets('10. Q36 No hides incident cards', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_q36_no')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_incident_0')), findsNothing);
      expect(find.byKey(const Key('provider_btn_add_incident')), findsNothing);
      expect(find.text('Do not include personally identifying information.'), findsNothing);
    });

    testWidgets('11. Previous incident data restores when switching back to Yes', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_incident_details_0')),
        'Trip on cables during test',
      );
      await tester.pumpAndSettle();

      // Switch to No
      await tester.tap(find.byKey(const Key('provider_q36_no')));
      await tester.pumpAndSettle();
      expect(find.text('Trip on cables during test'), findsNothing);

      // Switch to Yes
      await tester.tap(find.byKey(const Key('provider_q36_yes')));
      await tester.pumpAndSettle();
      expect(find.text('Trip on cables during test'), findsOneWidget);
    });

    testWidgets('12. Q37 RIDDOR Yes/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Q37'), findsOneWidget);
      expect(find.byKey(const Key('provider_q37_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_q37_no')), findsOneWidget);

      // Default is No
      expect(find.byKey(const Key('provider_input_riddor_details')), findsNothing);

      // Tap Yes
      await tester.ensureVisible(find.byKey(const Key('provider_q37_yes')));
      await tester.tap(find.byKey(const Key('provider_q37_yes')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_riddor_details')), findsOneWidget);
    });

    testWidgets('13. Q38 Enforcement Yes/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Q38'), findsOneWidget);
      expect(find.byKey(const Key('provider_q38_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_q38_no')), findsOneWidget);

      expect(find.byKey(const Key('provider_input_enforcement_details')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('provider_q38_yes')));
      await tester.tap(find.byKey(const Key('provider_q38_yes')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_enforcement_details')), findsOneWidget);
    });

    testWidgets('14. Q39 Investigation Yes/No selection', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Q39'), findsOneWidget);
      expect(find.byKey(const Key('provider_q39_yes')), findsOneWidget);
      expect(find.byKey(const Key('provider_q39_no')), findsOneWidget);

      expect(find.byKey(const Key('provider_input_investigation_details')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('provider_q39_yes')));
      await tester.tap(find.byKey(const Key('provider_q39_yes')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_investigation_details')), findsOneWidget);
    });

    testWidgets('15. Q40 multiline text entry', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Q40'), findsOneWidget);
      expect(find.text('Near Misses and Lessons Learned'), findsOneWidget);
      expect(find.byKey(const Key('provider_input_q40_near_misses')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('provider_input_q40_near_misses')));
      await tester.enterText(
        find.byKey(const Key('provider_input_q40_near_misses')),
        'Near misses logged on mobile app and discussed in weekly briefings.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Near misses logged on mobile app and discussed in weekly briefings.'),
        findsOneWidget,
      );
    });

    testWidgets('16. Conditional validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Clear date and details while Q36 is Yes
      await tester.enterText(find.byKey(const Key('provider_input_incident_date_0')), '');
      await tester.enterText(find.byKey(const Key('provider_input_incident_details_0')), '');
      await tester.pumpAndSettle();

      // Clear snackbars
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Date is required'), findsOneWidget);
      expect(find.text('Incident details are required'), findsOneWidget);
    });

    testWidgets('17. Inline validation and scroll-to-error behaviour', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('provider_input_incident_details_0')), '');
      await tester.pumpAndSettle();

      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please complete all required fields.'), findsOneWidget);
    });

    testWidgets('18. Auto-save and draft restoration across reopen', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_incident_details_0')),
        'Auto save tested incident report.',
      );
      await tester.pump(const Duration(milliseconds: 700));

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
      expect(savedMap!['incidents'], isNotEmpty);

      // Reopen fresh instance
      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Auto save tested incident report.'), findsOneWidget);
    });

    testWidgets('19. Save as Draft with incomplete data', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Clear required fields
      await tester.enterText(find.byKey(const Key('provider_input_incident_date_0')), '');
      await tester.enterText(find.byKey(const Key('provider_input_incident_details_0')), '');
      await tester.pumpAndSettle();

      // Tap Save as Draft
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);

      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap, isNotNull);
    });

    testWidgets('20. Save & Continue validation and navigation to Step 7 placeholder', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Valid incident
      await tester.enterText(find.byKey(const Key('provider_input_incident_date_0')), '11/14/2023');
      await tester.enterText(
        find.byKey(const Key('provider_input_incident_details_0')),
        'Minor sprain, recovered in 3 days.',
      );
      await tester.pumpAndSettle();

      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigates to Step 7 Inspection, Testing & Certification
      expect(find.byType(ProviderInspectionCertificationStep), findsOneWidget);
      expect(find.text('Inspection, Testing & Certification'), findsOneWidget);
    });

    testWidgets('21. Step 5 ↔ Step 6 navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHealthSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Set valid state in Step 5
      await tester.ensureVisible(find.byKey(const Key('provider_advisory_none')));
      await tester.tap(find.byKey(const Key('provider_advisory_none')));
      await tester.pumpAndSettle();

      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigates to Step 6
      expect(find.byType(ProviderAccidentsSafetyStep), findsOneWidget);

      // Back returns to Step 5
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHealthSafetyStep), findsOneWidget);
    });

    testWidgets('22. Steps 1–5 data preservation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Fixora Solutions Ltd',
        'registrationNumber': '12345678',
        'selectedServices': ['electrical_repairs_and_maintenance'],
        'technicalStandardsName': 'John Sparks',
        'publicLiabilityInsurer': 'Aviva Insurance Ltd',
        'advisoryType': 'Internal',
        'currentStep': 5,
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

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
      expect(savedMap['advisoryType'], equals('Internal'));
    });

    testWidgets('23. Multiple incident JSON serialization and restoration', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final incidents = [
        const SafetyIncidentRecord(
          id: 'inc_1',
          date: '10/05/2022',
          details: 'Scaffold bump',
          correctiveActions: 'Hard hat mandatory enforcement',
        ),
        const SafetyIncidentRecord(
          id: 'inc_2',
          date: '12/08/2023',
          details: 'Cable trip',
          correctiveActions: 'Cable guards applied',
        ),
      ];

      final draft = ProviderVerificationDraft.empty().copyWith(
        hasAccidentsReported: 'Yes',
        incidents: incidents,
      );

      final json = draft.toJson();
      final restored = ProviderVerificationDraft.fromJson(json);

      expect(restored.incidents.length, equals(2));
      expect(restored.incidents[0].details, equals('Scaffold bump'));
      expect(restored.incidents[1].details, equals('Cable trip'));
    });

    testWidgets('24. Provider session isolation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_id', 'dom-12345');
      await prefs.setString('commercial_org_id', 'org-67890');

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(prefs.getString('domestic_user_id'), equals('dom-12345'));
      expect(prefs.getString('commercial_org_id'), equals('org-67890'));
      expect(prefs.getString('provider_verification_draft'), isNotNull);
    });

    testWidgets('25. No fake RIDDOR submission or verification status', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      final savedDraft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedDraft, isNotNull);
      expect(savedDraft!['isVerified'], isNull);
      expect(savedDraft['verificationStatus'], isNull);
      expect(savedDraft['riddorSubmittedOnline'], isNull);
    });
  });
}

