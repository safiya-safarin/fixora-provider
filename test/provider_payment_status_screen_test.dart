import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/screens/payments/provider_payment_status_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_help_support_screen.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockPaymentStatusRepository implements IProviderExecutionRepository {
  final ProviderPaymentStatusModel status;

  MockPaymentStatusRepository({required this.status});

  @override
  Future<ProviderProjectModel> getProject(String projectId) async =>
      throw UnimplementedError();

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async =>
      throw UnimplementedError();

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
      throw UnimplementedError();

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(
          String projectId) async =>
      throw UnimplementedError();

  @override
  Future<ProviderCompletionReportModel> submitVerification(
          String projectId, ProviderCompletionReportModel report) async =>
      report;

  @override
  Future<ProviderPaymentStatusModel> requestPayment(
          ProviderPaymentRequestModel request) async =>
      status;

  @override
  Future<ProviderPaymentStatusModel> getPaymentStatus(String projectId) async =>
      status;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testStatus = ProviderPaymentStatusModel(
    projectId: 'FX-1025',
    projectName: 'ABC Business Centre',
    invoiceNumber: 'INV-2026-001',
    requestDate: DateTime(2026, 11, 10),
    amountRequested: 600.0,
    totalProjectAmount: 1500.0,
    advanceReceived: 900.0,
    remainingPayment: 600.0,
    status: 'Pending',
    timeline: [
      ProviderTimelineStageModel(
        title: 'Work Completed',
        subtitle: 'Verified by Site Supervisor',
        date: DateTime(2026, 10, 28),
        stageStatus: 'completed',
      ),
      ProviderTimelineStageModel(
        title: 'Evaluation Approved',
        subtitle: 'Quality check passed',
        date: DateTime(2026, 11, 2),
        stageStatus: 'completed',
      ),
      ProviderTimelineStageModel(
        title: 'Payment Requested',
        subtitle: 'Invoice submitted for processing',
        date: DateTime(2026, 11, 10),
        stageStatus: 'completed',
      ),
      const ProviderTimelineStageModel(
        title: 'Payment Processing',
        subtitle: 'Awaiting Treasury department release',
        stageStatus: 'inProgress',
      ),
      const ProviderTimelineStageModel(
        title: 'Payment Received',
        subtitle: 'Funds credited to your account',
        stageStatus: 'pending',
      ),
    ],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 5 – ProviderPaymentStatusScreen Tests', () {
    testWidgets('1. Header renders back arrow, title, and subtitle',
        (tester) async {
      final repo = MockPaymentStatusRepository(status: testStatus);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentStatusScreen(
            projectId: testStatus.projectId,
            preloadedStatus: testStatus,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_payment_status_btn_back')),
          findsOneWidget);
      expect(find.text('Payment Status'), findsOneWidget);
      expect(find.text('Track your project payment'), findsOneWidget);
    });

    testWidgets('2. Status summary card renders Pending pill, project name, invoice, date, and amount',
        (tester) async {
      final repo = MockPaymentStatusRepository(status: testStatus);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentStatusScreen(
            projectId: testStatus.projectId,
            preloadedStatus: testStatus,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Payment Requested'), findsWidgets);
      expect(find.byKey(const Key('provider_status_project_name')),
          findsOneWidget);
      expect(find.text('ABC Business Centre'), findsOneWidget);
      expect(find.byKey(const Key('provider_status_invoice_number')),
          findsOneWidget);
      expect(find.text('INV-2026-001'), findsOneWidget);
      expect(find.byKey(const Key('provider_status_request_date')),
          findsOneWidget);
      expect(find.text('Nov 10, 2026'), findsOneWidget);
      expect(find.byKey(const Key('provider_status_amount_requested')),
          findsOneWidget);
      expect(find.text('£600.00'), findsWidgets);
    });

    testWidgets('3. Processing timeline renders all 5 stages', (tester) async {
      final repo = MockPaymentStatusRepository(status: testStatus);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentStatusScreen(
            projectId: testStatus.projectId,
            preloadedStatus: testStatus,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Processing Timeline'), findsOneWidget);
      expect(find.text('Work Completed'), findsOneWidget);
      expect(find.text('Evaluation Approved'), findsOneWidget);
      expect(find.text('Payment Processing'), findsOneWidget);
      expect(find.text('Payment Received'), findsOneWidget);
    });

    testWidgets('4. Payment summary box displays total, advance, and remaining payment',
        (tester) async {
      final repo = MockPaymentStatusRepository(status: testStatus);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentStatusScreen(
            projectId: testStatus.projectId,
            preloadedStatus: testStatus,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PAYMENT SUMMARY'), findsOneWidget);
      expect(find.text('£1,500.00'), findsOneWidget);
      expect(find.text('£900.00'), findsOneWidget);
      expect(find.text('Remaining Payment'), findsOneWidget);
    });

    testWidgets('5. Bottom action Invoice triggers invoice download notification',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockPaymentStatusRepository(status: testStatus);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentStatusScreen(
            projectId: testStatus.projectId,
            preloadedStatus: testStatus,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final invoiceBtn = find.byKey(const Key('provider_btn_download_invoice'));
      expect(invoiceBtn, findsOneWidget);

      await tester.tap(invoiceBtn);
      await tester.pump();

      expect(find.text('Downloading invoice INV-2026-001...'), findsOneWidget);
    });

    testWidgets('6. Bottom action Support navigates to ProviderHelpSupportScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockPaymentStatusRepository(status: testStatus);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentStatusScreen(
            projectId: testStatus.projectId,
            preloadedStatus: testStatus,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final supportBtn = find.byKey(const Key('provider_btn_payment_support'));
      expect(supportBtn, findsOneWidget);

      await tester.tap(supportBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHelpSupportScreen), findsOneWidget);
    });

    testWidgets('7. Preserves existing Provider bottom navigation',
        (tester) async {
      final repo = MockPaymentStatusRepository(status: testStatus);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentStatusScreen(
            projectId: testStatus.projectId,
            preloadedStatus: testStatus,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });
  });
}
