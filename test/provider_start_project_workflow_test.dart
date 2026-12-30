import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/services/provider_demo_mode.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/models/provider_job_confirmed_model.dart';
import 'package:fixora_provider/provider/screens/notifications/provider_job_confirmed_screen.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_execution_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_projects_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_rams_approval_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_start_job_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/models/provider_rfq_models.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_project_assigned_screen.dart';
import 'package:fixora_provider/provider/models/provider_schedule_job.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_full_calendar_screen.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';

class MockWorkflowAuthRepository implements AuthRepository {
  @override
  Future<LoginResponse> login(dynamic request, {bool isProvider = false}) async {
    return LoginResponse(
      success: true,
      message: 'Logged in',
      token: 'mock-workflow-token',
      user: {'accountType': 'Provider', 'email': 'provider@fixora.co.uk'},
      accountType: 'Provider',
    );
  }

  @override
  Future<String?> resolveAccountType(String token) async => 'Provider';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockWorkflowNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}



class TestWorkflowProjectRepository implements IProviderProjectRepository {
  final Map<String, ProviderProjectModel> projects;
  bool startJobCalled = false;
  String? lastStartedProjectId;
  bool startJobShouldFail = false;

  TestWorkflowProjectRepository({
    List<ProviderProjectModel>? initialProjects,
    this.startJobShouldFail = false,
  }) : projects = {
          for (final p in initialProjects ?? []) p.id: p,
        };

  @override
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) async {
    switch (tab) {
      case ProviderProjectTab.all:
        return projects.values.toList();
      case ProviderProjectTab.active:
        return projects.values
            .where((p) =>
                p.status == ProviderProjectStatus.inProgress ||
                p.status == ProviderProjectStatus.onHold)
            .toList();
      case ProviderProjectTab.upcoming:
        return projects.values
            .where((p) => p.status == ProviderProjectStatus.upcoming)
            .toList();
      case ProviderProjectTab.completed:
        return projects.values
            .where((p) => p.status == ProviderProjectStatus.completed)
            .toList();
    }
  }

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async {
    if (projects.containsKey(projectId)) {
      return projects[projectId]!;
    }
    final model = ProviderProjectModel(
      id: projectId,
      title: 'Office Cleaning',
      clientName: 'ABC Hotel Group',
      siteLocation: 'London, United Kingdom',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2026, 8, 12, 14, 0),
      serviceCategory: 'Commercial Cleaning',
      agreedValue: 540.0,
      currency: 'GBP',
    );
    projects[projectId] = model;
    return model;
  }

  @override
  Future<ProviderProjectModel> startJob(String projectId) async {
    startJobCalled = true;
    lastStartedProjectId = projectId;
    if (startJobShouldFail) {
      throw Exception('Server failed to start job.');
    }
    final existing = await getProjectDetails(projectId);
    final updated = existing.copyWith(
      status: ProviderProjectStatus.inProgress,
      startDate: DateTime.now(),
      progressPercentage: 10,
    );
    projects[projectId] = updated;
    ProviderProjectRepository.sessionCache[projectId] = updated;
    return updated;
  }

  @override
  Future<Map<String, int>> getProjectSummaryCounts() async {
    final all = projects.values;
    final inProgress = all
        .where((p) =>
            p.status == ProviderProjectStatus.inProgress ||
            p.status == ProviderProjectStatus.onHold)
        .length;
    final upcoming =
        all.where((p) => p.status == ProviderProjectStatus.upcoming).length;
    final finished =
        all.where((p) => p.status == ProviderProjectStatus.completed).length;

    return {
      'inProgress': inProgress,
      'upcoming': upcoming,
      'finished': finished,
      'total': all.length,
    };
  }
}

