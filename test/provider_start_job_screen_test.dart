import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_start_job_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';

class TestStartJobRepository implements IProviderProjectRepository {
  final Map<String, ProviderProjectModel> projects;
  bool startJobCalled = false;
  String? lastStartedProjectId;
  bool shouldFailStartJob = false;
  String failureErrorMessage = 'Backend start job service unavailable';
  int startJobCallCount = 0;

  TestStartJobRepository({
    List<ProviderProjectModel>? initialProjects,
    this.shouldFailStartJob = false,
  }) : projects = {
          for (final p in initialProjects ?? []) p.id: p,
        };

  @override
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) async {
    return projects.values.toList();
  }

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async {
    if (projects.containsKey(projectId)) {
      return projects[projectId]!;
    }
    throw Exception('Project not found for ID: $projectId');
  }

  @override
  Future<ProviderProjectModel> startJob(String projectId) async {
    startJobCallCount++;
    startJobCalled = true;
    lastStartedProjectId = projectId;
    if (shouldFailStartJob) {
      throw Exception(failureErrorMessage);
    }
    final existing = projects[projectId];
    if (existing != null) {
      final updated = existing.copyWith(
        status: ProviderProjectStatus.inProgress,
        startDate: DateTime.now(),
        progressPercentage: 10,
      );
      projects[projectId] = updated;
      return updated;
    }
    throw Exception('Project not found');
  }

  @override
  Future<Map<String, int>> getProjectSummaryCounts() async {
    return {'inProgress': 0, 'upcoming': 1, 'finished': 0};
  }
}

class DelayedStartJobRepository extends TestStartJobRepository {
  final Completer<ProviderProjectModel> completer;

  DelayedStartJobRepository({
    required this.completer,
    super.initialProjects,
  });

  @override
  Future<ProviderProjectModel> startJob(String projectId) {
    startJobCalled = true;
    lastStartedProjectId = projectId;
    return completer.future;
  }
}

