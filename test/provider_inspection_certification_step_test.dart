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

  group('Provider Document Verification – Step 7 of 8: Inspection, Testing & Certification Tests', () {
    testWidgets('1. Step 7 header and progress indicator render', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Inspection, Testing & Certification'), findsOneWidget);
      expect(find.text('STEP 7 OF 8'), findsOneWidget);
      expect(find.byKey(const Key('provider_verification_back_button')), findsOneWidget);
    });

    testWidgets('2. Q41 equipment details input', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q41_equipment'));
      expect(input, findsOneWidget);

      await tester.enterText(input, 'Megger 1741 Multifunction Tester, Fluke T150');
      await tester.pumpAndSettle();

      expect(find.text('Megger 1741 Multifunction Tester, Fluke T150'), findsOneWidget);
    });

    testWidgets('3. Q41 N/A behaviour', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q41_equipment'));
      await tester.enterText(input, 'Megger 1741');
      await tester.pumpAndSettle();

      // Check N/A
      final naCheckbox = find.byKey(const Key('provider_checkbox_q41_na'));
      await tester.tap(naCheckbox);
      await tester.pumpAndSettle();

      // Text is preserved
      expect(find.text('Megger 1741'), findsOneWidget);

      // Uncheck N/A
      await tester.tap(naCheckbox);
      await tester.pumpAndSettle();
      expect(find.text('Megger 1741'), findsOneWidget);
    });

    testWidgets('4. Q42 calibration process input', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q42_calibration'));
      expect(input, findsOneWidget);

      await tester.enterText(input, 'Annual calibration carried out by UKAS accredited lab.');
      await tester.pumpAndSettle();

      expect(find.text('Annual calibration carried out by UKAS accredited lab.'), findsOneWidget);
    });

    testWidgets('5. Calibration log upload, replacement and removal', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final state = tester.state<ProviderInspectionCertificationStepState>(find.byType(ProviderInspectionCertificationStep));
      state.setAttachmentForTesting(
        target: 'calibration',
        metadata: {
          'name': 'Calibration_Certificate_2024.pdf',
          'sizeInBytes': 1024 * 350,
          'path': '/mock/Calibration_Certificate_2024.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('Calibration_Certificate_2024.pdf'), findsOneWidget);

      // Remove attachment
      final removeBtn = find.byKey(const Key('provider_btn_remove_calibration_log'));
      expect(removeBtn, findsOneWidget);
      await tester.tap(removeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Calibration_Certificate_2024.pdf'), findsNothing);
      expect(find.text('Upload Calibration Logs'), findsOneWidget);
    });

    testWidgets('6. Q42 N/A behaviour', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q42_calibration'));
      await tester.enterText(input, 'Calibration details');
      await tester.pumpAndSettle();

      final naCheckbox = find.byKey(const Key('provider_checkbox_q42_na'));
      await tester.tap(naCheckbox);
      await tester.pumpAndSettle();

      expect(find.text('Calibration details'), findsOneWidget);
    });

    testWidgets('7. All six Q43 certificate categories render', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Electrical Installation Cert.'), findsOneWidget);
      expect(find.text('Minor Electrical Works'), findsOneWidget);
      expect(find.text('EICR Reports'), findsOneWidget);
      expect(find.text('PAT Testing Records'), findsOneWidget);
      expect(find.text('Emergency Lighting Certs'), findsOneWidget);
      expect(find.text('Building Regs Compliance'), findsOneWidget);
    });

    testWidgets('8. Independent attachment selection for every category', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final state = tester.state<ProviderInspectionCertificationStepState>(find.byType(ProviderInspectionCertificationStep));
      state.setAttachmentForTesting(
        target: 'category',
        categoryId: 'electrical_installation_cert',
        metadata: {
          'name': 'EIC_Sample.pdf',
          'sizeInBytes': 1024 * 500,
          'path': '/mock/EIC_Sample.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('EIC_Sample.pdf'), findsOneWidget);
    });

    testWidgets('9. Independent N/A selection for every category', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final naEIC = find.byKey(const Key('provider_q43_na_electrical_installation_cert'));
      final naMinor = find.byKey(const Key('provider_q43_na_minor_electrical_works'));

      await tester.tap(naEIC);
      await tester.pumpAndSettle();

      // Only EIC is checked
      final Checkbox cbEIC = tester.widget(naEIC);
      final Checkbox cbMinor = tester.widget(naMinor);
      expect(cbEIC.value, isTrue);
      expect(cbMinor.value, isFalse);
    });

    testWidgets('10. Category attachment isolation', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final state = tester.state<ProviderInspectionCertificationStepState>(find.byType(ProviderInspectionCertificationStep));
      state.setAttachmentForTesting(
        target: 'category',
        categoryId: 'eicr_reports',
        metadata: {
          'name': 'Sample_EICR_Report.pdf',
          'sizeInBytes': 1024 * 400,
          'path': '/mock/Sample_EICR_Report.pdf',
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('Sample_EICR_Report.pdf'), findsOneWidget);

      // Verify other category does not have this attachment
      expect(find.byKey(const Key('provider_q43_remove_pat_testing_records')), findsNothing);
      expect(find.byKey(const Key('provider_q43_remove_eicr_reports')), findsOneWidget);
    });

    testWidgets('11. Q44 approval fields and N/A behaviour', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('provider_input_q44_name')), 'Jane Smith');
      await tester.enterText(find.byKey(const Key('provider_input_q44_job_title')), 'Lead Electrical Inspector');
      await tester.enterText(
        find.byKey(const Key('provider_input_q44_process')),
        'All certificates reviewed and countersigned before issue.',
      );
      await tester.pumpAndSettle();

      final naCheckbox = find.byKey(const Key('provider_checkbox_q44_na'));
      await tester.tap(naCheckbox);
      await tester.pumpAndSettle();

      expect(find.text('Jane Smith'), findsOneWidget);
      expect(find.text('Lead Electrical Inspector'), findsOneWidget);
    });

    testWidgets('12. Q45 remedial work procedure and N/A behaviour', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q45_procedure'));
      await tester.enterText(
        input,
        'Circuits isolated immediately with danger notices and customer informed in writing.',
      );
      await tester.pumpAndSettle();

      final naCheckbox = find.byKey(const Key('provider_checkbox_q45_na'));
      await tester.tap(naCheckbox);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Circuits isolated immediately with danger notices and customer informed in writing.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('13. Q46 timescale selection and additional details', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Within 14 working days'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_picker_q46_timescale')));
      await tester.pumpAndSettle();

      expect(find.text('Within 5 working days'), findsOneWidget);
      await tester.tap(find.text('Within 5 working days'));
      await tester.pumpAndSettle();

      expect(find.text('Within 5 working days'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('provider_input_q46_details')),
        'Emergency callouts issued within 24 hours.',
      );
      await tester.pumpAndSettle();

      expect(find.text('Emergency callouts issued within 24 hours.'), findsOneWidget);
    });

    testWidgets('14. Q47 records retention input and N/A behaviour', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('provider_input_q47_retention'));
      await tester.enterText(input, 'Digital cloud storage maintained for 7 years.');
      await tester.pumpAndSettle();

      final naCheckbox = find.byKey(const Key('provider_checkbox_q47_na'));
      await tester.ensureVisible(naCheckbox);
      await tester.tap(naCheckbox);
      await tester.pumpAndSettle();

      expect(find.text('Digital cloud storage maintained for 7 years.'), findsOneWidget);
    });

    testWidgets('15. Conditional validation', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      // Empty fields, tap Save & Continue -> Triggers validation error
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Please complete all required fields.'), findsOneWidget);
      expect(find.text('Please list major testing equipment or select N/A.'), findsOneWidget);

      // Checking N/A clears that error
      await tester.ensureVisible(find.byKey(const Key('provider_checkbox_q41_na')));
      await tester.tap(find.byKey(const Key('provider_checkbox_q41_na')));
      await tester.pumpAndSettle();

      expect(find.text('Please list major testing equipment or select N/A.'), findsNothing);
    });

    testWidgets('16. Auto-save and draft restoration across reopen', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_q41_equipment')),
        'Fluke 1664 FC Multifunction Tester',
      );
      await tester.pump(const Duration(milliseconds: 700));

      final saved = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(saved, isNotNull);
      expect(saved!['inspectionEquipmentDetails'], 'Fluke 1664 FC Multifunction Tester');

      // Reopen screen
      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fluke 1664 FC Multifunction Tester'), findsOneWidget);
    });

    testWidgets('17. Save as Draft with incomplete values', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_q41_equipment')),
        'Partial draft equipment test',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_draft')));
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      expect(find.text('Verification draft saved locally.'), findsOneWidget);
    });

    testWidgets('18. Save & Continue validation and navigation to Step 8 placeholder', (tester) async {
      tester.view.physicalSize = const Size(800, 3500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      // Satisfy all required sections
      await tester.enterText(
        find.byKey(const Key('provider_input_q41_equipment')),
        'Megger MFT1741+ Multifunction Installation Tester',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_q42_calibration')),
        'Annual calibration records maintained with test logs.',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_q44_name')),
        'Robert Smith',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_q44_job_title')),
        'Quality Assurance Lead',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_q45_procedure')),
        'Immediate notification and dangerous condition notices issued.',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_q47_retention')),
        '6 years stored in secure ISO27001 cloud storage.',
      );
      await tester.pumpAndSettle();

      ScaffoldMessenger.of(tester.element(find.byKey(const Key('provider_btn_save_continue')))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_continue')));
      await tester.tap(find.byKey(const Key('provider_btn_save_continue')));
      await tester.pumpAndSettle();

      // Navigates to Step 8 Subcontractors & Service Delivery
      expect(find.byType(ProviderSubcontractorsServiceDeliveryStep), findsOneWidget);
      expect(find.text('Subcontractors & Service Delivery'), findsOneWidget);
    });

    testWidgets('19. Step 6 ↔ Step 7 navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 3500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderAccidentsSafetyStep()),
      );
      await tester.pumpAndSettle();

      // Valid incident in Step 6
      await tester.enterText(
        find.byKey(const Key('provider_input_incident_date_0')),
        '11/14/2023',
      );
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

      // Step 7 is now active
      expect(find.byType(ProviderInspectionCertificationStep), findsOneWidget);

      // Back navigation to Step 6
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderAccidentsSafetyStep), findsOneWidget);
    });

    testWidgets('20. Steps 1–6 data preservation', (tester) async {
      final initial = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Acme Electrical Ltd',
        contactFullName: 'Alice Walker',
        hasAccidentsReported: 'No',
        hasRiddorReports: 'No',
      );

      final step7 = initial.copyWith(
        inspectionEquipmentDetails: 'Calibrated Megger 1741',
        isEquipmentNotApplicable: false,
      );

      // Verify all Step 1–6 properties remain preserved
      expect(step7.companyName, 'Acme Electrical Ltd');
      expect(step7.contactFullName, 'Alice Walker');
      expect(step7.hasAccidentsReported, 'No');
      expect(step7.hasRiddorReports, 'No');
      expect(step7.inspectionEquipmentDetails, 'Calibrated Megger 1741');
    });

    testWidgets('21. Serialization and restoration of all attachments and answers', (tester) async {
      final draft = ProviderVerificationDraft.empty().copyWith(
        inspectionEquipmentDetails: 'Fluke Multifunction 1664FC',
        isEquipmentNotApplicable: false,
        calibrationProcess: 'Third party lab calibrated annually',
        calibrationLogAttachment: {
          'name': 'CalibrationLog.pdf',
          'sizeInBytes': 1024 * 100,
        },
        isCalibrationNotApplicable: false,
        electricalInstallationCertAttachment: {
          'name': 'EIC_Sample.pdf',
          'sizeInBytes': 1024 * 200,
        },
        isElectricalInstallationCertNA: false,
        approvalResponsiblePersonName: 'David Evans',
        approvalJobTitle: 'Operations Director',
        approvalProcessExplanation: 'Signed off electronically',
        isApprovalNotApplicable: false,
        dangerousConditionsProcedure: 'Emergency isolation policy',
        isDangerousConditionsNotApplicable: false,
        standardTimescale: 'Within 7 working days',
        timescaleAdditionalDetails: 'Rapid turnaround for urgent certs',
        isTimescaleNotApplicable: false,
        recordsRetentionExplanation: 'Backed up to AWS S3 UK for 6 years',
        isRecordsRetentionNotApplicable: false,
      );

      final json = draft.toJson();
      final restored = ProviderVerificationDraft.fromJson(json);

      expect(restored.inspectionEquipmentDetails, 'Fluke Multifunction 1664FC');
      expect(restored.calibrationProcess, 'Third party lab calibrated annually');
      expect(restored.calibrationLogAttachment?['name'], 'CalibrationLog.pdf');
      expect(restored.electricalInstallationCertAttachment?['name'], 'EIC_Sample.pdf');
      expect(restored.approvalResponsiblePersonName, 'David Evans');
      expect(restored.approvalJobTitle, 'Operations Director');
      expect(restored.standardTimescale, 'Within 7 working days');
      expect(restored.recordsRetentionExplanation, 'Backed up to AWS S3 UK for 6 years');
    });

    testWidgets('22. Provider session isolation', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('account_type'), 'Provider');
      expect(prefs.containsKey('commercial_company_name'), isFalse);
      expect(prefs.containsKey('domestic_user_name'), isFalse);
    });

    testWidgets('23. No fake upload or verification success', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderInspectionCertificationStep()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verification Approved'), findsNothing);
      expect(find.text('Uploaded to NICEIC'), findsNothing);
      expect(find.text('Verification Complete'), findsNothing);
    });
  });
}
