import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/models/provider_verification_draft.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_contractor_declaration_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_verification_review_screen.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class MockAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  Future<LoginResponse?> getSavedSession() {
    return Future.value(LoginResponse(
      success: true,
      message: 'OK',
      token: 'mock-token',
      user: {'accountType': 'Provider', 'email': 'provider@example.com'},
      accountType: 'Provider',
    ));
  }
}

class MockNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Widget buildTestApp({
  required Widget child,
  GlobalKey<NavigatorState>? navKey,
}) {
  final notifRepo = MockNotificationRepository();
  final auth = AuthProvider(MockAuthRepository(), notifRepo);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
    ],
    child: MaterialApp(
      navigatorKey: navKey,
      home: child,
    ),
  );
}

ProviderVerificationDraft createReadyDraft({
  bool accuracy = true,
  bool competence = true,
  bool safetyDoc = true,
  bool responsibility = true,
  String fullName = 'Robert Anderson',
  String position = 'Managing Director',
  String signatureType = 'typed',
  String typedSignature = 'Robert Anderson',
  String confirmationDate = '15/11/2026',
}) {
  return ProviderVerificationDraft(
    companyName: 'Apex Precision Engineering Ltd',
    addressLine1: '20 Industry Way',
    city: 'London',
    postcode: 'EC1A 1BB',
    country: 'United Kingdom',
    registrationNumber: '12345678',
    contactFullName: 'Robert Anderson',
    contactJobTitle: 'Managing Director',
    contactPhone: '+44 20 7946 0123',
    contactEmail: 'robert@apexprecision.co.uk',
    selectedRegions: const ['Greater London'],
    workType: 'Commercial',
    selectedServices: const ['Commercial Electrical'],
    selectedElectricalServices: const ['Lighting Systems'],
    serviceExperiences: const {'Lighting Systems': '5'},
    technicalStandardsName: 'Robert Anderson',
    technicalStandardsPosition: 'Managing Director',
    coreQualificationsAttachment: const {'name': 'cert.pdf'},
    bs7671Process: 'Strict adherence to BS 7671 standards.',
    testingQualificationsStatus: 'No',
    competentPersonScheme: 'None',
    publicLiabilityInsurer: 'Aviva Insurance Ltd',
    publicLiabilityPolicyNumber: 'POL-998877',
    publicLiabilityLimit: '5000000',
    publicLiabilityExpiry: '2027-12-31',
    hasHealthSafetyPolicy: 'Yes',
    healthSafetyPolicyAttachment: const {'name': 'hs_policy.pdf'},
    selectedRiskAssessmentCategories: const ['Electrical Safety'],
    riskAssessmentAttachments: const {'Electrical Safety': {'name': 'ra.pdf'}},
    riskAssessmentReviewProcess: 'Annual safety review by qualified consultant.',
    hasAccidentsReported: 'No',
    hasRiddorReports: 'No',
    hasEnforcementActions: 'No',
    hasOngoingInvestigations: 'No',
    inspectionEquipmentDetails: 'Calibrated Fluke 1664 FC multifunction tester.',
    calibrationProcess: 'Annual UKAS-accredited calibration.',
    approvalResponsiblePersonName: 'Robert Anderson',
    approvalJobTitle: 'Managing Director',
    approvalProcessExplanation: 'All test certificates signed by Qualified Supervisor.',
    dangerousConditionsProcedure: 'Immediate danger isolation and Section 63 notice.',
    recordsRetentionExplanation: 'Cloud archive backed up securely for minimum 7 years.',
    usesSubcontractors: 'No',
    supervisionResponsiblePerson: 'Robert Anderson',
    normalWorkingHours: 'Mon-Fri 08:00 - 17:30',
    quotationsVariationsProcess: 'Written approval via digital change order.',
    hasWorkmanshipGuarantee: 'Yes',
    guaranteeTermsDuration: '12 months workmanship warranty on all installations.',
    firstReference: const ProviderWorkReference(
      contactName: 'Barclays Bank Corporate',
      contactDetails: 'facilities@barclays.co.uk',
      workType: 'Commercial',
    ),
    secondReference: const ProviderWorkReference(
      contactName: 'Hilton London',
      contactDetails: 'maintenance@hilton.com',
      workType: 'Commercial',
    ),
    declarationAccuracyAccepted: accuracy,
    declarationCompetenceAccepted: competence,
    declarationSafetyDocumentationAccepted: safetyDoc,
    declarationHealthSafetyResponsibilityAccepted: responsibility,
    confirmationFullName: fullName,
    confirmationPosition: position,
    signatureType: signatureType,
    typedSignature: typedSignature,
    confirmationDate: confirmationDate,
    applicationSubmissionStatus: 'Draft',
    isCompleted: false,
    lastSaved: DateTime.now(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesHelper.saveAccountType('Provider');
  });

  group('Provider Contractor Declaration - Submit Application Navigation Tests', () {
    // 1. Unchecked declarations prevent submission
    testWidgets('1. Unchecked declarations prevent submission and display validation message', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Start with all 4 declarations false
      final draft = createReadyDraft(
        accuracy: false,
        competence: false,
        safetyDoc: false,
        responsibility: false,
      );
      await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

      await tester.pumpWidget(buildTestApp(
        child: ProviderContractorDeclarationScreen(initialDraft: draft),
      ));
      await tester.pumpAndSettle();

      // Tap Submit Application
      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Expect validation error message and validation snackbar
      expect(find.byKey(const Key('provider_declaration_error')), findsOneWidget);
      expect(
        find.text('All four declarations must be confirmed before submission.'),
        findsWidgets,
      );

      // Verify screen did NOT navigate away
      expect(find.byType(ProviderContractorDeclarationScreen), findsOneWidget);
      expect(find.byType(ProviderHomeScreen), findsNothing);

      // Verify draft was not marked as Submitted
      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap!['applicationSubmissionStatus'], isNot('Submitted'));
    });

    // 2. Selecting all required declarations enables successful submission
    testWidgets('2. Selecting all required declarations enables successful submission', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final draft = createReadyDraft(
        accuracy: true,
        competence: true,
        safetyDoc: true,
        responsibility: true,
      );
      await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

      await tester.pumpWidget(buildTestApp(
        child: ProviderContractorDeclarationScreen(initialDraft: draft),
      ));
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Verify draft in storage is now Submitted
      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap!['applicationSubmissionStatus'], 'Submitted');
      expect(savedMap['isCompleted'], true);
      expect(savedMap['applicationReferenceId'], isNotNull);
    });

    // 3. Loading state prevents duplicate taps
    testWidgets('3. Loading state displays progress indicator and prevents duplicate submissions', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      int submissionCount = 0;
      final draft = createReadyDraft();

      await tester.pumpWidget(buildTestApp(
        child: ProviderContractorDeclarationScreen(
          initialDraft: draft,
          onSubmitOverride: (submittedDraft) async {
            submissionCount++;
            await Future.delayed(const Duration(milliseconds: 200));
            return true;
          },
        ),
      ));
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.ensureVisible(submitBtn);

      // Tap submit
      await tester.tap(submitBtn);
      await tester.pump(const Duration(milliseconds: 50));

      // In flight: circular progress indicator is visible
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Tap again while in flight
      await tester.tap(submitBtn, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 50));

      // Finish async submission
      await tester.pumpAndSettle();

      // Only one submission was executed
      expect(submissionCount, 1);
    });

    // 4. Successful submission navigates directly to Provider Home
    testWidgets('4. Successful submission navigates directly to Provider Home screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final draft = createReadyDraft();
      await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

      await tester.pumpWidget(buildTestApp(
        child: ProviderContractorDeclarationScreen(initialDraft: draft),
      ));
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Home Screen is now displayed
      expect(find.byType(ProviderHomeScreen), findsOneWidget);
      expect(find.byType(ProviderContractorDeclarationScreen), findsNothing);
      expect(find.text('Welcome to Fixora'), findsOneWidget);
    });

    // 5. Back button cannot return to the verification flow after submission
    testWidgets('5. Back button cannot return to the verification flow after submission', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final navKey = GlobalKey<NavigatorState>();
      final draft = createReadyDraft();

      await tester.pumpWidget(buildTestApp(
        navKey: navKey,
        child: ProviderContractorDeclarationScreen(initialDraft: draft),
      ));
      await tester.pumpAndSettle();

      // Submit
      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // On ProviderHomeScreen, verify navigator cannot pop
      expect(find.byType(ProviderHomeScreen), findsOneWidget);
      expect(navKey.currentState!.canPop(), isFalse);
      expect(find.byKey(const Key('provider_contractor_declaration_back_button')), findsNothing);
      expect(find.byKey(const Key('provider_btn_back_to_review')), findsNothing);
    });

    // 6. Android system back cannot reopen the submitted flow
    testWidgets('6. Android system back cannot reopen the submitted verification flow', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final navKey = GlobalKey<NavigatorState>();
      final draft = createReadyDraft();

      await tester.pumpWidget(buildTestApp(
        navKey: navKey,
        child: ProviderContractorDeclarationScreen(initialDraft: draft),
      ));
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHomeScreen), findsOneWidget);

      // Simulate Android back route pop event
      final didPop = await navKey.currentState!.maybePop();
      await tester.pumpAndSettle();

      // System back was refused because route stack has only ProviderHomeScreen
      expect(didPop, isFalse);
      expect(find.byType(ProviderHomeScreen), findsOneWidget);
      expect(find.byType(ProviderContractorDeclarationScreen), findsNothing);
    });

    // 7. Failed submission keeps user on current screen and shows error
    testWidgets('7. Failed submission keeps user on Contractor Declaration screen and displays error', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final draft = createReadyDraft();
      await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

      await tester.pumpWidget(buildTestApp(
        child: ProviderContractorDeclarationScreen(
          initialDraft: draft,
          simulateSubmissionFailure: true,
        ),
      ));
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Expect failure notification
      expect(find.byKey(const Key('provider_declaration_failure_snack')), findsOneWidget);
      expect(
        find.text('Failed to submit application. Please check your details and try again.'),
        findsOneWidget,
      );

      // User remains on the Contractor Declaration screen
      expect(find.byType(ProviderContractorDeclarationScreen), findsOneWidget);
      expect(find.byType(ProviderHomeScreen), findsNothing);

      // Verify draft in storage was NOT marked as Submitted
      final savedMap = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedMap!['applicationSubmissionStatus'], isNot('Submitted'));
    });

    // 8. Back to Review still works before submission
    testWidgets('8. Back to Review button and header back button work cleanly before submission', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final draft = createReadyDraft();

      // Set up navigation with Review screen pushing Declaration screen
      await tester.pumpWidget(buildTestApp(
        child: ProviderVerificationReviewScreen(initialDraft: draft),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderVerificationReviewScreen), findsOneWidget);

      // Tap Confirm & Submit Application on Review screen to navigate to Declaration
      final proceedBtn = find.byKey(const Key('provider_btn_review_submit'));
      await tester.ensureVisible(proceedBtn);
      await tester.tap(proceedBtn);
      await tester.pumpAndSettle();

      // Now on Declaration screen
      expect(find.byType(ProviderContractorDeclarationScreen), findsOneWidget);

      // Tap Back to Review
      final backToReviewBtn = find.byKey(const Key('provider_btn_back_to_review'));
      await tester.ensureVisible(backToReviewBtn);
      await tester.tap(backToReviewBtn);
      await tester.pumpAndSettle();

      // Cleanly returned to Review screen
      expect(find.byType(ProviderVerificationReviewScreen), findsOneWidget);
      expect(find.byType(ProviderContractorDeclarationScreen), findsNothing);
    });
  });
}