Widget buildTestApp({
  required Widget child,
  IProviderProjectRepository? projectRepository,
}) {
  final authRepo = MockWorkflowAuthRepository();
  final notifRepo = MockWorkflowNotificationRepository();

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

  final testUpcomingProject = ProviderProjectModel(
    id: 'PROP-JOB-001',
    title: 'Office Cleaning',
    clientName: 'ABC Hotel Group',
    siteLocation: 'London, United Kingdom',
    status: ProviderProjectStatus.upcoming,
    scheduledDateTime: DateTime(2026, 8, 12, 14, 0),
    serviceCategory: 'Commercial Cleaning',
    agreedValue: 540.0,
    currency: 'GBP',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'mock-provider-jwt',
      'account_type': 'Provider',
      'user_name': 'Fixora Pro Provider',
    });
    ProviderDemoMode.enable();
    ProviderProjectRepository.clearSession();
  });

  tearDown(() {
    ProviderDemoMode.enable();
    ProviderProjectRepository.clearSession();
  });

  group('Fixora — Complete Provider Start Project Workflow Across All Screens', () {
    testWidgets('1. Provider Home upcoming job card navigates to ProviderProjectDetailsScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = TestWorkflowProjectRepository(
        initialProjects: [testUpcomingProject],
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHomeScreen(projectRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      final jobCard = find.byKey(const Key('provider_job_card_office_cleaning'));
      expect(jobCard, findsOneWidget);

      await tester.tap(jobCard);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
      expect(find.byKey(const Key('provider_detail_btn_start_job')), findsOneWidget);
    });

    testWidgets('2. Provider Schedule timeline job card navigates to ProviderProjectDetailsScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final scheduleJob = ProviderScheduleJob(
        id: 'PROP-JOB-001',
        title: 'Office Cleaning',
        clientOrCompany: 'ABC Hotel Group',
        location: 'London',
        scheduledDateTime: DateTime.now(),
        status: ProviderJobStatus.confirmed,
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            initialJobs: [scheduleJob],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scheduleCard = find.byKey(const Key('provider_schedule_job_card_PROP-JOB-001'));
      expect(scheduleCard, findsOneWidget);

      await tester.tap(scheduleCard);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('3. Provider Full Calendar day job card navigates to ProviderProjectDetailsScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final scheduleJob = ProviderScheduleJob(
        id: 'PROP-JOB-001',
        title: 'Office Cleaning',
        clientOrCompany: 'ABC Hotel Group',
        location: 'London',
        scheduledDateTime: DateTime.now(),
        status: ProviderJobStatus.confirmed,
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderFullCalendarScreen(
            initialDate: DateTime.now(),
            jobs: [scheduleJob],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final calendarJob = find.byKey(const Key('provider_calendar_job_PROP-JOB-001'));
      expect(calendarJob, findsOneWidget);

      await tester.tap(calendarJob);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('4. Provider Project Assigned screen View Project button navigates to ProviderProjectDetailsScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const assigned = ProviderAssignedProjectModel(
        projectId: 'PROP-JOB-001',
        projectName: 'Office Cleaning',
        clientName: 'ABC Hotel Group',
        startDate: '12 Aug 2026',
        completionDate: '17 Aug 2026',
        assignedTeam: 'Tech Team Alpha',
      );

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderProjectAssignedScreen(
            assignedProject: assigned,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewBtn = find.byKey(const Key('provider_btn_view_assigned_project'));
      expect(viewBtn, findsOneWidget);

      await tester.tap(viewBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('5. Provider Projects list Start Job card action opens ProviderProjectDetailsScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = TestWorkflowProjectRepository(
        initialProjects: [testUpcomingProject],
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectsScreen(
            initialTab: ProviderProjectTab.upcoming,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final startJobBtn = find.byKey(const Key('provider_btn_start_job_PROP-JOB-001'));
      expect(startJobBtn, findsOneWidget);

      await tester.tap(startJobBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('6. Provider Project Details screen Start Job button opens RAMS approval then StartJobScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = TestWorkflowProjectRepository(
        initialProjects: [testUpcomingProject],
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectDetailsScreen(
            projectId: testUpcomingProject.id,
            preloadedModel: testUpcomingProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final startBtn = find.byKey(const Key('provider_detail_btn_start_job'));
      expect(startBtn, findsOneWidget);

      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRamsApprovalScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('provider_rams_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderStartJobScreen), findsOneWidget);
      expect(find.byKey(const Key('provider_start_job_checkbox_tools')), findsOneWidget);
      expect(find.byKey(const Key('provider_start_job_checkbox_details')), findsOneWidget);
    });

    testWidgets('7. Readiness validation prevents starting without required confirmations',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = TestWorkflowProjectRepository(
        initialProjects: [testUpcomingProject],
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testUpcomingProject.id,
            preloadedProject: testUpcomingProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Start Job without checking either box
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      expect(repo.startJobCalled, isFalse);
      expect(
        find.text('Please confirm both readiness checks before starting the job.'),
        findsWidgets,
      );
    });

    testWidgets('8. Successful start navigates to ProviderProjectExecutionScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = TestWorkflowProjectRepository(
        initialProjects: [testUpcomingProject],
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectDetailsScreen(
            projectId: testUpcomingProject.id,
            preloadedModel: testUpcomingProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Start Job -> RAMS approval -> StartJobScreen
      await tester.tap(find.byKey(const Key('provider_detail_btn_start_job')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('provider_rams_submit_button')));
      await tester.pumpAndSettle();

      // Confirm readiness checks
      await tester.tap(find.byKey(const Key('provider_start_job_checkbox_tools')));
      await tester.tap(find.byKey(const Key('provider_start_job_checkbox_details')));
      await tester.pumpAndSettle();

      // Submit Start Job
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      expect(repo.startJobCalled, isTrue);
      expect(find.byType(ProviderProjectExecutionScreen), findsOneWidget);
    });

    testWidgets('9. Started projects no longer show Start Job button',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final startedProject = testUpcomingProject.copyWith(
        status: ProviderProjectStatus.inProgress,
        progressPercentage: 25,
      );

      final repo = TestWorkflowProjectRepository(
        initialProjects: [startedProject],
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectDetailsScreen(
            projectId: startedProject.id,
            preloadedModel: startedProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Start Job button must NOT be present
      expect(find.byKey(const Key('provider_detail_btn_start_job')), findsNothing);

      // Execution button IS present
      expect(find.byKey(const Key('provider_detail_btn_execution')), findsOneWidget);
      expect(find.text('Project Execution & Live Session'), findsOneWidget);
    });

    testWidgets('10. Project status updates consistently across Provider screens after start',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Seed project as upcoming
      ProviderProjectRepository.sessionCache['PROP-JOB-001'] = testUpcomingProject;

      final repo = TestWorkflowProjectRepository(
        initialProjects: [testUpcomingProject],
      );

      // 1. Check Home initially shows 'Confirmed'
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHomeScreen(projectRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Confirmed'), findsWidgets);

      // 2. Start the project via repo
      await repo.startJob('PROP-JOB-001');

      // 3. Re-render Home -> now displays 'In Progress'
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHomeScreen(projectRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('In Progress'), findsWidgets);
    });

    testWidgets('11. Demo Mode works without backend calls',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      expect(ProviderDemoMode.isEnabled, isTrue);

      final realRepo = ProviderProjectRepository();
      final previewProj = await realRepo.getProjectDetails('PROP-JOB-001');
      expect(previewProj.status, equals(ProviderProjectStatus.upcoming));

      // Start job through real repository in demo mode
      final updated = await realRepo.startJob('PROP-JOB-001');
      expect(updated.status, equals(ProviderProjectStatus.inProgress));
      expect(ProviderProjectRepository.getProjectStatus('PROP-JOB-001'),
          equals(ProviderProjectStatus.inProgress));
    });

    testWidgets('12. Production API errors do not create false successful starts',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final failRepo = TestWorkflowProjectRepository(
        initialProjects: [testUpcomingProject],
        startJobShouldFail: true,
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testUpcomingProject.id,
            preloadedProject: testUpcomingProject,
            repository: failRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check both
      await tester.tap(find.byKey(const Key('provider_start_job_checkbox_tools')));
      await tester.tap(find.byKey(const Key('provider_start_job_checkbox_details')));
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      // Failure surfaced via snackbar
      expect(find.textContaining('Failed to start job: Server failed to start job.'), findsOneWidget);

      // Screen is NOT popped; still on ProviderStartJobScreen
      expect(find.byType(ProviderStartJobScreen), findsOneWidget);
    });

    testWidgets('13. Provider Project Details remains isolated and functional', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProviderProjectDetailsScreen(
            projectId: 'PRJ-101',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('14. Job Confirmed Notification screen displays View Project Details button',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final model = ProviderJobConfirmedModel(
        projectId: 'PROP-JOB-001',
        projectName: 'Office Cleaning',
        clientName: 'ABC Hotel Group',
        siteLocation: 'London, United Kingdom',
        agreedValue: 540.0,
        currency: 'GBP',
        status: 'SCHEDULED',
        scheduledDate: DateTime.now().add(const Duration(days: 3)),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: 'PROP-JOB-001',
            preloadedModel: model,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewProjDetailsBtn = find.byKey(const Key('provider_btn_view_project_details'));
      expect(viewProjDetailsBtn, findsOneWidget);
      expect(find.text('View Project Details'), findsOneWidget);

      await tester.tap(viewProjDetailsBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });
  });
}
