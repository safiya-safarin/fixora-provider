import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/screens/payments/provider_payment_status_screen.dart';
import 'package:fixora_provider/provider/screens/payments/provider_request_payment_screen.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockPaymentRepository implements IProviderExecutionRepository {
  final ProviderProjectModel project;
  bool requestPaymentCalled = false;
  ProviderPaymentRequestModel? lastRequest;

  MockPaymentRepository({required this.project});

  @override
  Future<ProviderProjectModel> getProject(String projectId) async => project;

  @override
  Future<ProviderWorkSessionModel> startWork(String projectId) async =>
      throw UnimplementedError();

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async =>
      null;

  @override
  Future<ProviderProjectActivityModel> uploadPhoto(
    String projectId,
    String filePath,
  ) async => throw UnimplementedError();

  @override
  Future<ProviderProjectActivityModel> addNote(
    String projectId,
    String note,
  ) async => throw UnimplementedError();

  @override
  Future<ProviderProjectMaterialModel> addMaterial(
    String projectId,
    ProviderProjectMaterialModel material,
  ) async => material;

  @override
  Future<ProviderProjectActivityModel> reportIssue(
    String projectId,
    String title,
    String description,
  ) async => throw UnimplementedError();

  @override
  Future<List<ProviderProjectActivityModel>> getActivities(
    String projectId,
  ) async => [];

  @override
  Future<ProviderCompletionReportModel> completeWork(String projectId) async =>
      throw UnimplementedError();

  @override
  Future<ProviderCompletionReportModel> getCompletionReport(
    String projectId,
  ) async => throw UnimplementedError();

  @override
  Future<ProviderCompletionReportModel> submitVerification(
    String projectId,
    ProviderCompletionReportModel report,
  ) async => report;

  @override
  Future<ProviderPaymentStatusModel> requestPayment(
    ProviderPaymentRequestModel request,
  ) async {
    requestPaymentCalled = true;
    lastRequest = request;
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
  Future<ProviderPaymentStatusModel> getPaymentStatus(String projectId) async =>
      ProviderPaymentStatusModel(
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testProject = ProviderProjectModel(
    id: 'FX-1025',
    title: 'ABC Business Centre',
    clientName: 'ABC Business Centre Ltd.',
    siteLocation: '124 Victoria St, London, SW1E 5JL',
    status: ProviderProjectStatus.completed,
    serviceCategory: 'Commercial Cleaning',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 4 – ProviderRequestPaymentScreen Tests', () {
    testWidgets('1. Header renders title and subtitle', (tester) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockPaymentRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderRequestPaymentScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_payment_request_btn_back')),
        findsOneWidget,
      );
      expect(find.text('Request Payment'), findsWidgets);
      expect(
        find.text('Submit your payment request for the completed project.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
      expect(find.text('Start Advertising'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '2. Project summary card renders title, category, and evaluation approved badge',
      (tester) async {
        final repo = MockPaymentRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderRequestPaymentScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              executionRepo: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_payment_project_title')),
          findsOneWidget,
        );
        expect(find.text('ABC Business Centre'), findsOneWidget);
        expect(find.text('Commercial Cleaning'), findsOneWidget);
        expect(find.text('EVALUATION APPROVED'), findsOneWidget);
        expect(find.text('ABC Business Centre Ltd.'), findsOneWidget);
      },
    );

    testWidgets(
      '3. Payment breakdown card displays total, advance, and remaining balance',
      (tester) async {
        final repo = MockPaymentRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderRequestPaymentScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              executionRepo: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_text_total_amount')),
          findsOneWidget,
        );
        expect(find.text('£1,500.00'), findsWidgets);
        expect(
          find.byKey(const Key('provider_text_advance_received')),
          findsOneWidget,
        );
        expect(find.text('- £900.00'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_text_remaining_balance')),
          findsOneWidget,
        );
        expect(find.text('£600.00'), findsWidgets);
      },
    );

    testWidgets(
      '4. Invoice details inputs support invoice number, date picker, and description',
      (tester) async {
        final repo = MockPaymentRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderRequestPaymentScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              executionRepo: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final invoiceNumField = find.byKey(
          const Key('provider_input_invoice_number'),
        );
        expect(invoiceNumField, findsOneWidget);
        expect(find.text('INV-2026-001'), findsOneWidget);

        final datePickerField = find.byKey(
          const Key('provider_input_invoice_date'),
        );
        expect(datePickerField, findsOneWidget);
        expect(find.text('Nov 10, 2026'), findsOneWidget);

        final descField = find.byKey(
          const Key('provider_input_payment_description'),
        );
        expect(descField, findsOneWidget);
        await tester.enterText(descField, 'Completed deep clean services');
        await tester.pumpAndSettle();
      },
    );

    testWidgets('5. Invoice PDF upload and removal works cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockPaymentRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderRequestPaymentScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            executionRepo: repo,
            filePickerOverride: () async => FilePickerResult([
              PlatformFile(
                name: 'INV-2026-001.pdf',
                size: 2048,
                path: '/tmp/INV-2026-001.pdf',
              ),
            ]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final uploadBox = find.byKey(const Key('provider_upload_invoice_box'));
      expect(uploadBox, findsOneWidget);

      await tester.tap(uploadBox);
      await tester.pumpAndSettle();

      expect(find.text('INV-2026-001.pdf'), findsOneWidget);

      // Remove invoice
      final removeBtn = find.byKey(const Key('provider_btn_remove_invoice'));
      expect(removeBtn, findsOneWidget);

      await tester.tap(removeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Tap to upload or drag and drop'), findsOneWidget);
    });

    testWidgets('6. Validation error surfaces if invoice number is cleared', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockPaymentRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderRequestPaymentScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_invoice_number')),
        '',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('provider_btn_submit_payment_request')),
      );
      await tester.pumpAndSettle();

      expect(repo.requestPaymentCalled, isFalse);
      expect(find.text('Please enter a valid invoice number.'), findsOneWidget);
    });

    testWidgets(
      '7. Valid submission calls requestPayment and navigates to ProviderPaymentStatusScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = MockPaymentRepository(project: testProject);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderRequestPaymentScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              executionRepo: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('provider_btn_submit_payment_request')),
        );
        await tester.pumpAndSettle();

        expect(repo.requestPaymentCalled, isTrue);
        expect(repo.lastRequest?.invoiceNumber, equals('INV-2026-001'));
        expect(find.byType(ProviderPaymentStatusScreen), findsOneWidget);
      },
    );

    testWidgets('8. Preserves existing Provider bottom navigation', (
      tester,
    ) async {
      final repo = MockPaymentRepository(project: testProject);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderRequestPaymentScreen(
            projectId: testProject.id,
            preloadedProject: testProject,
            executionRepo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });
  });
}
