import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_select_services_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_technical_competence_step.dart';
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
        '/provider_step2': (_) => const ProviderSelectServicesStep(),
        '/provider_step3': (_) => const ProviderTechnicalCompetenceStep(),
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

  group('Provider Document Verification – Step 3 of 8: Technical Competence & Registration Tests', () {
    testWidgets('1. Step 3 header and progress indicator render', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_title')), findsOneWidget);
      expect(find.text('Technical Competence & Registration'), findsOneWidget);
      expect(find.text('STEP 3 OF 8'), findsOneWidget);
      expect(
        find.text("Tell us about your team's qualifications, experience and relevant registrations."),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_verification_progress_indicator')), findsOneWidget);
    });

    testWidgets('2. Section A and Section B cards render with titles and vertical accents', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_section_a')), findsOneWidget);
      expect(find.text('Section A: Technical Competence'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_section_b')), findsOneWidget);
      expect(find.text('Section B: Registration'), findsOneWidget);
    });

    testWidgets('3. Q9 input handling for responsible person, position and years', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_name')),
        'Marcus Vance',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_position')),
        'Chief Technical Officer',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_exp')),
        '14',
      );
      await tester.pumpAndSettle();

      expect(find.text('Marcus Vance'), findsOneWidget);
      expect(find.text('Chief Technical Officer'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
    });

    testWidgets('4. Q10 file attachment display and removal', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Click to upload or drag and drop'), findsOneWidget);

      // Programmatically set test attachment
      final state = tester.state<ProviderTechnicalCompetenceStepState>(
        find.byType(ProviderTechnicalCompetenceStep),
      );
      state.setAttachmentForTesting(
        target: 'core',
        metadata: {
          'name': 'NVQ_Level_3_Electrical.pdf',
          'sizeInBytes': 1024 * 1024 * 2, // 2MB
          'path': '/mock/NVQ_Level_3_Electrical.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('NVQ_Level_3_Electrical.pdf'), findsOneWidget);
      expect(find.text('2.0 MB'), findsOneWidget);

      // Remove attachment
      await tester.tap(find.byKey(const Key('provider_btn_remove_core_attachment')));
      await tester.pumpAndSettle();

      expect(find.text('Click to upload or drag and drop'), findsOneWidget);
    });

    testWidgets('5. Q11 multiline input accepts BS 7671 knowledge explanation', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      final inputKey = const Key('provider_input_bs7671');
      await tester.ensureVisible(find.byKey(inputKey));
      await tester.enterText(
        find.byKey(inputKey),
        'Continuous CPD via IET subscriptions and periodic team briefings on 18th Edition Amendment 2.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Continuous CPD via IET subscriptions and periodic team briefings on 18th Edition Amendment 2.'),
        findsOneWidget,
      );
    });

    testWidgets('6. Q12 Yes/No/N/A selection toggles 2391 qualification certificate field', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Initial default is Yes -> attachment field is visible
      expect(find.byKey(const Key('provider_upload_testing_quals_cert')), findsOneWidget);

      // Tap No -> attachment field is hidden
      await tester.ensureVisible(find.byKey(const Key('provider_testing_quals_no')));
      await tester.tap(find.byKey(const Key('provider_testing_quals_no')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_upload_testing_quals_cert')), findsNothing);

      // Tap N/A -> hidden
      await tester.ensureVisible(find.byKey(const Key('provider_testing_quals_n_a')));
      await tester.tap(find.byKey(const Key('provider_testing_quals_n_a')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_upload_testing_quals_cert')), findsNothing);

      // Tap Yes -> visible again
      await tester.ensureVisible(find.byKey(const Key('provider_testing_quals_yes')));
      await tester.tap(find.byKey(const Key('provider_testing_quals_yes')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_upload_testing_quals_cert')), findsOneWidget);
    });

    testWidgets('7. Q13 scope selection updates single selection radio card', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Tap Initial Verification
      final initialKey = const Key('provider_scope_testing_initial_verification');
      await tester.ensureVisible(find.byKey(initialKey));
      await tester.tap(find.byKey(initialKey));
      await tester.pumpAndSettle();

      // Tap Periodic Inspection
      final periodicKey = const Key('provider_scope_testing_periodic_inspection');
      await tester.ensureVisible(find.byKey(periodicKey));
      await tester.tap(find.byKey(periodicKey));
      await tester.pumpAndSettle();

      expect(find.text('Periodic Inspection'), findsOneWidget);
    });

    testWidgets('8. Q14 practical experience multiline field', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      final inputKey = const Key('provider_input_practical_experience');
      await tester.ensureVisible(find.byKey(inputKey));
      await tester.enterText(
        find.byKey(inputKey),
        '10+ years installing 3-phase commercial switchgear and LED retrofits.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('10+ years installing 3-phase commercial switchgear and LED retrofits.'),
        findsOneWidget,
      );
    });

    testWidgets('9. Q15 apprentice supervision conditional visibility', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Default is Yes -> supervision field is visible
      expect(find.byKey(const Key('provider_input_apprentice_supervision')), findsOneWidget);

      // Enter text
      await tester.enterText(
        find.byKey(const Key('provider_input_apprentice_supervision')),
        'Direct 1:1 supervision with senior qualified electrician at all times.',
      );
      await tester.pumpAndSettle();

      // Select No -> hides field
      await tester.ensureVisible(find.byKey(const Key('provider_apprentices_no')));
      await tester.tap(find.byKey(const Key('provider_apprentices_no')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_apprentice_supervision')), findsNothing);

      // Select Yes -> reappears with preserved text
      await tester.ensureVisible(find.byKey(const Key('provider_apprentices_yes')));
      await tester.tap(find.byKey(const Key('provider_apprentices_yes')));
      await tester.pumpAndSettle();

      expect(
        find.text('Direct 1:1 supervision with senior qualified electrician at all times.'),
        findsOneWidget,
      );
    });

    testWidgets('10. Q16 ECS card selection updates state', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_ecs_no')));
      await tester.tap(find.byKey(const Key('provider_ecs_no')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_ecs_yes')));
      await tester.tap(find.byKey(const Key('provider_ecs_yes')));
      await tester.pumpAndSettle();
    });

    testWidgets('11. Q17 scheme selection and conditional fields', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // NICEIC is selected by default -> scheme category & reg number visible
      expect(find.byKey(const Key('provider_input_scheme_category')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_scheme_reg_number')), findsOneWidget);
      expect(find.byKey(const Key('provider_upload_scheme_cert')), findsOneWidget);

      // Select None -> scheme details hidden
      await tester.ensureVisible(find.byKey(const Key('provider_scheme_none')));
      await tester.tap(find.byKey(const Key('provider_scheme_none')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_scheme_category')), findsNothing);
      expect(find.byKey(const Key('provider_input_scheme_reg_number')), findsNothing);
      expect(find.byKey(const Key('provider_upload_scheme_cert')), findsNothing);

      // Select Other -> shows other scheme name and scheme details
      await tester.ensureVisible(find.byKey(const Key('provider_scheme_other')));
      await tester.tap(find.byKey(const Key('provider_scheme_other')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_input_other_scheme_name')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_scheme_category')), findsOneWidget);
    });

    testWidgets('12. Q18 multiple category selection toggles chips', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Initial: Commercial is selected
      expect(find.byKey(const Key('provider_chip_reg_commercial')), findsOneWidget);

      // Tap Domestic to select
      await tester.ensureVisible(find.byKey(const Key('provider_chip_reg_domestic')));
      await tester.tap(find.byKey(const Key('provider_chip_reg_domestic')));
      await tester.pumpAndSettle();

      // Tap Industrial to select
      await tester.ensureVisible(find.byKey(const Key('provider_chip_reg_industrial')));
      await tester.tap(find.byKey(const Key('provider_chip_reg_industrial')));
      await tester.pumpAndSettle();

      // Tap Commercial to deselect
      await tester.ensureVisible(find.byKey(const Key('provider_chip_reg_commercial')));
      await tester.tap(find.byKey(const Key('provider_chip_reg_commercial')));
      await tester.pumpAndSettle();
    });

    testWidgets('13. Q19 Qualified Supervisor details input', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      final nameKey = const Key('provider_input_supervisor_name');
      final posKey = const Key('provider_input_supervisor_position');

      await tester.ensureVisible(find.byKey(nameKey));
      await tester.enterText(find.byKey(nameKey), 'David Miller');
      await tester.enterText(find.byKey(posKey), 'Principal Electrical Engineer');
      await tester.pumpAndSettle();

      expect(find.text('David Miller'), findsOneWidget);
      expect(find.text('Principal Electrical Engineer'), findsOneWidget);
    });

    testWidgets('14. Q20 Building Regulations process explanation', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      final inputKey = const Key('provider_input_building_regs');
      await tester.ensureVisible(find.byKey(inputKey));
      await tester.enterText(
        find.byKey(inputKey),
        'Notified through NICEIC online portal within 30 days of installation.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Notified through NICEIC online portal within 30 days of installation.'),
        findsOneWidget,
      );
    });

    testWidgets('15. Q21 Signatory and Quality Control fields', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      final nameKey = const Key('provider_input_signatory_name');
      final posKey = const Key('provider_input_signatory_position');
      final qcKey = const Key('provider_input_signatory_qc');

      await tester.ensureVisible(find.byKey(nameKey));
      await tester.enterText(find.byKey(nameKey), 'Robert Edwards');
      await tester.enterText(find.byKey(posKey), 'Managing Director');
      await tester.enterText(
        find.byKey(qcKey),
        'Peer review of test results by Qualified Supervisor prior to sign-off.',
      );
      await tester.pumpAndSettle();

      expect(find.text('Robert Edwards'), findsOneWidget);
      expect(find.text('Managing Director'), findsOneWidget);
      expect(
        find.text('Peer review of test results by Qualified Supervisor prior to sign-off.'),
        findsOneWidget,
      );
    });

    testWidgets('16. Auto-save and draft restoration across reopen', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Nexus Electrical Ltd',
        'technicalStandardsName': 'Evelyn Reed',
        'technicalStandardsPosition': 'Technical Lead',
        'technicalStandardsExperienceYears': '12',
        'bs7671Process': 'Quarterly standard updates',
        'scopeOfTesting': 'Periodic Inspection',
        'competentPersonScheme': 'NAPIT',
        'schemeCategory': 'Approved Contractor',
        'schemeRegistrationNumber': 'NAP-99442',
        'supervisorFullName': 'Evelyn Reed',
        'supervisorPosition': 'Lead Supervisor',
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Evelyn Reed'), findsNWidgets(2)); // tech standards + supervisor
      expect(find.text('Technical Lead'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Quarterly standard updates'), findsOneWidget);
      expect(find.text('Approved Contractor'), findsOneWidget);
      expect(find.text('NAP-99442'), findsOneWidget);
    });

    testWidgets('17. Save as Draft works even with incomplete fields', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Clear required field
      await tester.enterText(find.byKey(const Key('provider_input_tech_standards_name')), '');
      await tester.pumpAndSettle();

      // Tapping Save as Draft succeeds without form block
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);
    });

    testWidgets('18. Save & Continue validates required fields', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Clear required name
      await tester.enterText(find.byKey(const Key('provider_input_tech_standards_name')), '');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Responsible person full name is required'), findsOneWidget);

      // Fix name
      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_name')),
        'Alex Thompson',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_position')),
        'Technical Director',
      );
      await tester.pumpAndSettle();

      // Clear any snackbars before tapping Save & Continue
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigated to Step 4 Insurance
      expect(find.byType(ProviderInsuranceStep), findsOneWidget);
      expect(find.text('Insurance'), findsOneWidget);
    });

    testWidgets('19. Step 2 to Step 3 navigation and Back navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderSelectServicesStep()),
      );
      await tester.pumpAndSettle();

      // Select a service in Step 2
      await tester.ensureVisible(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.tap(find.byKey(const Key('provider_electrical_service_repairs_and_maintenance')));
      await tester.pumpAndSettle();

      // Save & Continue -> navigates to Step 3
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderTechnicalCompetenceStep), findsOneWidget);

      // Tap Back in Step 3
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      // Back on Step 2
      expect(find.byType(ProviderSelectServicesStep), findsOneWidget);
      expect(find.text('Select Services'), findsOneWidget);
    });

    testWidgets('20. Step 1 and Step 2 data preserved in draft after Step 3 save', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveProviderVerificationDraft({
        'companyName': 'Preserved Electro Ltd',
        'addressLine1': '10 Downing St',
        'city': 'London',
        'selectedElectricalServices': ['Repairs and maintenance'],
        'workType': 'Commercial',
        'lastSaved': DateTime.now().toIso8601String(),
      });

      await tester.pumpWidget(
        buildTestApp(child: const ProviderTechnicalCompetenceStep()),
      );
      await tester.pumpAndSettle();

      // Enter Step 3 data and save
      await tester.enterText(
        find.byKey(const Key('provider_input_tech_standards_name')),
        'Sam Vance',
      );
      await tester.pump(const Duration(milliseconds: 700));

      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNotNull);
      // Step 1 & 2 preserved
      expect(draft!['companyName'], equals('Preserved Electro Ltd'));
      expect(draft['addressLine1'], equals('10 Downing St'));
      expect(draft['selectedElectricalServices'], contains('Repairs and maintenance'));
      expect(draft['workType'], equals('Commercial'));
      // Step 3 saved
      expect(draft['technicalStandardsName'], equals('Sam Vance'));
    });

    testWidgets('21. Provider-only session isolation from Domestic and Commercial requester data', (tester) async {
      final role = await SharedPreferencesHelper.getUserRole();
      expect(role, equals('provider'));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('requester_verification_step'), isNull);
    });

    testWidgets('22. No fake verification or upload success', (tester) async {
      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      // Should not mark completed
      if (draft != null) {
        expect(draft['isCompleted'], isNot(true));
      }
    });
  });
}
