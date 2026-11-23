import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/screens/payments/provider_payment_status_screen.dart';
import 'package:fixora_provider/provider/screens/payments/provider_request_payment_screen.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_completion_report_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_live_work_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_execution_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';

class FlowTestExecutionRepository implements IProviderExecutionRepository {
  final ProviderProjectModel project;
  ProviderWorkSessionModel? activeSession;
  final List<ProviderProjectActivityModel> activities = [];
  ProviderCompletionReportModel? completionReport;
  ProviderPaymentStatusModel? paymentStatus;

  FlowTestExecutionRepository({required this.project});

  @override
  Future<ProviderProjectModel> getProject(String projectId) async => project;

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async {
    activeSession = ProviderWorkSessionModel(
      projectId: projectId,
      sessionId: 'SES-FLOW-01',
      startedAt: DateTime.now().subtract(const Duration(hours: 1)),
      sessionLocation: '124 Victoria St, London, SW1E 5JL',
    );
    return activeSession!;
  }

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async =>
      activeSession;

  @override
  Future<ProviderProjectActivityModel> uploadPhoto(
      String projectId, String filePath) async {
    final act = ProviderProjectActivityModel(
      id: 'ACT-PHOTO',
      projectId: projectId,
      title: 'Photo uploaded',
      timestamp: DateTime.now(),
      type: 'photo',
    );
    activities.insert(0, act);
    return act;
  }

  @override
  Future<ProviderProjectActivityModel> addNote(
      String projectId, String note) async {
    final act = ProviderProjectActivityModel(
      id: 'ACT-NOTE',
      projectId: projectId,
      title: 'Note added',
      description: note,
      timestamp: DateTime.now(),
      type: 'note',
    );
    activities.insert(0, act);
    return act;
  }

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
      activities;

  @override
  Future<ProviderCompletionReportModel> completeWork(String projectId) async {
    completionReport = ProviderCompletionReportModel(
      projectId: projectId,
      durationText: '1h 00m',
      teamCount: 3,
      tasksPercentage: 100,
      providerNotes: 'Full deep clean completed as per requirements.',
      submittedAt: DateTime.now(),
      status: 'pending_verification',
    );
    return completionReport!;
  }

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(
          String projectId) async =>
      completionReport ?? completeWork(projectId);

  @override
  Future<ProviderCompletionReportModel> submitVerification(
      String projectId, ProviderCompletionReportModel report) async {
    completionReport = report;
    return report;
  }

  @override
  Future<ProviderPaymentStatusModel> requestPayment(
      ProviderPaymentRequestModel request) async {
    paymentStatus = ProviderPaymentStatusModel(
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
    return paymentStatus!;
  }

  @override
  Future<ProviderPaymentStatusModel> getPaymentStatus(
          String projectId) async =>
      paymentStatus!;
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

  group('Complete Provider Project Execution & Payment Flow Tests', () {
    testWidgets(
        'End-to-End Workflow: Project Overview -> Start Work -> Live Session -> Complete Work -> Completion Report -> Submit Verification -> Request Payment -> Payment Status',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = FlowTestExecutionRepository(project: testProject);

      // 1. Start on Screen 1: ProviderProjectExecutionScreen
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

      expect(find.byType(ProviderProjectExecutionScreen), findsOneWidget);
      expect(find.text('ABC Business Centre'), findsOneWidget);

      // 2. Tap Start Work -> Navigates to Screen 2: ProviderLiveWorkScreen
      await tester.tap(find.byKey(const Key('provider_execution_btn_start_work')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderLiveWorkScreen), findsOneWidget);
      expect(find.byKey(const Key('provider_live_session_timer')), findsOneWidget);

      // 3. Tap Complete Work -> Confirm dialog -> Navigates to Screen 3: ProviderCompletionReportScreen
      await tester.tap(find.byKey(const Key('provider_btn_complete_work')));
      await tester.pumpAndSettle();

      expect(find.text('Complete Work?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('provider_dialog_confirm_complete')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderCompletionReportScreen), findsOneWidget);
      expect(find.text('COMPLETION REPORT'), findsOneWidget);

      // 4. Tap Submit for Verification -> Navigates to Screen 4: ProviderRequestPaymentScreen
      await tester.tap(find.byKey(const Key('provider_btn_submit_verification')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRequestPaymentScreen), findsOneWidget);
      expect(find.text('Request Payment'), findsWidgets);

      // 5. Tap Request Payment -> Navigates to Screen 5: ProviderPaymentStatusScreen
      await tester.tap(find.byKey(const Key('provider_btn_submit_payment_request')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPaymentStatusScreen), findsOneWidget);
      expect(find.text('Payment Status'), findsOneWidget);
      expect(find.text('Processing Timeline'), findsOneWidget);
      expect(find.text('PAYMENT SUMMARY'), findsOneWidget);
    });
  });
}
