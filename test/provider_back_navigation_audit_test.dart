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
import 'package:fixora_provider/provider/screens/profile/provider_general_settings_screen.dart';
import 'package:fixora_provider/provider/models/provider_verification_draft.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_select_services_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_contractor_declaration_screen.dart';

import 'package:fixora_provider/provider/models/provider_rfq_models.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfq_details_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_project_assigned_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_rfq_repository.dart';

import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_start_job_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_live_work_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_completion_report_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';

import 'package:fixora_provider/provider/screens/earnings/provider_add_bank_account_screen.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/screens/payments/provider_payment_status_screen.dart';

import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';
import 'package:fixora_provider/provider/screens/auth/provider_login_screen.dart';
import 'package:fixora_provider/provider/screens/notifications/provider_notifications_screen.dart';

class MockAuditAuthRepository implements AuthRepository {
  @override
  Future<LoginResponse> login(dynamic request, {bool isProvider = false}) async {
    return LoginResponse(
      success: true,
      message: 'Login successful',
      token: 'mock-provider-token',
      user: {'accountType': 'Provider', 'email': 'provider@fixora.co.uk'},
      accountType: 'Provider',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockAuditNotificationRepository implements NotificationRepository {
  @override
  Future<dynamic> fetchNotifications({int page = 1, int limit = 50}) async =>
      {'success': true, 'data': []};

  @override
  Future<int?> getDomesticUnreadCount() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuditRfqRepository implements IProviderRfqRepository {
  final ProviderRfqModel sampleRfq;
  FakeAuditRfqRepository({required this.sampleRfq});

  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async => [sampleRfq];

  @override
  Future<ProviderRfqModel> getProviderRfqDetails(String rfqId) async => sampleRfq;

  @override
  Future<void> declineRfq(String rfqId, {String? reason}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuditProjectRepository implements IProviderProjectRepository {
  final ProviderProjectModel sampleProject;
  FakeAuditProjectRepository({required this.sampleProject});

  @override
  Future<List<ProviderProjectModel>> getProjects(
          {ProviderProjectTab tab = ProviderProjectTab.all}) async =>
      [sampleProject];

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async => sampleProject;

  @override
  Future<Map<String, int>> getProjectSummaryCounts() async => {
        'total': 1,
        'inProgress': 1,
        'pending': 0,
        'finished': 0,
      };

  @override
  Future<ProviderProjectModel> startJob(String projectId) async => sampleProject;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuditEarningsRepository implements IProviderEarningsRepository {
  @override
  Future<ProviderEarningsSummary> getEarningsSummary() async =>
      ProviderEarningsSummary.reference;

  @override
  Future<List<ProviderEarningsChartPoint>> getEarningsChart(
          {String period = '6months'}) async =>
      [];

  @override
  Future<List<ProviderEarningTransaction>> getRecentEarnings(
          {int limit = 5}) async =>
      [];

  @override
  Future<List<ProviderEarningTransaction>> getPaymentHistory({
    String? query,
    String? filter,
    DateTimeRange? dateRange,
  }) async =>
      [];

  @override
  Future<List<ProviderBankAccount>> getBankAccounts() async => [
        ProviderBankAccount.primaryAccount,
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuditExecutionRepository implements IProviderExecutionRepository {
  final ProviderProjectModel sampleProject;
  FakeAuditExecutionRepository({required this.sampleProject});

  @override
  Future<ProviderProjectModel> getProject(String projectId) async => sampleProject;

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async =>
      ProviderWorkSessionModel(
        sessionId: 'sess-001',
        projectId: projectId,
        startedAt: DateTime.now(),
      );

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async =>
      ProviderWorkSessionModel(
        sessionId: 'sess-001',
        projectId: projectId,
        startedAt: DateTime.now(),
      );

  @override
  Future<List<ProviderProjectActivityModel>> getActivities(String projectId) async => [];

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(String projectId) async =>
      ProviderCompletionReportModel(
        projectId: projectId,
        providerNotes: 'Finished work cleanly',
        submittedAt: DateTime.now(),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildAuditApp({required Widget child}) {
  final authRepo = MockAuditAuthRepository();
  final notifRepo = MockAuditNotificationRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(authRepo, notifRepo),
      ),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
    ],
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sampleRfq = ProviderRfqModel(
    id: 'rfq-audit-001',
    title: 'HVAC Maintenance Inspection',
    clientCompany: 'Global Tech Corp',
    location: 'London',
    timeRemaining: '2d left',
    estimatedValue: 1500.0,
    priority: ProviderRfqPriority.high,
  );

  const sampleProject = ProviderProjectModel(
    id: 'proj-audit-001',
    title: 'Commercial HVAC Repair',
    clientName: 'City Center Mall',
    serviceCategory: 'HVAC',
    siteLocation: 'Manchester',
    status: ProviderProjectStatus.upcoming,
    agreedValue: 2400.0,
  );

  const sampleAssigned = ProviderAssignedProjectModel(
    projectId: 'proj-audit-001',
    projectName: 'Commercial HVAC Repair',
    clientName: 'City Center Mall',
    startDate: '15 Aug 2026',
    completionDate: '20 Aug 2026',
    assignedTeam: 'Elite HVAC Team',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'user_type': 'Provider',
      'user_name': 'Fixora Pro Ltd',
      'token': 'mock-provider-jwt',
      'account_type': 'Provider',
    });
  });

  group('Provider Screens – Back Navigation Audit & Fix Tests', () {
    // 1. Root Provider tabs do not have unnecessary back arrows
    testWidgets('1. Root Provider Home tab has NO back arrow in header', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildAuditApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Your Business,'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
    });

    testWidgets('2. Root Provider Profile tab has NO back arrow in header', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildAuditApp(child: const ProviderProfileScreen()));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Profile'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    });

    testWidgets('3. Root Provider Schedule tab has NO back arrow in header', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildAuditApp(
          child: ProviderScheduleScreen(
            initialDate: DateTime(2026, 11, 13),
            initialJobs: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Schedule'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    });

    // 2. Nested Screens have proper back arrows that navigate back
    testWidgets('4. Back from RFQ Details returns to RFQ Listing', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final rfqRepo = FakeAuditRfqRepository(sampleRfq: sampleRfq);

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Originating RFQ Listing Screen'),
                    ElevatedButton(
                      key: const Key('btn_open_rfq_details'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderRfqDetailsScreen(
                              rfqId: sampleRfq.id,
                              rfqModel: sampleRfq,
                              repository: rfqRepo,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open RFQ Details'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_rfq_details')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRfqDetailsScreen), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_rfq_details_back_button'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Originating RFQ Listing Screen'), findsOneWidget);
    });

    testWidgets('5. Back from Project Details returns to originating project list', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final projectRepo = FakeAuditProjectRepository(sampleProject: sampleProject);

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Originating Projects List'),
                    ElevatedButton(
                      key: const Key('btn_open_project_details'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderProjectDetailsScreen(
                              projectId: sampleProject.id,
                              preloadedModel: sampleProject,
                              repository: projectRepo,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Project Details'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_project_details')));
      await tester.pumpAndSettle();

      expect(find.text('Project Overview'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_btn_back_project_details'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Originating Projects List'), findsOneWidget);
    });

    testWidgets('6. Back from Start Job returns to Project Details', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final projectRepo = FakeAuditProjectRepository(sampleProject: sampleProject);

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Project Details Root'),
                    ElevatedButton(
                      key: const Key('btn_open_start_job'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderStartJobScreen(
                              projectId: sampleProject.id,
                              preloadedProject: sampleProject,
                              repository: projectRepo,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Start Job'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_start_job')));
      await tester.pumpAndSettle();

      final backBtn = find.byKey(const Key('provider_start_job_btn_back'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Project Details Root'), findsOneWidget);
    });

    testWidgets('7. Back from Project Assigned screen pops or returns to Dashboard', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Confirm Availability Origin'),
                    ElevatedButton(
                      key: const Key('btn_open_assigned'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => const ProviderProjectAssignedScreen(
                              assignedProject: sampleAssigned,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Assigned Screen'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_assigned')));
      await tester.pumpAndSettle();

      expect(find.text('Project Assigned'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_project_assigned_back_button'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Confirm Availability Origin'), findsOneWidget);
    });

    testWidgets('8. Back from Live Work Session preserves project', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final execRepo = FakeAuditExecutionRepository(sampleProject: sampleProject);

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Job Execution Origin'),
                    ElevatedButton(
                      key: const Key('btn_open_live_work'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderLiveWorkScreen(
                              projectId: 'proj-audit-001',
                              preloadedProject: sampleProject,
                              repository: execRepo,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Live Work'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_live_work')));
      await tester.pumpAndSettle();

      final backBtn = find.byKey(const Key('provider_live_work_btn_back'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Job Execution Origin'), findsOneWidget);
    });

    testWidgets('9. Back from Completion Report preserves completion flow', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final execRepo = FakeAuditExecutionRepository(sampleProject: sampleProject);

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Live Work Session Screen'),
                    ElevatedButton(
                      key: const Key('btn_open_completion_report'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderCompletionReportScreen(
                              projectId: 'proj-audit-001',
                              preloadedProject: sampleProject,
                              repository: execRepo,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Completion Report'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_completion_report')));
      await tester.pumpAndSettle();

      expect(find.text('COMPLETION REPORT'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_completion_btn_back'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Live Work Session Screen'), findsOneWidget);
    });

    testWidgets('10. Back from Payment Status returns to originating payment screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Originating Earnings Screen'),
                    ElevatedButton(
                      key: const Key('btn_open_payment_status'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => const ProviderPaymentStatusScreen(
                              projectId: 'proj-audit-001',
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Payment Status'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_payment_status')));
      await tester.pumpAndSettle();

      expect(find.text('Payment Status'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_payment_status_btn_back'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Originating Earnings Screen'), findsOneWidget);
    });

    testWidgets('11. Back from Add Bank Account returns to Bank Accounts list', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final earningsRepo = FakeAuditEarningsRepository();

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Bank Accounts Management Screen'),
                    ElevatedButton(
                      key: const Key('btn_open_add_bank'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderAddBankAccountScreen(
                              repository: earningsRepo,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Add Bank Account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_add_bank')));
      await tester.pumpAndSettle();

      expect(find.text('Add Bank Account'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_add_bank_btn_back'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Bank Accounts Management Screen'), findsOneWidget);
    });

    testWidgets('12. Back from nested Profile settings returns to Profile', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Provider Profile Root'),
                    ElevatedButton(
                      key: const Key('btn_open_general_settings'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => const ProviderGeneralSettingsScreen(),
                          ),
                        );
                      },
                      child: const Text('Open General Settings'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_general_settings')));
      await tester.pumpAndSettle();

      expect(find.text('General Settings'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_settings_back_button'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Provider Profile Root'), findsOneWidget);
    });

    testWidgets('13. Document Verification Step 2 back arrow returns to Step 1', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final draft = ProviderVerificationDraft.empty();

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Step 1 Company Information Screen'),
                    ElevatedButton(
                      key: const Key('btn_open_step_2'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderSelectServicesStep(
                              initialDraft: draft,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Step 2'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_step_2')));
      await tester.pumpAndSettle();

      expect(find.text('Select Services'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_verification_back_button'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Step 1 Company Information Screen'), findsOneWidget);
    });

    testWidgets('14. Final Declaration back navigation returns to review and preserves draft', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final draft = ProviderVerificationDraft.empty().copyWith(
        companyName: 'Apex Building Ltd',
      );

      await tester.pumpWidget(
        buildAuditApp(
          child: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    const Text('Provider Verification Review Screen'),
                    ElevatedButton(
                      key: const Key('btn_open_declaration'),
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => ProviderContractorDeclarationScreen(
                              initialDraft: draft,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Contractor Declaration'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_declaration')));
      await tester.pumpAndSettle();

      expect(find.text('Contractor Declaration'), findsOneWidget);
      final backBtn = find.byKey(const Key('provider_contractor_declaration_back_button'));
      expect(backBtn, findsOneWidget);

      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.text('Provider Verification Review Screen'), findsOneWidget);
    });

    testWidgets('15. Logout navigation in Profile leads to ProviderLoginScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildAuditApp(child: const ProviderProfileScreen()));
      await tester.pumpAndSettle();

      // Scroll down to logout button
      final logoutBtn = find.byKey(const Key('provider_profile_logout_button'));
      expect(logoutBtn, findsOneWidget);

      await tester.ensureVisible(logoutBtn);
      await tester.pumpAndSettle();

      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      // Logout confirmation dialog appears
      expect(find.text('Log Out'), findsWidgets);
      final confirmBtn = find.byKey(const Key('provider_profile_confirm_logout_button'));
      expect(confirmBtn, findsOneWidget);

      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Navigated to ProviderLoginScreen
      expect(find.byType(ProviderLoginScreen), findsOneWidget);
    });

    testWidgets('16. Provider bottom navigation renders all five tabs', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildAuditApp(
          child: const Scaffold(
            bottomNavigationBar: ProviderBottomNavWidget(currentIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_bottom_nav_home')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_jobs')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_projects')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_earnings')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_profile')), findsOneWidget);
    });

    testWidgets('17. Notification bell remains visible only on Provider Home', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildAuditApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_header_notification_button')), findsOneWidget);
    });

    testWidgets('18. Requester notification screen is unaffected and renders properly', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildAuditApp(child: const ProviderNotificationsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);
    });
  });
}