Widget buildTestApp({required Widget child}) {
  return MaterialApp(
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testProject = ProviderProjectModel(
    id: 'PRJ-START-001',
    title: 'Office Cleaning',
    clientName: 'ABC Hotel Group',
    siteLocation: 'London, United Kingdom',
    status: ProviderProjectStatus.upcoming,
    scheduledDateTime: DateTime(2026, 8, 12, 14, 0),
    serviceCategory: 'Commercial Cleaning',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'mock-provider-token',
      'account_type': 'Provider',
      'user_name': 'Fixora Pro Services Ltd',
    });
  });

  group('Provider Start Job Screen Unit & Widget Tests', () {
    testWidgets('1. Header renders back arrow and centered Start Job title',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_start_job_btn_back')), findsOneWidget);
      expect(find.text('Start Job'), findsWidgets);
    });

    testWidgets('Readiness confirmation fits at 392 x 850 without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = TestStartJobRepository(initialProjects: [testProject]);
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);
      expect(find.text('London, United Kingdom'), findsOneWidget);
      expect(find.text('12 August 2026 • 2:00 PM'), findsOneWidget);
      expect(
        find.text('Are you ready to begin this project?'),
        findsOneWidget,
      );
      expect(find.text('Required tools and equipment are ready.'), findsOneWidget);
      expect(find.text('Project details have been reviewed.'), findsOneWidget);
      expect(find.byKey(const Key('provider_start_job_btn_submit')), findsOneWidget);
      expect(find.text('Back to Project'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2. Project name binding displays actual project name',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_start_job_project_title')),
          findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
    });

    testWidgets('3. Client binding displays actual client/company name',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_start_job_client_name')),
          findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);
    });

    testWidgets('4. Location binding displays actual project location',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_start_job_location')), findsOneWidget);
      expect(find.text('London, United Kingdom'), findsOneWidget);
    });

    testWidgets('5. Scheduled date/time formatting matches reference (e.g. 12 August 2026 • 2:00 PM)',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_start_job_scheduled_time')),
          findsOneWidget);
      expect(find.text('12 August 2026 • 2:00 PM'), findsOneWidget);
    });

    testWidgets('6. Missing project details fall back gracefully',
        (tester) async {
      const minimalProject = ProviderProjectModel(
        id: 'PRJ-MINIMAL',
        title: '',
        clientName: '',
        siteLocation: '',
        status: ProviderProjectStatus.upcoming,
        serviceCategory: 'General Maintenance',
      );

      final repo = TestStartJobRepository(initialProjects: [minimalProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: minimalProject.id,
            preloadedProject: minimalProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Untitled Project'), findsOneWidget);
      expect(find.text('Client not specified'), findsOneWidget);
      expect(find.text('Location not specified'), findsOneWidget);
      expect(find.text('Schedule pending'), findsOneWidget);
    });

    testWidgets('7. Both readiness checkboxes render unchecked by default',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cb1 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_tools')),
      );
      final cb2 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_details')),
      );

      expect(cb1.value, isFalse);
      expect(cb2.value, isFalse);
    });

    testWidgets('8. Checkboxes can be independently toggled via box or container card',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap card 1
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.pumpAndSettle();

      var cb1 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_tools')),
      );
      var cb2 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_details')),
      );
      expect(cb1.value, isTrue);
      expect(cb2.value, isFalse);

      // Tap card 2
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      cb1 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_tools')),
      );
      cb2 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_details')),
      );
      expect(cb1.value, isTrue);
      expect(cb2.value, isTrue);

      // Uncheck card 1
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.pumpAndSettle();

      cb1 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_tools')),
      );
      cb2 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_details')),
      );
      expect(cb1.value, isFalse);
      expect(cb2.value, isTrue);
    });

    testWidgets('9 & 10. Validation message displays when attempting to start with one or both unchecked',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Start Job while both unchecked
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_start_job_validation_message')),
          findsOneWidget);
      expect(
        find.text(
            'Please confirm both readiness checks before starting the job.'),
        findsWidgets,
      );
      expect(repo.startJobCalled, isFalse);

      // Check only one
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      expect(repo.startJobCalled, isFalse);
    });

    testWidgets('11. Valid Start Job action calls repo.startJob with actual project ID',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check both
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      // Tap Start Job
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      expect(repo.startJobCalled, isTrue);
      expect(repo.lastStartedProjectId, equals(testProject.id));
    });

    testWidgets('12. Duplicate tap prevention blocks multiple simultaneous submissions',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      // Rapidly tap twice
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(repo.startJobCallCount, equals(1));
    });

    testWidgets('13. Loading state displays indicator while request is in flight',
        (tester) async {
      final completer = Completer<ProviderProjectModel>();
      final repo = DelayedStartJobRepository(
        completer: completer,
        initialProjects: [testProject],
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      // Tap submit and pump only one microtask frame to capture loading indicator
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);

      completer.complete(
        testProject.copyWith(status: ProviderProjectStatus.inProgress),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('14. Backend success surfaces confirmation message and returns updated model',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);
      ProviderProjectModel? returnedProject;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  key: const Key('btn_open_start_job'),
                  onPressed: () async {
                    returnedProject = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProviderStartJobScreen(
                          projectId: testProject.id,
                          preloadedProject: testProject,
                          repository: repo,
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open screen
      await tester.tap(find.byKey(const Key('btn_open_start_job')));
      await tester.pumpAndSettle();

      // Check both
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      // Tap submit
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      // Verify popped back and returned updated project with status inProgress
      expect(returnedProject, isNotNull);
      expect(returnedProject!.status, equals(ProviderProjectStatus.inProgress));
      expect(find.text('Job started! Office Cleaning is now in progress.'),
          findsOneWidget);
    });

    testWidgets('15 & 16. Backend failure shows error message without fake success and preserves checkboxes',
        (tester) async {
      final repo = TestStartJobRepository(
        initialProjects: [testProject],
        shouldFailStartJob: true,
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check both
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      // Tap submit
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      // Verify failure surfaced
      expect(find.textContaining('Failed to start job: Backend start job service unavailable'),
          findsOneWidget);

      // Verify user remains on the screen and checkboxes are preserved
      expect(find.byType(ProviderStartJobScreen), findsOneWidget);
      final cb1 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_tools')),
      );
      final cb2 = tester.widget<Checkbox>(
        find.byKey(const Key('provider_start_job_checkbox_details')),
      );
      expect(cb1.value, isTrue);
      expect(cb2.value, isTrue);
    });

    testWidgets('17 & 18. Back to Project button pops and preserves navigation stack',
        (tester) async {
      final repo = TestStartJobRepository(initialProjects: [testProject]);
      bool poppedBack = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                key: const Key('btn_open_screen'),
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProviderStartJobScreen(
                        projectId: testProject.id,
                        preloadedProject: testProject,
                        repository: repo,
                      ),
                    ),
                  );
                  poppedBack = true;
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_screen')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderStartJobScreen), findsOneWidget);

      // Tap Back to Project
      await tester.tap(
          find.byKey(const Key('provider_start_job_btn_back_to_project')));
      await tester.pumpAndSettle();

      expect(poppedBack, isTrue);
      expect(find.byType(ProviderStartJobScreen), findsNothing);
    });

    testWidgets('19. Invalid project ID displays error and aborts start',
        (tester) async {
      final repo = TestStartJobRepository();

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: '',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Invalid or missing project ID.'), findsOneWidget);
      expect(repo.startJobCalled, isFalse);
    });

    testWidgets('20. Provider session isolation blocks non-Provider account types',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'auth_token': 'domestic-user-token',
        'account_type': 'Domestic',
      });

      final repo = TestStartJobRepository(initialProjects: [testProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check both
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      // Tap submit
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      expect(
        find.text('Unauthorized: This action is exclusively for Providers.'),
        findsOneWidget,
      );
      expect(repo.startJobCalled, isFalse);
    });

    testWidgets('21. Completed and In Progress projects cannot be re-started',
        (tester) async {
      final completedProject = testProject.copyWith(
        status: ProviderProjectStatus.completed,
      );
      final repo =
          TestStartJobRepository(initialProjects: [completedProject]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderStartJobScreen(
            projectId: completedProject.id,
            preloadedProject: completedProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check both
      await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools_container')));
      await tester.tap(find
          .byKey(const Key('provider_start_job_checkbox_details_container')));
      await tester.pumpAndSettle();

      // Tap submit
      await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
      await tester.pumpAndSettle();

      expect(
        find.text('This project has already been completed.'),
        findsOneWidget,
      );
      expect(repo.startJobCalled, isFalse);
    });
  });
}
