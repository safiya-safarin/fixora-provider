import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_job_item_model.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/repositories/provider_jobs_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/screens/auth/provider_login_screen.dart';
import 'package:fixora_provider/provider/screens/auth/provider_signup_screen.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_confirm_availability_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_job_details_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_jobs_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_project_assigned_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';

class _MockAuthRepo implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockNotifRepo implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockJobsRepo implements IProviderJobsRepository {
  final List<ProviderJobItemModel> jobs;
  _MockJobsRepo(this.jobs);

  @override
  Future<List<ProviderJobItemModel>> getAvailableJobs({
    String? category,
    int page = 1,
    int limit = 20,
  }) async =>
      jobs;

  @override
  Future<ProviderJobItemModel?> getJobDetails(String jobId) async => jobs.first;

  @override
  Future<bool> confirmJobAvailability({
    required String jobId,
    required DateTime startDate,
    required String estimatedCompletion,
    String? notes,
  }) async =>
      true;

  @override
  Future<bool> declineJob(String jobId, {String? reason}) async => true;
}

class _MockProjectRepo implements IProviderProjectRepository {
  final ProviderProjectModel project;
  _MockProjectRepo(this.project);

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async =>
      project;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrapResponsive(Widget child, {double textScale = 1.25}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(_MockAuthRepo(), _MockNotifRepo()),
      ),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(_MockNotifRepo()),
      ),
    ],
    child: MaterialApp(
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: widget!,
      ),
      home: child,
    ),
  );
}

void main() {
  const sampleJob = ProviderJobItemModel(
    id: 'job_1',
    title: 'Commercial Deep Office Cleaning & Sanitization',
    categoryTag: 'Cleaner',
    serviceCategory: 'Cleaning',
    rateText: '\$55 /session',
    rating: 4.9,
    reviewsCount: 120,
    estimatedValue: 1500.0,
    currencySymbol: '£',
    clientName: 'ABC Business Centre & Suites Ltd',
    clientInitials: 'AB',
    scopeDescription: 'Full 5-floor commercial deep cleaning.',
  );

  final sampleProject = ProviderProjectModel(
    id: 'FX-1025',
    title: 'Commercial Deep Office Cleaning & Sanitization',
    clientName: 'ABC Business Centre Ltd',
    siteLocation: '124 Victoria St, London, SW1E 5JL',
    serviceCategory: 'Commercial Cleaning',
    agreedValue: 1500.0,
    currency: 'GBP',
    status: ProviderProjectStatus.upcoming,
    startDate: DateTime(2026, 8, 7, 8, 30),
    description: 'Specialized sanitization & carpet treatment',
  );

  group('Responsive Audit at 360x800 with 1.25x textScaler', () {
    testWidgets('ProviderLoginScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_wrapResponsive(const ProviderLoginScreen()));
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderSignupScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_wrapResponsive(const ProviderSignupScreen()));
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderHomeScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_wrapResponsive(const ProviderHomeScreen()));
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderJobsScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _wrapResponsive(
          ProviderJobsScreen(repository: _MockJobsRepo([sampleJob])),
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderJobDetailsScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _wrapResponsive(
          ProviderJobDetailsScreen(
            jobId: sampleJob.id,
            jobModel: sampleJob,
            repository: _MockJobsRepo([sampleJob]),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderConfirmAvailabilityScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _wrapResponsive(
          ProviderConfirmAvailabilityScreen(
            job: sampleJob,
            repository: _MockJobsRepo([sampleJob]),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderProjectAssignedScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _wrapResponsive(
          ProviderProjectAssignedScreen(
            job: sampleJob,
            startDate: DateTime(2026, 8, 12),
            completion: '5 Days',
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderProjectDetailsScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _wrapResponsive(
          ProviderProjectDetailsScreen(
            projectId: sampleProject.id,
            preloadedModel: sampleProject,
            repository: _MockProjectRepo(sampleProject),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('ProviderProfileScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_wrapResponsive(const ProviderProfileScreen()));
      await tester.pumpAndSettle();
    });
  });
}
