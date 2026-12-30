import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_live_work_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_execution_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockExecutionRepository implements IProviderExecutionRepository {
  final ProviderProjectModel project;
  bool startWorkCalled = false;
  bool shouldFailStartWork = false;

  MockExecutionRepository({
    required this.project,
    this.shouldFailStartWork = false,
  });

  @override
  Future<ProviderProjectModel> getProject(String projectId) async {
    return project;
  }

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async {
    startWorkCalled = true;
    if (shouldFailStartWork) {
      throw Exception('Backend service unavailable');
    }
    return ProviderWorkSessionModel(
      projectId: projectId,
      sessionId: 'SES-001',
      startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      sessionLocation: '124 Victoria St, London, SW1E 5JL',
    );
  }

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async {
    return null;
  }

  @override
  Future<ProviderProjectActivityModel> uploadPhoto(
    String projectId,
    String filePath,
  ) async {
    return ProviderProjectActivityModel(
      id: 'ACT-1',
      projectId: projectId,
      title: 'Photo uploaded',
      timestamp: DateTime.now(),
      type: 'photo',
    );
  }

  @override
  Future<ProviderProjectActivityModel> addNote(
    String projectId,
    String note,
  ) async {
    return ProviderProjectActivityModel(
      id: 'ACT-2',
      projectId: projectId,
      title: 'Note added',
      description: note,
      timestamp: DateTime.now(),
      type: 'note',
    );
  }

  @override
  Future<ProviderProjectMaterialModel> addMaterial(
    String projectId,
    ProviderProjectMaterialModel material,
  ) async {
    return material;
  }

  @override
  Future<ProviderProjectActivityModel> reportIssue(
    String projectId,
    String title,
    String description,
  ) async {
    return ProviderProjectActivityModel(
      id: 'ACT-3',
      projectId: projectId,
      title: 'Issue: $title',
      description: description,
      timestamp: DateTime.now(),
      type: 'issue',
    );
  }

  @override
  Future<List<ProviderProjectActivityModel>> getActivities(
    String projectId,
  ) async {
    return [];
  }

  @override
  Future<ProviderCompletionReportModel> completeWork(String projectId) async {
    return ProviderCompletionReportModel(
      projectId: projectId,
      providerNotes: 'Cleaned',
      submittedAt: DateTime.now(),
    );
  }

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(
    String projectId,
  ) async {
    return completeWork(projectId);
  }

  @override
  Future<ProviderCompletionReportModel> submitVerification(
    String projectId,
    ProviderCompletionReportModel report,
  ) async {
    return report;
  }

  @override
  Future<ProviderPaymentStatusModel> requestPayment(
    ProviderPaymentRequestModel request,
  ) async {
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
    startDate: DateTime(2026, 8, 7),
    serviceCategory: 'Commercial Cleaning',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 1 – ProviderProjectExecutionScreen Tests', () {
    testWidgets(
      '1. Header renders back arrow, title, subtitle, and status badge',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = MockExecutionRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderProjectExecutionScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_execution_btn_back')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_execution_project_title')),
          findsOneWidget,
        );
        expect(find.text('PROVIDER PORTAL'), findsOneWidget);
        expect(find.text('Project Overview'), findsOneWidget);
        expect(find.text('ABC Business Centre'), findsOneWidget);
        expect(find.text('IN PROGRESS'), findsOneWidget);
        expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
        expect(
          find.text('Grow Your Business\nwith Amazon Ads'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '2. Project overview card displays client, location, date, and duration',
      (tester) async {
        final repo = MockExecutionRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderProjectExecutionScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_execution_client_name')),
          findsOneWidget,
        );
        expect(find.text('ABC Business Centre Ltd'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_execution_location')),
          findsOneWidget,
        );
        expect(find.text('124 Victoria St, London, SW1E 5JL'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_execution_start_date')),
          findsOneWidget,
        );
        expect(find.text('Aug 7, 2026'), findsOneWidget);
        expect(find.text('~4 Hours'), findsOneWidget);
      },
    );

    testWidgets(
      '3. Project documents section renders PDF items and opens on tap',
      (tester) async {
        final repo = MockExecutionRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderProjectExecutionScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_doc_safety_protocol')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_doc_service_requirements')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('provider_doc_safety_protocol')));
        await tester.pump();
        expect(
          find.text('Opening Site Safety Protocol.pdf...'),
          findsOneWidget,
        );
      },
    );

    testWidgets('4. Site photo badge displays and opens photo preview dialog', (
      tester,
    ) async {
      final repo = MockExecutionRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderProjectExecutionScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final badge = find.byKey(const Key('provider_site_photos_badge'));
      expect(badge, findsOneWidget);
      expect(find.text('4 Site Photos'), findsOneWidget);

      await tester.tap(badge);
      await tester.pumpAndSettle();

      expect(find.text('Site Photos (4)'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Site Photos (4)'), findsNothing);
    });

    testWidgets(
      '5. Start Work button validates and navigates to ProviderLiveWorkScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = MockExecutionRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderProjectExecutionScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final startBtn = find.byKey(
          const Key('provider_execution_btn_start_work'),
        );
        expect(startBtn, findsOneWidget);
        expect(find.text('Start Work'), findsOneWidget);

        await tester.tap(startBtn);
        await tester.pumpAndSettle();

        expect(repo.startWorkCalled, isTrue);
        expect(find.byType(ProviderLiveWorkScreen), findsOneWidget);
      },
    );

    testWidgets(
      '6. Non-Provider session blocks Start Work with unauthorized warning',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        SharedPreferences.setMockInitialValues({
          'account_type': 'Domestic',
          'auth_token': 'domestic-jwt',
        });

        final repo = MockExecutionRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderProjectExecutionScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('provider_execution_btn_start_work')),
        );
        await tester.pumpAndSettle();

        expect(repo.startWorkCalled, isFalse);
        expect(
          find.text('Unauthorized: Only Providers can start work.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('7. Preserves existing Provider bottom navigation', (
      tester,
    ) async {
      final repo = MockExecutionRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderProjectExecutionScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });
  });
}
