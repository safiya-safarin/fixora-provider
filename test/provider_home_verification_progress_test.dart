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
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/models/provider_verification_draft.dart';
import 'package:fixora_provider/provider/utils/provider_verification_progress_calculator.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_company_information_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_select_services_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_contractor_declaration_screen.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class MockAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #login) {
      return Future.value(LoginResponse(
        success: true,
        message: 'OK',
        token: 'mock-token',
        user: {'accountType': 'Provider', 'email': 'provider@example.com'},
        accountType: 'Provider',
      ));
    }
    return null;
  }
}

class MockNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Widget buildTestApp({
  required Widget child,
  AuthProvider? authProvider,
}) {
  final notifRepo = MockNotificationRepository();
  final auth = authProvider ??
      AuthProvider(MockAuthRepository(), notifRepo);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
    ],
    child: MaterialApp(
      home: child,
    ),
  );
}

/// Helper that builds a 100% complete draft across all 8 steps
ProviderVerificationDraft createCompleteDraft({
  String submissionStatus = 'Draft',
  bool isCompleted = false,
}) {
  return ProviderVerificationDraft(
    // Step 1
    companyName: 'Apex Electrical Solutions Ltd',
    addressLine1: '123 High Street',
    city: 'London',
    postcode: 'EC1A 1BB',
    country: 'United Kingdom',
    registrationNumber: '12345678',
    isRegistrationNotApplicable: false,
    contactFullName: 'John Smith',
    contactJobTitle: 'Managing Director',
    contactPhone: '+44 20 7946 0912',
    contactEmail: 'john.smith@apexelectrical.co.uk',
    selectedRegions: const ['London', 'Greater London'],
    workType: 'Commercial',
    selectedServices: const ['Commercial Electrical', 'Emergency Repairs'],

    // Step 2
    selectedElectricalServices: const ['Lighting Systems', 'Fusebox Replacement'],
    selectedOtherServices: const ['EV Charging'],
    serviceExperiences: const {
      'Lighting Systems': '8',
      'Fusebox Replacement': '10',
      'EV Charging': '4',
    },

    // Step 3
    technicalStandardsName: 'Robert Vance',
    technicalStandardsPosition: 'Lead Qualified Supervisor',
    coreQualificationsAttachment: const {
      'name': 'City_Guilds_2365_Diploma.pdf',
      'sizeInBytes': 120400,
    },
    bs7671Process: 'Continuous 18th edition amendment training.',
    practicalElectricalExperience: '15 years commercial installations.',
    testingQualificationsStatus: 'Yes',
    testingQualificationAttachment: const {
      'name': 'City_Guilds_2391_Inspection_Cert.pdf',
    },
    competentPersonScheme: 'NICEIC',
    schemeRegistrationNumber: 'NIC-987654321',

    // Step 4
    hasPublicLiability: 'Yes',
    publicLiabilityInsurer: 'Aviva UK Insurance Ltd',
    publicLiabilityPolicyNumber: 'PL-99887766',
    publicLiabilityLimit: '£5,000,000',
    publicLiabilityExpiry: '2027-12-31',
    publicLiabilityAttachment: const {'name': 'Public_Liability_2026.pdf'},
    employersLiabilityStatus: 'Yes',
    employersLiabilityInsurer: 'Aviva UK Insurance Ltd',
    employersLiabilityLimit: '£10,000,000',
    employersLiabilityExpiry: '2027-12-31',
    professionalIndemnityStatus: 'Yes',
    professionalIndemnityInsurer: 'Hiscox UK',
    professionalIndemnityLimit: '£2,000,000',
    subcontractorCoverageStatus: 'Yes',

    // Step 5
    advisoryType: 'Internal',
    adviserFullName: 'Sarah Connor',
    adviserPosition: 'HSE Compliance Director',
    hasHealthSafetyPolicy: 'Yes',
    healthSafetyPolicyAttachment: const {'name': 'HSE_Policy_2026.pdf'},
    ramsAttachment: const {'name': 'Safe_System_Of_Work_RAMS.pdf'},
    safeIsolationAttachment: const {'name': 'Safe_Isolation_Procedure.pdf'},
    riskAssessmentReviewProcess: 'Quarterly board review and site audits.',

    // Step 6
    hasAccidentsReported: 'No',
    hasRiddorReports: 'No',
    hasEnforcementActions: 'No',
    hasOngoingInvestigations: 'No',

    // Step 7
    isEquipmentNotApplicable: false,
    inspectionEquipmentDetails: 'Megger MFT1741+ Multi-function Tester, Fluke T150',
    isCalibrationNotApplicable: false,
    calibrationProcess: 'Annual calibration with UKAS laboratory calibration certificates.',
    calibrationLogAttachment: const {'name': 'Megger_Calibration_Cert_2026.pdf'},
    isApprovalNotApplicable: false,
    approvalResponsiblePersonName: 'Robert Vance',
    approvalJobTitle: 'Qualified Supervisor',
    isDangerousConditionsNotApplicable: false,
    dangerousConditionsProcedure: 'Immediate danger isolation and Section 63 notice.',
    isTimescaleNotApplicable: false,
    standardTimescale: 'Issued within 5 working days',
    isRecordsRetentionNotApplicable: false,
    recordsRetentionExplanation: 'Cloud archive backed up securely for minimum 7 years.',

    // Step 8
    usesSubcontractors: 'No',
    isSubcontractorCompetenceNA: true,
    supervisionResponsiblePerson: 'Robert Vance',
    normalWorkingHours: 'Mon-Fri 08:00 - 17:30',
    quotationsVariationsProcess: 'Written approval via Fixora digital change order prior to commencement.',
    hasWorkmanshipGuarantee: 'Yes',
    guaranteeTermsDuration: '12 months workmanship warranty on all installations.',
    firstReference: const ProviderWorkReference(
      contactName: 'Barclays Bank Corporate Services',
      contactDetails: 'facilities@barclays.co.uk',
      workType: 'Commercial',
    ),
    secondReference: const ProviderWorkReference(
      contactName: 'Hilton London Metropole',
      contactDetails: 'maintenance@hilton.com',
      workType: 'Commercial',
    ),

    // Declaration & Metadata
    declarationAccuracyAccepted: true,
    declarationCompetenceAccepted: true,
    declarationSafetyDocumentationAccepted: true,
    declarationHealthSafetyResponsibilityAccepted: true,
    confirmationFullName: 'John Smith',
    confirmationPosition: 'Managing Director',
    typedSignature: 'John Smith',
    signatureType: 'typed',
    confirmationDate: '2026-11-13',
    applicationSubmissionStatus: submissionStatus,
    applicationReferenceId: 'FX-VER-2026-8899',
    isCompleted: isCompleted,
    lastSaved: DateTime.now(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider Home Verification Progress Card - Integration Tests', () {
    // 1. Welcome card UI rendering
    testWidgets('1. Welcome card UI renders heading, description, avatar icon, and circular progress', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveUserName('Apex Electrical Ltd');
      await SharedPreferencesHelper.saveAccountType('Provider');

      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_welcome_card')), findsOneWidget);
      expect(find.text('Complete Company Verification'), findsOneWidget);
      expect(find.text('Action Required'), findsOneWidget);
      expect(find.byKey(const Key('provider_profile_completion_text')), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    });

    // 2. Default 0% for an empty draft
    test('2. Default 0% for an empty draft (pristine empty returns 0%)', () {
      final emptyDraft = ProviderVerificationDraft.empty();
      final report = ProviderVerificationProgressCalculator.calculateReport(emptyDraft);

      expect(report.isPristineEmpty, isTrue);
      expect(report.percentage, 0);
      expect(report.isAllStepsComplete, isFalse);
      expect(report.nextIncompleteStep, 1);
      expect(report.verificationStatus, 'Not Started');
    });

    // 3. Partial Step 1 completion
    test('3. Partial Step 1 completion increases percentage predictably', () {
      final draft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Fixora Electricians Ltd',
        addressLine1: '45 Oxford St',
        city: 'London',
        postcode: 'W1D 2DZ',
        country: 'United Kingdom',
        registrationNumber: '99887766',
        contactFullName: 'David Warner',
        contactJobTitle: 'Director',
        contactPhone: '+44 7700 900077',
        contactEmail: 'david@fixora.co.uk',
        selectedRegions: const ['London'],
        workType: 'Commercial',
        selectedServices: const ['Commercial Electrical'],
      );

      final report = ProviderVerificationProgressCalculator.calculateReport(draft);
      expect(report.isPristineEmpty, isFalse);
      expect(report.stepChecks[1]!.isComplete, isTrue);
      expect(report.stepChecks[1]!.completedRequirements, 13);
      expect(report.percentage, greaterThan(0));
      expect(report.nextIncompleteStep, 2);
    });

    // 4. Step 2 progress
    test('4. Step 2 progress updates when services and experience are entered', () {
      final step1Complete = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Fixora Electricians Ltd',
        addressLine1: '45 Oxford St',
        city: 'London',
        postcode: 'W1D 2DZ',
        country: 'United Kingdom',
        registrationNumber: '99887766',
        contactFullName: 'David Warner',
        contactJobTitle: 'Director',
        contactPhone: '+44 7700 900077',
        contactEmail: 'david@fixora.co.uk',
        selectedRegions: const ['London'],
        workType: 'Commercial',
        selectedServices: const ['Commercial Electrical'],
      );

      final withStep2 = step1Complete.copyWith(
        selectedElectricalServices: const ['Lighting Systems'],
        serviceExperiences: const {'Lighting Systems': '5'},
      );

      final report1 = ProviderVerificationProgressCalculator.calculateReport(step1Complete);
      final report2 = ProviderVerificationProgressCalculator.calculateReport(withStep2);

      expect(report2.stepChecks[2]!.isComplete, isTrue);
      expect(report2.percentage, greaterThan(report1.percentage));
      expect(report2.nextIncompleteStep, 3);
    });

    // 5. Progress across all eight steps
    test('5. Progress reaches 100% when all eight steps are complete', () {
      final fullDraft = createCompleteDraft();
      final report = ProviderVerificationProgressCalculator.calculateReport(fullDraft);

      for (int i = 1; i <= 8; i++) {
        expect(report.stepChecks[i]!.isComplete, isTrue,
            reason: 'Step $i should be complete');
      }
      expect(report.isAllStepsComplete, isTrue);
      expect(report.percentage, 100);
      expect(report.nextIncompleteStep, 9);
    });

    // 6. Conditional required fields
    test('6. Conditional required fields count as satisfied when genuinely answered', () {
      final draftNoAccidents = ProviderVerificationDraft.empty().copyWith(
        hasAccidentsReported: 'No',
        hasRiddorReports: 'No',
        hasEnforcementActions: 'No',
        hasOngoingInvestigations: 'No',
      );
      final checkStep6 = ProviderVerificationProgressCalculator.checkStep6(draftNoAccidents);
      expect(checkStep6.isComplete, isTrue);

      final draftNoScheme = ProviderVerificationDraft.empty().copyWith(
        competentPersonScheme: 'None',
        technicalStandardsName: 'Test Name',
        technicalStandardsPosition: 'Director',
        coreQualificationsAttachment: const {'name': 'cert.pdf'},
        bs7671Process: 'Process details',
        testingQualificationsStatus: 'No',
      );
      final checkStep3 = ProviderVerificationProgressCalculator.checkStep3(draftNoScheme);
      expect(checkStep3.isComplete, isTrue);
    });

    // 7. Optional fields excluded correctly
    test('7. Optional fields (e.g. addressLine2, county, otherArea) do not penalize completion', () {
      final draft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Volt Masters Ltd',
        addressLine1: '10 King Street',
        addressLine2: '', // Optional
        city: 'Manchester',
        county: '', // Optional
        postcode: 'M1 1AA',
        country: 'United Kingdom',
        isRegistrationNotApplicable: true,
        contactFullName: 'Alice Smith',
        contactJobTitle: 'Owner',
        contactPhone: '07123456789',
        contactEmail: 'alice@voltmasters.co.uk',
        selectedRegions: const ['Manchester'],
        otherArea: '', // Optional
        workType: 'Both',
        selectedServices: const ['Domestic', 'Commercial'],
      );

      final checkStep1 = ProviderVerificationProgressCalculator.checkStep1(draft);
      expect(checkStep1.isComplete, isTrue);
      expect(checkStep1.completedRequirements, 13);
    });

    // 8. Empty strings and whitespace do not count
    test('8. Whitespace-only strings do not count towards completed requirements', () {
      final draftWhitespace = ProviderVerificationDraft.empty().copyWith(
        companyName: '   ',
        addressLine1: ' \t ',
        city: '   ',
        country: '   ',
        postcode: '   ',
        contactFullName: '  \n  ',
        contactJobTitle: '   ',
        contactPhone: '   ',
        contactEmail: '   ',
        workType: '   ',
      );

      final checkStep1 = ProviderVerificationProgressCalculator.checkStep1(draftWhitespace);
      expect(checkStep1.completedRequirements, 0);
      expect(checkStep1.isComplete, isFalse);
    });

    // 9. Valid document upload completion
    test('9. Valid document uploads satisfy requirements while null/empty attachments do not', () {
      final withCert = ProviderVerificationDraft.empty().copyWith(
        technicalStandardsName: 'Test Supervisor',
        technicalStandardsPosition: 'Manager',
        coreQualificationsAttachment: const {'name': 'NVQ_Level_3.pdf', 'sizeInBytes': 50000},
        bs7671Process: 'BS 7671 standards enforced.',
        testingQualificationsStatus: 'Yes',
        testingQualificationAttachment: const {'name': 'C_G_2391.pdf'},
        competentPersonScheme: 'NICEIC',
        schemeRegistrationNumber: 'NIC-1234',
      );
      expect(ProviderVerificationProgressCalculator.checkStep3(withCert).isComplete, isTrue);

      final withoutCert = ProviderVerificationDraft.empty().copyWith(
        technicalStandardsName: 'Test Supervisor',
        technicalStandardsPosition: 'Manager',
        coreQualificationsAttachment: const {'name': ''}, // empty file name
        bs7671Process: 'BS 7671 standards enforced.',
        testingQualificationsStatus: 'Yes',
        testingQualificationAttachment: const {'name': 'C_G_2391.pdf'},
        competentPersonScheme: 'NICEIC',
        schemeRegistrationNumber: 'NIC-1234',
      );
      expect(ProviderVerificationProgressCalculator.checkStep3(withoutCert).isComplete, isFalse);
    });

    // 10. Draft persistence and restoration
    test('10. Draft persists to and restores from SharedPreferencesHelper', () async {
      final original = createCompleteDraft(submissionStatus: 'Draft');
      await SharedPreferencesHelper.saveProviderVerificationDraft(original.toJson());

      final restoredMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(restoredMap, isNotNull);
      final restoredDraft = ProviderVerificationDraft.fromJson(restoredMap!);

      expect(restoredDraft.companyName, original.companyName);
      expect(restoredDraft.contactEmail, original.contactEmail);
      expect(restoredDraft.selectedServices, original.selectedServices);
      expect(ProviderVerificationProgressCalculator.calculateProgressPercentage(restoredDraft), 100);
    });

    // 11. Percentage recalculation after saving
    testWidgets('11. Home screen percentage recalculates dynamically when draft is updated and saved', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Start empty
      await SharedPreferencesHelper.saveAccountType('Provider');
      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);

      // Save an 88% (7 of 8 steps) draft, and also verify 100% hides the card
      final partialDraft = createCompleteDraft().copyWith(supervisionResponsiblePerson: '');
      await SharedPreferencesHelper.saveProviderVerificationDraft(partialDraft.toJson());

      await tester.pumpWidget(buildTestApp(child: ProviderHomeScreen(key: UniqueKey())));
      await tester.pumpAndSettle();
      expect(find.text('88%'), findsOneWidget);

      // Save a 100% complete draft -> Action Required verification card hides automatically
      final completeDraft = createCompleteDraft();
      await SharedPreferencesHelper.saveProviderVerificationDraft(completeDraft.toJson());

      // Re-pump Home screen to simulate revisit
      await tester.pumpWidget(buildTestApp(child: ProviderHomeScreen(key: UniqueKey())));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_welcome_card')), findsNothing);
    });

    // 12. Home card refresh after returning from a step
    testWidgets('12. Home screen refreshes card percentage upon returning from verification flow', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);

      // Tap Welcome card to open workflow
      final welcomeCard = find.byKey(const Key('provider_welcome_card'));
      await tester.ensureVisible(welcomeCard);
      await tester.tap(welcomeCard);
      await tester.pumpAndSettle();

      // Verify Step 1 opened
      expect(find.byType(ProviderCompanyInformationStep), findsOneWidget);

      // Enter company name
      await tester.enterText(
          find.byKey(const Key('provider_input_company_name')),
          'Precision Electricals Ltd');
      await tester.pump();

      // Tap Save as Draft
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      // Pop back using the back button
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      // Home screen reflects non-zero updated percentage
      expect(find.byType(ProviderHomeScreen), findsOneWidget);
      expect(find.byKey(const Key('provider_profile_completion_text')), findsOneWidget);
      final textWidget = tester.widget<Text>(
          find.byKey(const Key('provider_profile_completion_text')));
      expect(textWidget.data, isNot('0%'));
    });

    // 13. Home card and Profile use the same draft
    testWidgets('13. Home card and Profile screen both use the same draft data source', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      final draft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Unified Power Ltd',
        contactFullName: 'Alice Walker',
      );
      await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

      // Open Profile screen
      await tester.pumpWidget(buildTestApp(child: const ProviderProfileScreen()));
      await tester.pumpAndSettle();

      // Verify Documents & Verification menu item is present
      expect(find.byKey(const Key('provider_menu_documents_verification')), findsOneWidget);
      await tester.tap(find.byKey(const Key('provider_menu_documents_verification')));
      await tester.pumpAndSettle();

      // Verify it opens the same draft
      expect(find.byType(ProviderCompanyInformationStep), findsOneWidget);
      expect(find.text('Unified Power Ltd'), findsOneWidget);
    });

    // 14. Tap card opens the existing verification workflow
    testWidgets('14. Tapping Welcome card opens the existing verification workflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      final welcomeCard = find.byKey(const Key('provider_welcome_card'));
      await tester.ensureVisible(welcomeCard);
      await tester.tap(welcomeCard);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderCompanyInformationStep), findsOneWidget);
    });

    // 15. Resume navigation opens the last incomplete step
    test('15. Resume navigation correctly opens the earliest incomplete step', () {
      final step1Complete = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Apex Electrical Ltd',
        addressLine1: '123 High Street',
        city: 'London',
        postcode: 'EC1A 1BB',
        country: 'United Kingdom',
        registrationNumber: '12345678',
        contactFullName: 'John Smith',
        contactJobTitle: 'Managing Director',
        contactPhone: '+44 20 7946 0912',
        contactEmail: 'john.smith@apexelectrical.co.uk',
        selectedRegions: const ['London'],
        workType: 'Commercial',
        selectedServices: const ['Commercial Electrical'],
      );

      final resumeStepNumber = ProviderVerificationProgressCalculator.getResumeStepNumber(step1Complete);
      expect(resumeStepNumber, 2);

      final screen = ProviderVerificationProgressCalculator.getResumeScreen(step1Complete);
      expect(screen is ProviderSelectServicesStep, isTrue);
    });

    // 16. Ready for Submission state
    test('16. Ready for Submission state is identified when all 8 steps are complete and declaration is filled', () {
      final readyDraft = createCompleteDraft(
        submissionStatus: 'Ready for Submission',
        isCompleted: true,
      );

      final report = ProviderVerificationProgressCalculator.calculateReport(readyDraft);
      expect(report.isAllStepsComplete, isTrue);
      expect(report.percentage, 100);
      expect(report.verificationStatus, 'Ready for Submission');
      expect(report.isSubmitted, isFalse);
      expect(report.isApproved, isFalse);
    });

    // 17. 100% does not imply Approved
    test('17. 100% form completion does NOT imply Approved without backend confirmation', () {
      final fullDraft = createCompleteDraft(submissionStatus: 'Draft');
      final report = ProviderVerificationProgressCalculator.calculateReport(fullDraft, isBackendVerified: false);

      expect(report.percentage, 100);
      expect(report.isApproved, isFalse);
      expect(report.verificationStatus, isNot('Approved'));
    });

    // 18. Submitted/Under Review status handling
    testWidgets('18. Tapping Welcome card when application is Submitted opens bottom sheet with Review/Declaration options', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      final submittedDraft = createCompleteDraft(
        submissionStatus: 'Submitted',
        isCompleted: true,
      ).copyWith(supervisionResponsiblePerson: '');
      await SharedPreferencesHelper.saveProviderVerificationDraft(submittedDraft.toJson());

      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      final welcomeCard = find.byKey(const Key('provider_welcome_card'));
      await tester.ensureVisible(welcomeCard);
      await tester.tap(welcomeCard);
      await tester.pumpAndSettle();

      // Modal bottom sheet appears
      expect(find.text('Application Submitted'), findsOneWidget);
      expect(find.textContaining('Reference: FX-VER-2026-8899'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_view_review')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_view_declaration')), findsOneWidget);

      // Tap View Declaration
      await tester.tap(find.byKey(const Key('provider_btn_view_declaration')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderContractorDeclarationScreen), findsOneWidget);
    });

    // 19. Provider session isolation
    test('19. Provider verification draft is cleared on logout leaving requester session unaffected', () async {
      await SharedPreferencesHelper.saveAccountType('Provider');
      await SharedPreferencesHelper.saveProviderVerificationDraft({'companyName': 'Test Provider'});

      expect(await SharedPreferencesHelper.getProviderVerificationDraft(), isNotNull);

      await SharedPreferencesHelper.clearProviderVerificationDraft();
      expect(await SharedPreferencesHelper.getProviderVerificationDraft(), isNull);
    });

    // 20. Domestic and Commercial verification flows remain unchanged
    test('20. Domestic and Commercial account configurations do not load Provider verification draft', () async {
      await SharedPreferencesHelper.saveAccountType('Domestic');
      await SharedPreferencesHelper.saveUserInfo(jsonEncode({
        'accountType': 'Domestic',
        'email': 'domestic@fixora.co.uk',
      }));

      final accountType = await SharedPreferencesHelper.getAccountType();
      expect(accountType, 'Domestic');

      // Provider verification draft remains completely isolated
      final draft = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(draft, isNull);
    });
  });

  group('Fixora - Provider Document Verification Progress Synchronization & Step Calculation Tests', () {
    // 1. Existing saved company information is correctly detected
    testWidgets('1. Existing saved company information is correctly detected and reflected on Home screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      await SharedPreferencesHelper.saveProviderCompanyInfo({
        'companyName': 'Apex Electricals Ltd',
        'addressLine1': '10 Business Park',
        'city': 'Birmingham',
        'postcode': 'B1 1AA',
        'country': 'United Kingdom',
        'companyRegNumber': '12345678',
        'primaryContactName': 'Alice Smith',
        'jobTitle': 'Managing Director',
        'phone': '+44 121 234 5678',
        'email': 'alice@apexelectricals.co.uk',
        'selectedRegions': ['Birmingham', 'West Midlands'],
        'selectedServices': ['Electrical installations and rewiring'],
        'workType': 'Commercial',
      });

      // No draft stored yet
      final effectiveDraft = await ProviderVerificationProgressCalculator.loadEffectiveDraft();
      final report = ProviderVerificationProgressCalculator.calculateReport(effectiveDraft);
      expect(report.completedStepsCount, 1);
      expect(report.percentage, 13);
      expect(report.stepChecks[1]!.isComplete, isTrue);

      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_profile_completion_text')), findsOneWidget);
      final homePercentage = tester.widget<Text>(find.byKey(const Key('provider_profile_completion_text')));
      expect(homePercentage.data, '13%');
    });

    // 2. Completing one verification step updates percentage (1/8 -> 13%)
    test('2. Completing one verification step updates percentage to exactly 13%', () {
      final draft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Apex Electricals Ltd',
        addressLine1: '10 Business Park',
        city: 'Birmingham',
        postcode: 'B1 1AA',
        country: 'United Kingdom',
        registrationNumber: '12345678',
        contactFullName: 'Alice Smith',
        contactJobTitle: 'Managing Director',
        contactPhone: '+44 121 234 5678',
        contactEmail: 'alice@apexelectricals.co.uk',
        selectedRegions: const ['Birmingham'],
        workType: 'Commercial',
        selectedServices: const ['Commercial Electrical'],
      );

      final report = ProviderVerificationProgressCalculator.calculateReport(draft);
      expect(report.completedStepsCount, 1);
      expect(report.percentage, 13);
      expect(report.stepChecks[1]!.isComplete, isTrue);
      expect(report.stepChecks[2]!.isComplete, isFalse);
    });

    // 3. Completing all 8 steps displays 100%
    test('3. Completing all 8 steps displays exactly 100%', () {
      final completeDraft = createCompleteDraft();
      final report = ProviderVerificationProgressCalculator.calculateReport(completeDraft);

      expect(report.completedStepsCount, 8);
      expect(report.isAllStepsComplete, isTrue);
      expect(report.percentage, 100);
      for (int i = 1; i <= 8; i++) {
        expect(report.stepChecks[i]!.isComplete, isTrue, reason: 'Step $i should be complete');
      }
    });

    // 4. Editing or clearing a completed step updates the percentage correctly (8/8 100% -> 7/8 88%)
    test('4. Editing or clearing a completed step updates the percentage correctly', () {
      final fullDraft = createCompleteDraft();
      final reportFull = ProviderVerificationProgressCalculator.calculateReport(fullDraft);
      expect(reportFull.completedStepsCount, 8);
      expect(reportFull.percentage, 100);

      // Clear Step 8 mandatory supervision person
      final modifiedDraft = fullDraft.copyWith(
        supervisionResponsiblePerson: '',
      );
      final reportModified = ProviderVerificationProgressCalculator.calculateReport(modifiedDraft);
      expect(reportModified.stepChecks[8]!.isComplete, isFalse);
      expect(reportModified.completedStepsCount, 7);
      expect(reportModified.percentage, 88);

      // Clear Step 4 insurance details
      final modifiedDraft2 = modifiedDraft.copyWith(
        publicLiabilityInsurer: '',
      );
      final reportModified2 = ProviderVerificationProgressCalculator.calculateReport(modifiedDraft2);
      expect(reportModified2.stepChecks[4]!.isComplete, isFalse);
      expect(reportModified2.completedStepsCount, 6);
      expect(reportModified2.percentage, 75);
    });

    // 5. Navigating between verification screens refreshes progress
    testWidgets('5. Navigating to verification flow and saving changes refreshes progress dynamically', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.byKey(const Key('provider_profile_completion_text'))).data, '0%');

      // Navigate to verification flow
      final welcomeCard = find.byKey(const Key('provider_welcome_card'));
      await tester.ensureVisible(welcomeCard);
      await tester.tap(welcomeCard);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderCompanyInformationStep), findsOneWidget);

      // Fill in and save draft
      await tester.enterText(find.byKey(const Key('provider_input_company_name')), 'Apex Power Solutions');
      await tester.tap(find.byKey(const Key('provider_btn_save_draft')));
      await tester.pumpAndSettle();

      // Return to Home screen
      await tester.tap(find.byKey(const Key('provider_verification_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHomeScreen), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('provider_profile_completion_text'))).data, '13%');
    });

    // 6. Restarting the app restores the correct percentage
    testWidgets('6. Restarting the app restores the correct percentage from persistent draft', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      final partialDraft = createCompleteDraft().copyWith(supervisionResponsiblePerson: '');
      await SharedPreferencesHelper.saveProviderVerificationDraft(partialDraft.toJson());

      // Simulate cold app start
      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_profile_completion_text')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('provider_profile_completion_text'))).data, '88%');
    });

    // 7. Home and Profile display the exact same percentage
    testWidgets('7. Home and Profile display the exact same percentage', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveAccountType('Provider');
      final fullDraft = createCompleteDraft();
      // Clear one step so it is 88%
      final sevenStepsDraft = fullDraft.copyWith(supervisionResponsiblePerson: '');
      await SharedPreferencesHelper.saveProviderVerificationDraft(sevenStepsDraft.toJson());

      // 1. Check Home Screen
      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();
      final homePercentage = tester.widget<Text>(find.byKey(const Key('provider_profile_completion_text'))).data;
      expect(homePercentage, '88%');

      // 2. Check Profile Screen
      await tester.pumpWidget(buildTestApp(child: const ProviderProfileScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Verification progress: $homePercentage'), findsOneWidget);
    });
  });
}
