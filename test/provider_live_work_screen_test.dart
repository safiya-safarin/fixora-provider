import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_completion_report_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_live_work_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockLiveWorkRepository implements IProviderExecutionRepository {
  final ProviderProjectModel project;
  final List<ProviderProjectActivityModel> activities = [];
  bool completeWorkCalled = false;

  MockLiveWorkRepository({required this.project});

  @override
  Future<ProviderProjectModel> getProject(String projectId) async {
    return project;
  }

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async {
    return ProviderWorkSessionModel(
      projectId: projectId,
      sessionId: 'SES-001',
      startedAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45, seconds: 12)),
      sessionLocation: '124 Victoria St, London, SW1E 5JL',
    );
  }

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async {
    return startWork(projectId);
  }

  @override
  Future<ProviderProjectActivityModel> uploadPhoto(
      String projectId, String filePath) async {
    return ProviderProjectActivityModel(
      id: 'ACT-PHOTO',
      projectId: projectId,
      title: 'Provider uploaded 1 photo',
      description: 'Site progress photo recorded',
      timestamp: DateTime.now(),
      type: 'photo',
      attachments: [filePath],
    );
  }

  @override
  Future<ProviderProjectActivityModel> addNote(
      String projectId, String note) async {
    return ProviderProjectActivityModel(
      id: 'ACT-NOTE',
      projectId: projectId,
      title: 'Note added by provider',
      description: note,
      timestamp: DateTime.now(),
      type: 'note',
    );
  }

  @override
  Future<ProviderProjectMaterialModel> addMaterial(
      String projectId, ProviderProjectMaterialModel material) async {
    return material;
  }

  @override
  Future<ProviderProjectActivityModel> reportIssue(
      String projectId, String title, String description) async {
    return ProviderProjectActivityModel(
      id: 'ACT-ISSUE',
      projectId: projectId,
      title: 'Issue reported: $title',
      description: description,
      timestamp: DateTime.now(),
      type: 'issue',
    );
  }

  @override
  Future<List<ProviderProjectActivityModel>> getActivities(
      String projectId) async {
    return activities;
  }

  @override
  Future<ProviderCompletionReportModel> completeWork(String projectId) async {
    completeWorkCalled = true;
    return ProviderCompletionReportModel(
      projectId: projectId,
      durationText: '02:45:12',
      teamCount: 3,
      tasksPercentage: 100,
      providerNotes:
          'Full deep clean completed as per requirements. All areas inspected and verified.',
      submittedAt: DateTime.now(),
      status: 'pending_verification',
    );
  }

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(
      String projectId) async {
    return completeWork(projectId);
  }

  @override
  Future<ProviderCompletionReportModel> submitVerification(
      String projectId, ProviderCompletionReportModel report) async {
    return report;
  }

  @override
  Future<ProviderPaymentStatusModel> requestPayment(
      ProviderPaymentRequestModel request) async {
    return ProviderPaymentStatusModel(
      projectId: request.projectId,
      projectName: 'ABC Business Centre',
      invoiceNumber: request.invoiceNumber,
      requestDate: request.invoiceDate,
      amountRequested: request.amountRequested,
      totalProjectAmount: request.totalProjectAmount,
      advanceReceived: request.advanceReceived,
      remainingPayment: request.remainingBalance,
      status: 'Pending',
      timeline: const [],
    );
  }

  @override
  Future<ProviderPaymentStatusModel> getPaymentStatus(String projectId) async {
    return ProviderPaymentStatusModel(
      projectId: projectId,
      projectName: 'ABC Business Centre',
      invoiceNumber: 'INV-2026-001',
      requestDate: DateTime(2026, 11, 10),
      amountRequested: 600.0,
      totalProjectAmount: 1500.0,
      advanceReceived: 900.0,
      remainingPayment: 600.0,
      status: 'Pending',
      timeline: const [],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testProject = ProviderProjectModel(
    id: 'FX-1025',
    title: 'ABC Business Centre',
    clientName: 'ABC Business Centre Ltd',
    siteLocation: '124 Victoria St, London, SW1E 5JL',
    status: ProviderProjectStatus.inProgress,
    serviceCategory: 'Commercial Cleaning',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 2 – ProviderLiveWorkScreen Tests', () {
    testWidgets('1. Header renders project title and IN PROGRESS badge',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_live_work_btn_back')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_live_project_title')),
          findsOneWidget);
      expect(find.text('ABC Business Centre'), findsOneWidget);
      expect(find.text('IN PROGRESS'), findsOneWidget);
    });

    testWidgets('2. Session timer renders elapsed duration derived from session start',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final timer = find.byKey(const Key('provider_live_session_timer'));
      expect(timer, findsOneWidget);
      expect(find.text('SESSION TIME'), findsOneWidget);
    });

    testWidgets('Live session fits 392 x 850 without overflow', (tester) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);
      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_live_session_timer')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_action_upload_photos')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_action_add_notes')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_action_add_materials')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_action_report_issue')),
        findsOneWidget,
      );
      expect(find.text('RECENT ACTIVITY'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('3. Quick action Upload Photos adds photo activity',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
            filePickerOverride: () async => FilePickerResult([
              PlatformFile(name: 'lobby_clean.jpg', size: 1024, path: '/tmp/lobby_clean.jpg'),
            ]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final uploadBtn = find.byKey(const Key('provider_action_upload_photos'));
      expect(uploadBtn, findsOneWidget);

      await tester.tap(uploadBtn);
      await tester.pumpAndSettle();

      expect(find.text('Provider uploaded 1 photo'), findsOneWidget);
      expect(find.text('Photo uploaded successfully!'), findsOneWidget);
    });

    testWidgets('4. Quick action Add Notes opens dialog and saves note to recent activity',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addNotesBtn = find.byKey(const Key('provider_action_add_notes'));
      expect(addNotesBtn, findsOneWidget);

      await tester.tap(addNotesBtn);
      await tester.pumpAndSettle();

      expect(find.text('Add Project Note'), findsOneWidget);
      await tester.enterText(
          find.byKey(const Key('provider_input_note_text')), 'Lobby windows sanitized');
      await tester.tap(find.byKey(const Key('provider_btn_save_note')));
      await tester.pumpAndSettle();

      expect(find.text('Note added by provider'), findsOneWidget);
      expect(find.text('Lobby windows sanitized'), findsOneWidget);
    });

    testWidgets('5. Quick action Add Materials saves materials and updates activity',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_action_add_materials')));
      await tester.pumpAndSettle();

      expect(find.text('Record Materials Used'), findsOneWidget);
      await tester.enterText(
          find.byKey(const Key('provider_input_material_name')), 'Disinfectant Solution');
      await tester.enterText(
          find.byKey(const Key('provider_input_material_quantity')), '3');
      await tester.tap(find.byKey(const Key('provider_btn_save_material')));
      await tester.pumpAndSettle();

      expect(find.text('Material recorded: Disinfectant Solution'), findsOneWidget);
    });

    testWidgets('6. Quick action Report Issue saves issue and displays in activity',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_action_report_issue')));
      await tester.pumpAndSettle();

      expect(find.text('Report Issue'), findsWidgets);
      await tester.enterText(
          find.byKey(const Key('provider_input_issue_title')), 'Water Pressure Low');
      await tester.enterText(
          find.byKey(const Key('provider_input_issue_desc')), '3rd floor tap issue');
      await tester.tap(find.byKey(const Key('provider_btn_submit_issue')));
      await tester.pumpAndSettle();

      expect(find.text('Issue reported: Water Pressure Low'), findsOneWidget);
      expect(find.text('3rd floor tap issue'), findsOneWidget);
    });

    testWidgets('7. Complete Work dialog confirmation navigates to ProviderCompletionReportScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_complete_work')));
      await tester.pumpAndSettle();

      expect(find.text('Complete Work?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_dialog_confirm_complete')));
      await tester.pumpAndSettle();

      expect(repo.completeWorkCalled, isTrue);
      expect(find.byType(ProviderCompletionReportScreen), findsOneWidget);
    });

    testWidgets('8. Complete Work dialog Cancel dismisses dialog without completing',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_complete_work')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_dialog_cancel_complete')));
      await tester.pumpAndSettle();

      expect(repo.completeWorkCalled, isFalse);
      expect(find.byType(ProviderLiveWorkScreen), findsOneWidget);
    });

    testWidgets('9. Preserves existing Provider bottom navigation',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });

    testWidgets('10. Pause Session / Resume Session toggles live status pill',
        (tester) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockLiveWorkRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderLiveWorkScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('IN PROGRESS'), findsOneWidget);
      expect(find.text('Pause Session'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_live_btn_pause_resume')));
      await tester.pumpAndSettle();

      expect(find.text('PAUSED'), findsOneWidget);
      expect(find.text('Resume Session'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_live_btn_pause_resume')));
      await tester.pumpAndSettle();

      expect(find.text('IN PROGRESS'), findsOneWidget);
      expect(find.text('Pause Session'), findsOneWidget);
    });

    test('11. ProviderExecutionRepository updates cached project status on pause/resume/complete',
        () async {
      ProviderProjectRepository.clearSession();
      ProviderExecutionRepository.clearSession();
      ProviderProjectRepository.seedSessionProjects([testProject]);

      final execRepo = ProviderExecutionRepository();
      await execRepo.startWork(testProject.id);
      expect(
        ProviderProjectRepository.getProjectStatus(testProject.id),
        ProviderProjectStatus.inProgress,
      );

      final paused = await execRepo.pauseWork(testProject.id);
      expect(paused.isPaused, isTrue);
      expect(
        ProviderProjectRepository.getProjectStatus(testProject.id),
        ProviderProjectStatus.onHold,
      );

      final resumed = await execRepo.resumeWork(testProject.id);
      expect(resumed.isPaused, isFalse);
      expect(
        ProviderProjectRepository.getProjectStatus(testProject.id),
        ProviderProjectStatus.inProgress,
      );

      await execRepo.completeWork(testProject.id);
      expect(
        ProviderProjectRepository.getProjectStatus(testProject.id),
        ProviderProjectStatus.completed,
      );
    });
  });
}
