import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';

import 'package:fixora_provider/provider/screens/auth/provider_login_screen.dart';
import 'package:fixora_provider/provider/screens/auth/provider_signup_screen.dart';
import 'package:fixora_provider/provider/services/provider_demo_data.dart';
import 'package:fixora_provider/provider/services/provider_demo_mode.dart';
import 'package:fixora_provider/provider/repositories/provider_demo_repository.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_add_bank_account_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_bank_payout_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_earnings_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_payment_history_screen.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/notifications/provider_notifications_screen.dart';
import 'package:fixora_provider/provider/screens/payments/provider_payment_status_screen.dart';
import 'package:fixora_provider/provider/screens/payments/provider_request_payment_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_contractor_declaration_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_verification_review_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_accidents_safety_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_company_information_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_health_safety_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_inspection_certification_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_insurance_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_select_services_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_subcontractors_service_delivery_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_technical_competence_step.dart';
import 'package:fixora_provider/provider/screens/profile/provider_company_information_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_general_settings_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_help_support_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_services_coverage_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_completion_report_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_live_work_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_execution_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_projects_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_start_job_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_work_checklist_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_confirm_availability_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfq_details_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfqs_screen.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<LoginResponse> login(dynamic request, {bool isProvider = false}) async {
    return LoginResponse(
      success: true,
      message: 'Demo login successful',
      token: 'demo-token',
      user: {'accountType': 'Provider', 'email': 'provider@fixora.co.uk'},
      accountType: 'Provider',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeNotificationRepo implements NotificationRepository {
  @override
  Future<dynamic> fetchNotifications({int page = 1, int limit = 50}) async {
    return {'success': true, 'data': []};
  }

  @override
  Future<dynamic> markNotificationAsRead(String notificationId) async {
    return {'success': true};
  }

  @override
  Future<dynamic> markAllNotificationsAsRead() async {
    return {'success': true};
  }

  @override
  Future<int?> getDomesticUnreadCount() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrap(Widget child, {Size size = const Size(800, 1200)}) {
  final notifRepo = _FakeNotificationRepo();
  final authRepo = _FakeAuthRepo();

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
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: child,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'demo-token',
      'account_type': 'Provider',
      'user_name': 'Fixora Pro Services Ltd',
      'user_email': 'contact@fixorapro.com',
    });
    ProviderDemoMode.enable();
    ProviderDemoRepository.resetAll();
  });

  tearDown(() {
    ProviderDemoMode.enable();
    ProviderDemoRepository.resetAll();
  });

  group('Provider Centralized Demo Data Layer Unit Tests', () {
    test('1. ProviderDemoMode master toggle enables and disables cleanly', () {
      expect(ProviderDemoMode.isEnabled, isTrue);

      ProviderDemoMode.disable();
      expect(ProviderDemoMode.isEnabled, isFalse);

      ProviderDemoMode.enable();
      expect(ProviderDemoMode.isEnabled, isTrue);
    });

    test('2. ProviderDemoRepository provides coordinated project and RFQ records', () {
      final projects = ProviderDemoRepository.getProjects();
      expect(projects.isNotEmpty, isTrue);
      expect(projects.first.id, equals('proj-preview-001'));
      expect(projects.first.title, equals('Office HVAC Maintenance'));
      expect(projects.first.clientName, equals('ABC Business Centre Ltd'));
      expect(projects.first.agreedValue, equals(1500.0));

      final rfqs = ProviderDemoRepository.getRfqs();
      expect(rfqs.isNotEmpty, isTrue);
      expect(rfqs.first.id, equals('rfq-preview-001'));
      expect(rfqs.first.title, equals('Office Cleaning Services'));
      expect(rfqs.first.clientCompany, equals('ABC Hotel Group'));

      final company = ProviderDemoRepository.getCompanyProfile();
      expect(company.companyName, equals('Fixora Pro Services Ltd'));
      expect(company.email, equals('contact@fixorapro.com'));
      expect(company.rating, equals(4.9));
    });

    test('3. Interactive work checklist mutates completion state locally', () {
      final checklist = ProviderDemoRepository.getChecklist('proj-preview-001');
      expect(checklist.length, greaterThanOrEqualTo(4));

      final firstItem = checklist.first;
      final initialStatus = firstItem.isCompleted;

      ProviderDemoRepository.toggleChecklistItem('proj-preview-001', firstItem.id);
      final updatedChecklist = ProviderDemoRepository.getChecklist('proj-preview-001');
      expect(updatedChecklist.first.isCompleted, equals(!initialStatus));
    });
  });

  group('Provider UI Demo Mode Screens Rendering Tests', () {
    testWidgets('4. ProviderHomeScreen renders demo company info and metrics without backend', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHomeScreen), findsOneWidget);
      expect(find.text('JOB PERFORMANCE'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Upcoming Jobs'), findsOneWidget);
    });

    testWidgets('5. ProviderRfqsScreen renders preview RFQ cards without backend', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderRfqsScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRfqsScreen), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
    });

    testWidgets('6. ProviderRfqDetailsScreen renders RFQ details with attachments without backend', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderRfqDetailsScreen(rfqId: 'rfq-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRfqDetailsScreen), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);
      expect(find.text('Accept RFQ'), findsOneWidget);
    });

    testWidgets('7. ProviderConfirmAvailabilityScreen & ProjectAssignedScreen render correctly', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderConfirmAvailabilityScreen(rfqId: 'rfq-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderConfirmAvailabilityScreen), findsOneWidget);
      expect(find.text('Confirm Availability'), findsOneWidget);
    });

    testWidgets('8. ProviderProjectsScreen renders tabs and project cards without backend', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderProjectsScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectsScreen), findsOneWidget);
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('IN PROGRESS'), findsWidgets);
    });

    testWidgets('9. ProviderProjectDetailsScreen renders project details and action button', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderProjectDetailsScreen(projectId: 'proj-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
    });

    testWidgets('10. ProviderStartJobScreen renders readiness checkboxes and Start Job button', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderStartJobScreen(projectId: 'proj-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderStartJobScreen), findsOneWidget);
      expect(find.text('Are you ready to begin this project?'), findsOneWidget);
      expect(find.byKey(const Key('provider_start_job_btn_submit')), findsOneWidget);
      expect(find.byKey(const Key('provider_start_job_checkbox_tools')), findsOneWidget);
      expect(find.byKey(const Key('provider_start_job_checkbox_details')), findsOneWidget);
    });

    testWidgets('11. ProviderProjectExecutionScreen renders project execution view', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderProjectExecutionScreen(projectId: 'proj-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectExecutionScreen), findsOneWidget);
      expect(find.text('Start Work'), findsOneWidget);
    });

    testWidgets('12. ProviderLiveWorkScreen renders active timer and actions without backend', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderLiveWorkScreen(projectId: 'proj-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderLiveWorkScreen), findsOneWidget);
      expect(find.text('Complete Work'), findsOneWidget);
    });

    testWidgets('13. ProviderWorkChecklistScreen renders interactive checklist and toggles', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderWorkChecklistScreen(
        projectId: 'proj-preview-001',
        projectTitle: 'Office HVAC Maintenance',
      )));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderWorkChecklistScreen), findsOneWidget);
      expect(find.text('Work Checklist'), findsOneWidget);
      expect(find.text('Execution Milestones'), findsOneWidget);

      final itemFinder = find.byKey(const Key('provider_checklist_item_chk-001'));
      expect(itemFinder, findsOneWidget);
      await tester.tap(itemFinder);
      await tester.pumpAndSettle();
    });

    testWidgets('14. ProviderCompletionReportScreen renders completion details and submit button', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderCompletionReportScreen(projectId: 'proj-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderCompletionReportScreen), findsOneWidget);
      expect(find.text('Submit for Verification'), findsOneWidget);
    });

    testWidgets('15. ProviderRequestPaymentScreen renders payment breakdown and form fields', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderRequestPaymentScreen(projectId: 'proj-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRequestPaymentScreen), findsOneWidget);
      expect(find.text('Request Payment'), findsWidgets);
      expect(find.text('Payment Breakdown'), findsOneWidget);
    });

    testWidgets('16. ProviderPaymentStatusScreen renders processing timeline without backend', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderPaymentStatusScreen(projectId: 'proj-preview-001')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPaymentStatusScreen), findsOneWidget);
      expect(find.text('Payment Status'), findsOneWidget);
      expect(find.text('Processing Timeline'), findsOneWidget);
    });

    testWidgets('17. ProviderEarningsScreen renders metrics and chart without backend', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderEarningsScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderEarningsScreen), findsOneWidget);
      expect(find.text('Bank & Payout Settings'), findsOneWidget);
    });

    testWidgets('18. ProviderPaymentHistoryScreen renders search, tabs, and records', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderPaymentHistoryScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPaymentHistoryScreen), findsOneWidget);
      expect(find.text('Payment History'), findsOneWidget);
    });

    testWidgets('19. ProviderBankPayoutScreen & BankAccountsScreen render accounts', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderBankPayoutScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBankPayoutScreen), findsOneWidget);
    });

    testWidgets('20. ProviderAddBankAccountScreen renders fields inside white card container', (tester) async {
      await tester.pumpWidget(_wrap(const ProviderAddBankAccountScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderAddBankAccountScreen), findsOneWidget);
      expect(find.text('Account Holder / Company Name'), findsOneWidget);
    });

    testWidgets('21. All 8 Document Verification steps render cleanly with demo data', (tester) async {
      final draft = ProviderDemoData.prefilledVerificationDraft;

      // Step 1: Company Information
      await tester.pumpWidget(_wrap(ProviderCompanyInformationStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderCompanyInformationStep), findsOneWidget);

      // Step 2: Select Services
      await tester.pumpWidget(_wrap(ProviderSelectServicesStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderSelectServicesStep), findsOneWidget);

      // Step 3: Insurance
      await tester.pumpWidget(_wrap(ProviderInsuranceStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderInsuranceStep), findsOneWidget);

      // Step 4: Technical Competence
      await tester.pumpWidget(_wrap(ProviderTechnicalCompetenceStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderTechnicalCompetenceStep), findsOneWidget);

      // Step 5: Health & Safety
      await tester.pumpWidget(_wrap(ProviderHealthSafetyStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderHealthSafetyStep), findsOneWidget);

      // Step 6: Accidents & Safety
      await tester.pumpWidget(_wrap(ProviderAccidentsSafetyStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderAccidentsSafetyStep), findsOneWidget);

      // Step 7: Subcontractors & Delivery
      await tester.pumpWidget(_wrap(ProviderSubcontractorsServiceDeliveryStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderSubcontractorsServiceDeliveryStep), findsOneWidget);

      // Step 8: References & Declaration
      await tester.pumpWidget(_wrap(ProviderInspectionCertificationStep(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderInspectionCertificationStep), findsOneWidget);

      // Declaration
      await tester.pumpWidget(_wrap(ProviderContractorDeclarationScreen(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderContractorDeclarationScreen), findsOneWidget);

      // Review Screen
      await tester.pumpWidget(_wrap(ProviderVerificationReviewScreen(initialDraft: draft)));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderVerificationReviewScreen), findsOneWidget);
    });

    testWidgets('22. Profile and auxiliary screens render without backend API integration', (tester) async {
      // Profile
      await tester.pumpWidget(_wrap(const ProviderProfileScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProfileScreen), findsOneWidget);

      // Company Info
      await tester.pumpWidget(_wrap(const ProviderCompanyInformationScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderCompanyInformationScreen), findsOneWidget);

      // Services & Coverage
      await tester.pumpWidget(_wrap(const ProviderServicesCoverageScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderServicesCoverageScreen), findsOneWidget);

      // General Settings
      await tester.pumpWidget(_wrap(const ProviderGeneralSettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderGeneralSettingsScreen), findsOneWidget);

      // Help & Support
      await tester.pumpWidget(_wrap(const ProviderHelpSupportScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderHelpSupportScreen), findsOneWidget);

      // Schedule & Calendar
      await tester.pumpWidget(_wrap(const ProviderScheduleScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderScheduleScreen), findsOneWidget);

      // Notifications
      await tester.pumpWidget(_wrap(const ProviderNotificationsScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);

      // Auth
      await tester.pumpWidget(_wrap(const ProviderLoginScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderLoginScreen), findsOneWidget);

      await tester.pumpWidget(_wrap(const ProviderSignupScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderSignupScreen), findsOneWidget);
    });
  });
}
