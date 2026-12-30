import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_rams_approval_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_start_job_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';

class MockDetailsProjectRepository implements IProviderProjectRepository {
  final ProviderProjectModel project;
  bool startJobCalled = false;

  MockDetailsProjectRepository(this.project);

  @override
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) async {
    return [project];
  }

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async {
    if (projectId == project.id) return project;
    throw Exception('Not found');
  }

  @override
  Future<ProviderProjectModel> startJob(String projectId) async {
    startJobCalled = true;
    return project.copyWith(
      status: ProviderProjectStatus.inProgress,
      progressPercentage: 15,
    );
  }

  @override
  Future<Map<String, int>> getProjectSummaryCounts() async {
    return {'inProgress': 1, 'upcoming': 0, 'finished': 0, 'total': 1};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'test-token',
    });
  });

  final testProject = ProviderProjectModel(
    id: 'PRJ-DETAIL-001',
    title: 'Office HVAC Maintenance',
    clientName: 'London Business Centre',
    siteLocation: '123 Baker Street, London',
    status: ProviderProjectStatus.upcoming,
    serviceCategory: 'HVAC Services',
    agreedValue: 1250.0,
    currency: 'USD',
    description: 'Quarterly comprehensive inspection and maintenance of rooftop chillers.',
    assignedTeamName: 'John Doe',
  );

  testWidgets('ProviderProjectDetailsScreen renders all project details fields', (tester) async {
    final repo = MockDetailsProjectRepository(testProject);

    await tester.pumpWidget(
      MaterialApp(
        home: ProviderProjectDetailsScreen(
          projectId: testProject.id,
          repository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Project Overview'), findsOneWidget);
    expect(find.byKey(const Key('provider_detail_project_title')), findsOneWidget);
    expect(find.text('Office HVAC Maintenance'), findsOneWidget);
    expect(find.byKey(const Key('provider_detail_client_name')), findsOneWidget);
    expect(find.text('London Business Centre'), findsOneWidget);
    expect(find.byKey(const Key('provider_detail_site_location')), findsOneWidget);
    expect(find.text('123 Baker Street, London'), findsOneWidget);
    expect(find.byKey(const Key('provider_detail_agreed_value')), findsOneWidget);
    expect(find.text('\$1250.00'), findsOneWidget);
    expect(find.text('Quarterly comprehensive inspection and maintenance of rooftop chillers.'), findsOneWidget);
  });

  testWidgets('Tapping Start Work navigates to ProviderRamsApprovalScreen and ProviderStartJobScreen', (tester) async {
    final repo = MockDetailsProjectRepository(testProject);

    await tester.pumpWidget(
      MaterialApp(
        home: ProviderProjectDetailsScreen(
          projectId: testProject.id,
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
  });

  testWidgets('Upcoming project allows Start Job and updates status', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final repo = MockDetailsProjectRepository(testProject);

    await tester.pumpWidget(
      MaterialApp(
        home: ProviderProjectDetailsScreen(
          projectId: testProject.id,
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
    final ramsBtn = find.byKey(const Key('provider_rams_submit_button'));
    await tester.ensureVisible(ramsBtn);
    await tester.tap(ramsBtn);
    await tester.pumpAndSettle();

    expect(find.byType(ProviderStartJobScreen), findsOneWidget);

    // Confirm both readiness checkboxes
    await tester.tap(find.byKey(const Key('provider_start_job_checkbox_tools')));
    await tester.tap(find.byKey(const Key('provider_start_job_checkbox_details')));
    await tester.pumpAndSettle();

    // Tap Start Job on ProviderStartJobScreen
    await tester.tap(find.byKey(const Key('provider_start_job_btn_submit')));
    await tester.pumpAndSettle();

    expect(repo.startJobCalled, isTrue);
    expect(find.text('IN PROGRESS'), findsWidgets);
  });
}

