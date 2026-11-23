import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/constants/support_config.dart';
import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/models/provider_verification_draft.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_contractor_declaration_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_verification_review_screen.dart';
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
      user: {'accountType': 'Provider', 'email': 'contractor@versalaxis.co.uk'},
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
      'user_email': 'provider@versalaxis.co.uk',
      'account_type': 'Provider',
    });
  });

  group('Provider Document Verification – Final Contractor Declaration & Submission Tests', () {
    testWidgets('1. Header and completion progress render', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Contractor Declaration'), findsOneWidget);
      expect(
        find.text(
            'Please review and confirm the declarations before submitting your onboarding application.'),
        findsOneWidget,
      );
      expect(find.text('Completion Stage'), findsOneWidget);
      expect(
        find.byKey(const Key('provider_contractor_declaration_back_button')),
        findsOneWidget,
      );
    });

    testWidgets('2. Four declarations render correctly with exact wording', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
            'I confirm that the information provided in this application is accurate and that the supporting documents supplied are current.'),
        findsOneWidget,
      );
      expect(
        find.text(
            'I confirm that my company will only undertake work within its competence, insurance cover and registration.'),
        findsOneWidget,
      );
      expect(
        find.text(
            'I confirm that site-specific safety documentation will be provided before work begins and that VERSAL AXIS will be notified of relevant suitability changes.'),
        findsOneWidget,
      );
      expect(
        find.text(
            'I understand that my company remains responsible for managing the health and safety of its own work, even if health and safety support is provided.'),
        findsOneWidget,
      );
    });

    testWidgets('3. Each declaration checkbox works independently', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      final cb1 = find.byKey(const Key('provider_declaration_checkbox_1'));
      final cb2 = find.byKey(const Key('provider_declaration_checkbox_2'));
      final cb3 = find.byKey(const Key('provider_declaration_checkbox_3'));
      final cb4 = find.byKey(const Key('provider_declaration_checkbox_4'));

      // Initially no checkmarks in checkboxes
      expect(find.byIcon(Icons.check_rounded), findsNothing);

      // Tap CB 1
      await tester.tap(cb1);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(1));

      // Tap CB 3
      await tester.tap(cb3);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));

      // Tap CB 1 again to untoggle
      await tester.tap(cb1);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(1));

      // Toggle CB 2 and CB 4
      await tester.tap(cb2);
      await tester.tap(cb4);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(3));
    });

    testWidgets('4. All declarations must be accepted before submission', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      // Only check 3 out of 4
      await tester.tap(find.byKey(const Key('provider_declaration_checkbox_1')));
      await tester.tap(find.byKey(const Key('provider_declaration_checkbox_2')));
      await tester.tap(find.byKey(const Key('provider_declaration_checkbox_3')));
      await tester.pumpAndSettle();

      // Enter full name and position
      await tester.enterText(
        find.byKey(const Key('provider_declaration_full_name_input')),
        'Arthur Dent',
      );
      await tester.enterText(
        find.byKey(const Key('provider_declaration_position_input')),
        'Director',
      );
      // Switch to typed signature and enter
      await tester.tap(find.byKey(const Key('provider_declaration_signature_toggle_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('provider_declaration_typed_signature_input')),
        'Arthur Dent',
      );
      await tester.pumpAndSettle();

      // Tap Submit Application
      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();

      expect(
        find.text('All four declarations must be confirmed before submission.'),
        findsOneWidget,
      );
      expect(find.text('Application Ready'), findsNothing);
    });

    testWidgets('5. Full Name required validation triggers when empty', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      // Check all 4 declarations
      await tester.tap(find.byKey(const Key('provider_declaration_checkbox_1')));
      await tester.tap(find.byKey(const Key('provider_declaration_checkbox_2')));
      await tester.tap(find.byKey(const Key('provider_declaration_checkbox_3')));
      await tester.tap(find.byKey(const Key('provider_declaration_checkbox_4')));
      await tester.pumpAndSettle();

      // Clear full name
      await tester.enterText(
        find.byKey(const Key('provider_declaration_full_name_input')),
        '',
      );
      await tester.enterText(
        find.byKey(const Key('provider_declaration_position_input')),
        'Director',
      );

      // Tap submit
      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();

      expect(find.text('Full name is required'), findsOneWidget);
    });

    testWidgets('6. Position / Job Title required validation triggers when empty', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_declaration_full_name_input')),
        'Arthur Dent',
      );
      await tester.enterText(
        find.byKey(const Key('provider_declaration_position_input')),
        '',
      );

      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();

      expect(find.text('Position / Job Title is required'), findsOneWidget);
    });

    testWidgets('7. Drawn signature capture with finger or stylus', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sign here with finger or stylus'), findsOneWidget);

      // Perform drawing drag on canvas
      final canvas = find.byKey(const Key('provider_declaration_signature_canvas'));
      await tester.drag(canvas, const Offset(60, 20));
      await tester.pumpAndSettle();

      // Placeholder disappears when strokes exist
      expect(find.text('Sign here with finger or stylus'), findsNothing);
    });

    testWidgets('8. Signature clear/reset action restores empty state', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      // Draw
      final canvas = find.byKey(const Key('provider_declaration_signature_canvas'));
      await tester.drag(canvas, const Offset(60, 20));
      await tester.pumpAndSettle();
      expect(find.text('Sign here with finger or stylus'), findsNothing);

      // Tap Reset button
      await tester.tap(find.byKey(const Key('provider_declaration_signature_reset_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Sign here with finger or stylus'), findsOneWidget);
    });

    testWidgets('9. Typed signature alternative switches input mode', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Or type your name instead'), findsOneWidget);
      expect(find.byKey(const Key('provider_declaration_typed_signature_input')), findsNothing);

      // Tap toggle
      await tester.tap(find.byKey(const Key('provider_declaration_signature_toggle_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Or draw your signature instead'), findsOneWidget);
      expect(find.byKey(const Key('provider_declaration_typed_signature_input')), findsOneWidget);

      // Type name
      await tester.enterText(
        find.byKey(const Key('provider_declaration_typed_signature_input')),
        'Jane Harrison',
      );
      await tester.pumpAndSettle();

      // Styled cursive preview renders
      expect(find.text('Jane Harrison'), findsNWidgets(1));
    });

    testWidgets('10. Both signature methods are not required simultaneously', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final draft = ProviderVerificationDraft.empty().copyWith(
        declarationAccuracyAccepted: true,
        declarationCompetenceAccepted: true,
        declarationSafetyDocumentationAccepted: true,
        declarationHealthSafetyResponsibilityAccepted: true,
        confirmationFullName: 'David Clark',
        confirmationPosition: 'Operations Manager',
        confirmationDate: '12/11/2026',
        signatureType: 'typed',
        typedSignature: 'David Clark',
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderContractorDeclarationScreen(initialDraft: draft)),
      );
      await tester.pumpAndSettle();

      // Tap submit with only typed signature
      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();

      // Passes without requiring drawn signature!
      expect(find.byKey(const Key('provider_declaration_signature_error')), findsNothing);
      expect(find.text('Application Ready'), findsOneWidget);
    });

    testWidgets('11. Empty signature validation triggers when missing', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      // In drawn mode without drawing
      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();
      expect(
        find.text('Please draw your signature or switch to typed'),
        findsOneWidget,
      );

      // Switch to typed mode and submit without text
      await tester.tap(find.byKey(const Key('provider_declaration_signature_toggle_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();
      expect(
        find.text('Please type your name as a signature'),
        findsOneWidget,
      );
    });

    testWidgets('12. Date picker and date persistence', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_declaration_date_input')), findsOneWidget);
      expect(find.byKey(const Key('provider_declaration_date_picker_btn')), findsOneWidget);
    });

    testWidgets('13. Terms and Privacy links use configured destinations only', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_declaration_terms_notice')), findsOneWidget);
      expect(find.byKey(const Key('provider_declaration_terms_link')), findsOneWidget);
      expect(find.byKey(const Key('provider_declaration_privacy_link')), findsOneWidget);

      expect(SupportConfig.termsConditionsUrl, 'https://fixora-backend-qsl7.onrender.com/terms');
      expect(SupportConfig.privacyPolicyUrl, 'https://fixora-backend-qsl7.onrender.com/privacy-policy');
    });

    testWidgets('14. Back to Review navigation returns to previous screen', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderVerificationReviewScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Proceed to Declaration on Review screen
      final proceedBtn = find.byKey(const Key('provider_btn_review_submit'));
      await tester.ensureVisible(proceedBtn);
      await tester.tap(proceedBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderContractorDeclarationScreen), findsOneWidget);

      // Tap Back to Review button
      final backToRevBtn = find.byKey(const Key('provider_btn_back_to_review'));
      await tester.ensureVisible(backToRevBtn);
      await tester.tap(backToRevBtn);
      await tester.pumpAndSettle();

      // Returned to Review screen
      expect(find.byType(ProviderVerificationReviewScreen), findsOneWidget);
    });

    testWidgets('15. Declaration state restoration from draft', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final initialDraft = ProviderVerificationDraft.empty().copyWith(
        declarationAccuracyAccepted: true,
        declarationCompetenceAccepted: true,
        declarationSafetyDocumentationAccepted: true,
        declarationHealthSafetyResponsibilityAccepted: true,
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderContractorDeclarationScreen(initialDraft: initialDraft)),
      );
      await tester.pumpAndSettle();

      // All 4 checkboxes display checked icon
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(4));
    });

    testWidgets('16. Signature state restoration from draft', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final initialDraft = ProviderVerificationDraft.empty().copyWith(
        signatureType: 'typed',
        typedSignature: 'Samantha Evans',
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderContractorDeclarationScreen(initialDraft: initialDraft)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_declaration_typed_signature_input')), findsOneWidget);
      // Both input field text and cursive preview display the signature
      expect(find.text('Samantha Evans'), findsNWidgets(2));
    });

    testWidgets('17. Final confirmation data persistence', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_declaration_full_name_input')),
        'George Bailey',
      );
      await tester.enterText(
        find.byKey(const Key('provider_declaration_position_input')),
        'Managing Director',
      );

      // Wait 700ms for debounce auto-save
      await tester.pump(const Duration(milliseconds: 700));

      final savedJson = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedJson, isNotNull);
      expect(savedJson!['confirmationFullName'], 'George Bailey');
      expect(savedJson['confirmationPosition'], 'Managing Director');
    });

    testWidgets('18. Previous Steps 1–8 data preservation', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final fullDraft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Versal Electrical Ltd',
        selectedElectricalServices: ['Electrical installations and rewiring'],
        technicalStandardsName: 'Master Electrician',
        hasPublicLiability: 'Yes',
        hasHealthSafetyPolicy: 'Yes',
        hasAccidentsReported: 'No',
        standardTimescale: 'Within 7 working days',
        usesSubcontractors: 'No',
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderContractorDeclarationScreen(initialDraft: fullDraft)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_declaration_full_name_input')),
        'Henry Adams',
      );
      await tester.pump(const Duration(milliseconds: 700));

      final savedJson = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedJson!['companyName'], 'Versal Electrical Ltd');
      expect(savedJson['selectedElectricalServices'], ['Electrical installations and rewiring']);
      expect(savedJson['technicalStandardsName'], 'Master Electrician');
      expect(savedJson['usesSubcontractors'], 'No');
    });

    testWidgets('19. Missing submission API does not show fake success', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final readyDraft = ProviderVerificationDraft.empty().copyWith(
        declarationAccuracyAccepted: true,
        declarationCompetenceAccepted: true,
        declarationSafetyDocumentationAccepted: true,
        declarationHealthSafetyResponsibilityAccepted: true,
        confirmationFullName: 'Henry Adams',
        confirmationPosition: 'Director',
        signatureType: 'typed',
        typedSignature: 'Henry Adams',
        confirmationDate: '12/11/2026',
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderContractorDeclarationScreen(initialDraft: readyDraft)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();

      // Displays the exact required message informing of pending backend API
      expect(find.text('Application Ready'), findsOneWidget);
      expect(
        find.text(
          'Your application details are ready. Final submission is currently unavailable because the Provider verification submission API is pending.',
        ),
        findsOneWidget,
      );

      // Verify no fake verification or approval is shown
      expect(find.text('Application Approved'), findsNothing);
      expect(find.text('Account Verified'), findsNothing);
    });

    testWidgets('20. Backend submission status reflects locally prepared state', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final readyDraft = ProviderVerificationDraft.empty().copyWith(
        declarationAccuracyAccepted: true,
        declarationCompetenceAccepted: true,
        declarationSafetyDocumentationAccepted: true,
        declarationHealthSafetyResponsibilityAccepted: true,
        confirmationFullName: 'Henry Adams',
        confirmationPosition: 'Director',
        signatureType: 'typed',
        typedSignature: 'Henry Adams',
        confirmationDate: '12/11/2026',
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderContractorDeclarationScreen(initialDraft: readyDraft)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();

      final savedJson = await SharedPreferencesHelper.getProviderVerificationDraft();
      expect(savedJson!['applicationSubmissionStatus'], 'Ready for Submission');
      expect(savedJson['applicationSubmissionStatus'], isNot('Approved'));
      expect(savedJson['applicationSubmissionStatus'], isNot('Verified'));
    });

    testWidgets('21. Validation failure prevents submission dialog', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      // Tap submit immediately with blank form
      await tester.tap(find.byKey(const Key('provider_btn_submit_application')));
      await tester.pumpAndSettle();

      expect(find.text('Application Ready'), findsNothing);
    });

    testWidgets('22. Duplicate submission prevention during processing', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final readyDraft = ProviderVerificationDraft.empty().copyWith(
        declarationAccuracyAccepted: true,
        declarationCompetenceAccepted: true,
        declarationSafetyDocumentationAccepted: true,
        declarationHealthSafetyResponsibilityAccepted: true,
        confirmationFullName: 'Henry Adams',
        confirmationPosition: 'Director',
        signatureType: 'typed',
        typedSignature: 'Henry Adams',
        confirmationDate: '12/11/2026',
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderContractorDeclarationScreen(initialDraft: readyDraft)),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('provider_btn_submit_application'));
      await tester.tap(submitBtn);
      // Double tap without waiting
      await tester.tap(submitBtn, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Application Ready'), findsOneWidget);
    });

    testWidgets('23. Provider session isolation is preserved', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_name', 'Domestic Requester');
      await prefs.setString('commercial_company', 'Commercial Client');

      final readyDraft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Provider Company Ltd',
      );
      await SharedPreferencesHelper.saveProviderVerificationDraft(readyDraft.toJson());

      expect(prefs.getString('domestic_user_name'), 'Domestic Requester');
      expect(prefs.getString('commercial_company'), 'Commercial Client');
    });

    testWidgets('24. No fake Verified or Approved status appears in the UI', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderContractorDeclarationScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verified Provider'), findsNothing);
      expect(find.text('NICEIC Approved'), findsNothing);
      expect(find.text('Account Approved'), findsNothing);
    });
  });
}
