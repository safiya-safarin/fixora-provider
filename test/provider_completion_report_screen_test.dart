import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/screens/payments/provider_request_payment_screen.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_completion_report_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockCompletionReportRepository implements IProviderExecutionRepository {
  final ProviderProjectModel project;
  final ProviderCompletionReportModel report;
  bool submitVerificationCalled = false;

  MockCompletionReportRepository({
    required this.project,
    required this.report,
  });

  @override
  Future<ProviderProjectModel> getProject(String projectId) async => project;

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async =>
      ProviderWorkSessionModel(
        projectId: projectId,
        sessionId: 'SES-001',
        startedAt: DateTime.now(),
      );

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async =>
      null;

  @override
  Future<ProviderProjectActivityModel> uploadPhoto(
          String projectId, String filePath) async =>
      throw UnimplementedError();

  @override
  Future<ProviderProjectActivityModel> addNote(
          String projectId, String note) async =>
      throw UnimplementedError();

  @override
  Future<ProviderProjectMaterialModel> addMaterial(
          String projectId, ProviderProjectMaterialModel material) async =>
      material;

  @override
  Future<ProviderProjectActivityModel> reportIssue(
          String projectId, String title, String description) async =>
      throw UnimplementedError();

  @override
  Future<List<ProviderProjectActivityModel>> getActivities(
          String projectId) async =>
      [];

  @override
  Future<ProviderCompletionReportModel> completeWork(String projectId) async =>
      report;

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(
          String projectId) async =>
      report;

  @override
  Future<ProviderCompletionReportModel> submitVerification(
      String projectId, ProviderCompletionReportModel report) async {
    submitVerificationCalled = true;
    return report;
  }

  @override
  Future<ProviderPaymentStatusModel> requestPayment(
          ProviderPaymentRequestModel request) async =>
      throw UnimplementedError();

  @override
  Future<ProviderPaymentStatusModel> getPaymentStatus(
          String projectId) async =>
      throw UnimplementedError();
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

  final testReport = ProviderCompletionReportModel(
    projectId: 'FX-1025',
    durationText: '5h 45m',
    teamCount: 3,
    tasksPercentage: 100,
    photoUrls: const ['p1', 'p2', 'p3', 'p4', 'p5', 'p6'],
    providerNotes:
        'Full deep clean completed as per requirements. All areas inspected and verified. Special attention was given to the high-traffic lobby area and glass partitions.',
    submittedAt: DateTime.now(),
    status: 'pending_verification',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 3 – ProviderCompletionReportScreen Tests', () {
    testWidgets('1. Header renders title, completion report overline, and status badge',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_completion_btn_back')),
          findsOneWidget);
      expect(find.text('COMPLETION REPORT'), findsOneWidget);
      expect(find.byKey(const Key('provider_completion_project_title')),
          findsOneWidget);
      expect(find.text('ABC Business Centre'), findsOneWidget);
      expect(find.text('PENDING VERIFICATION'), findsOneWidget);
    });

    testWidgets('2. Summary cards display duration, team count, and task percentage',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_completion_duration')),
          findsOneWidget);
      expect(find.text('5h 45m'), findsOneWidget);
      expect(find.byKey(const Key('provider_completion_team')), findsOneWidget);
      expect(find.text('3 Members'), findsOneWidget);
      expect(find.byKey(const Key('provider_completion_tasks')), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('3. Completion photos card renders photo grid and View All gallery modal',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Completion Photos (6)'), findsOneWidget);
      final viewAll = find.byKey(const Key('provider_completion_view_all_photos'));
      expect(viewAll, findsOneWidget);

      await tester.tap(viewAll);
      await tester.pumpAndSettle();

      expect(find.text('Completion Photos Gallery'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('4. Provider notes card renders actual verification notes',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Provider Notes'), findsOneWidget);
      expect(find.byKey(const Key('provider_completion_notes_text')),
          findsOneWidget);
    });

    testWidgets('5. Security badges display GPS VERIFIED and ENCRYPTED AUDIT',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('GPS VERIFIED'), findsOneWidget);
      expect(find.text('ENCRYPTED AUDIT'), findsOneWidget);
    });

    testWidgets('6. Submit for Verification navigates to ProviderRequestPaymentScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn =
          find.byKey(const Key('provider_btn_submit_verification'));
      expect(submitBtn, findsOneWidget);

      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(repo.submitVerificationCalled, isTrue);
      expect(find.byType(ProviderRequestPaymentScreen), findsOneWidget);
    });

    testWidgets('7. Preserves existing Provider bottom navigation',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });

    testWidgets('8. UI Match: Header renders circular back button and centered pending verification badge',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Circular back button with chevron
      final backBtn = find.byKey(const Key('provider_completion_btn_back'));
      expect(backBtn, findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);

      // Pending Verification badge with amber dot and text
      expect(find.text('PENDING VERIFICATION'), findsOneWidget);
      final badgeText = tester.widget<Text>(find.text('PENDING VERIFICATION'));
      expect(badgeText.style?.color, const Color(0xFFD97706));
    });

    testWidgets('9. UI Match: Summary card renders unified container with circular mint icon containers and green task percentage',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompletionReportScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            preloadedReport: testReport,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Icons matching reference screenshot
      expect(find.byIcon(Icons.access_time_filled_rounded), findsOneWidget);
      expect(find.byIcon(Icons.groups_rounded), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      // Tasks percentage value is styled with emerald green
      final tasksText = tester.widget<Text>(find.byKey(const Key('provider_completion_tasks')));
      expect(tasksText.data, '100%');
      expect(tasksText.style?.color, const Color(0xFF0D9488));
    });

    testWidgets('10. UI Match: Screen renders without overflow across multiple mobile screen sizes',
        (tester) async {
      final repo = MockCompletionReportRepository(
        project: testProject,
        report: testReport,
      );

      final screenSizes = [
        const Size(320, 640),  // Small mobile
        const Size(375, 812),  // Standard iPhone
        const Size(412, 915),  // Large Android
      ];

      for (final size in screenSizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderCompletionReportScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              preloadedReport: testReport,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('COMPLETION REPORT'), findsOneWidget);
        expect(find.byKey(const Key('provider_btn_submit_verification')), findsOneWidget);
      }

      tester.view.resetPhysicalSize();
    });
  });
}
