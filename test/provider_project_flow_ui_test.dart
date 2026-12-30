import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixora_provider/provider/models/provider_execution_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/screens/payments/provider_request_payment_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_live_work_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/widgets/amazon_promo_banner.dart';

class _MockProjectRepo implements IProviderProjectRepository {
  final ProviderProjectModel project;
  _MockProjectRepo(this.project);

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async =>
      project;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockExecutionRepo implements IProviderExecutionRepository {
  final ProviderProjectModel project;
  _MockExecutionRepo(this.project);

  @override
  Future<ProviderProjectModel> getProject(String projectId) async => project;

  @override
  Future<ProviderWorkSessionModel?> getActiveSession(String projectId) async =>
      ProviderWorkSessionModel(
        sessionId: 'SES-1',
        projectId: projectId,
        startedAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      );

  @override
  Future<List<ProviderProjectActivityModel>> getActivities(
    String projectId,
  ) async =>
      [
        ProviderProjectActivityModel(
          id: 'ACT-1',
          projectId: projectId,
          title: 'Uploaded 3 photos',
          description: 'Site documentation (Deep Clean)',
          timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
          type: 'photo',
        ),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final testProject = ProviderProjectModel(
    id: 'FX-1025',
    title: 'Commercial Deep Office Cleaning',
    clientName: 'ABC Business Centre Ltd',
    siteLocation: '124 Victoria St, London, SW1E 5JL',
    serviceCategory: 'Commercial Cleaning',
    agreedValue: 1500.0,
    currency: 'GBP',
    status: ProviderProjectStatus.upcoming,
    startDate: DateTime(2026, 8, 7, 8, 30),
    description: 'Specialized sanitization & carpet treatment',
  );

  group('Provider Project Overview, Live Work & Request Payment UI Tests', () {
    testWidgets(
      'Project Overview renders AmazonPromoBanner, summary card, client card, and Start Work CTA without overflow at 392x850',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderProjectDetailsScreen(
              projectId: testProject.id,
              preloadedModel: testProject,
              repository: _MockProjectRepo(testProject),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PROVIDER PORTAL'), findsOneWidget);
        expect(find.text('Project Overview'), findsOneWidget);
        expect(find.byType(AmazonPromoBanner), findsOneWidget);
        expect(find.text('SCHEDULED'), findsOneWidget);
        expect(find.text('ID: FX-1025'), findsOneWidget);
        expect(find.text('£1500.00'), findsOneWidget);
        expect(find.text('Commercial Deep Office Cleaning'), findsOneWidget);
        expect(find.text('ABC Business Centre Ltd'), findsOneWidget);
        expect(find.text('REQUIRED DOCUMENTS & PROTOCOLS'), findsOneWidget);
        expect(find.text('SITE PRE-INSPECTION PHOTOS'), findsOneWidget);
        expect(find.text('Start Work'), findsOneWidget);
      },
    );

    testWidgets(
      'Live Work renders session timer, 2x2 quick actions, recent activity, and Complete Work CTA without overflow at 392x850',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderLiveWorkScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              repository: _MockExecutionRepo(testProject),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SESSION TIME'), findsOneWidget);
        expect(find.text('Upload Photos'), findsOneWidget);
        expect(find.text('Add Notes'), findsOneWidget);
        expect(find.text('Add Materials'), findsOneWidget);
        expect(find.text('Report Issue'), findsOneWidget);
        expect(find.text('Complete Work'), findsOneWidget);
      },
    );

    testWidgets(
      'Request Payment renders AmazonPromoBanner, breakdown, invoice details, and Request Payment CTA without overflow at 392x850',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderRequestPaymentScreen(
              projectId: testProject.id,
              preloadedProject: testProject,
              executionRepo: _MockExecutionRepo(testProject),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AmazonPromoBanner), findsOneWidget);
        expect(find.text('Invoice Number'), findsOneWidget);
        expect(find.text('Request Payment'), findsWidgets);
      },
    );
  });
}
