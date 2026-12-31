import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixora_provider/provider/models/provider_job_item_model.dart';
import 'package:fixora_provider/provider/repositories/provider_jobs_repository.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_jobs_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_job_details_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_confirm_availability_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_project_assigned_screen.dart';
import 'package:fixora_provider/provider/widgets/amazon_promo_banner.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockProviderJobsRepository implements IProviderJobsRepository {
  final List<ProviderJobItemModel> jobs;
  bool confirmCalled = false;
  bool declineCalled = false;
  String? declinedJobId;

  MockProviderJobsRepository({required this.jobs});

  @override
  Future<List<ProviderJobItemModel>> getAvailableJobs({
    String? category,
    int page = 1,
    int limit = 20,
  }) async {
    if (category != null && category.isNotEmpty && category != 'All') {
      return jobs
          .where(
            (j) =>
                j.serviceCategory.toLowerCase() == category.toLowerCase() ||
                j.categoryTag.toLowerCase() == category.toLowerCase(),
          )
          .toList();
    }
    return jobs;
  }

  @override
  Future<ProviderJobItemModel?> getJobDetails(String jobId) async {
    return jobs.firstWhere((j) => j.id == jobId);
  }

  @override
  Future<bool> confirmJobAvailability({
    required String jobId,
    required DateTime startDate,
    required String estimatedCompletion,
    String? notes,
  }) async {
    confirmCalled = true;
    return true;
  }

  @override
  Future<bool> declineJob(String jobId, {String? reason}) async {
    declineCalled = true;
    declinedJobId = jobId;
    return true;
  }
}

void main() {
  const testJob = ProviderJobItemModel(
    id: 'test_job_1',
    title: 'Expert Plumbing',
    categoryTag: 'Plumber',
    serviceCategory: 'Plumbing',
    rateText: '\$45 /visit',
    rating: 4.5,
    reviewsCount: 120,
    estimatedValue: 1200.0,
    currencySymbol: '£',
    clientName: 'ABC Hotel Group & Suites',
    clientInitials: 'AH',
    clientVerified: true,
    clientRating: 4.9,
    clientContractsCount: 12,
    durationText: '5 Days',
    durationSubtitle: 'Night shift',
    locationCity: 'London',
    locationDistrict: 'E14 District',
    scheduleDateTimeText: '12 Aug 2026 • 20:00 BST',
    scheduleSubtitle: '5-Night Shift Window (Access Pass Ready)',
    scopeUpdatedText: 'Updated 1h ago',
    scopeDescription: 'Test scope description for deep office cleaning.',
    floorAreaText: '18,500 sq ft',
    recurrenceText: 'Bi-weekly',
    prerequisites: [
      JobPrerequisite(
        title: 'Industrial Grade Vacuums',
        subtitle: 'HEPA dry & wet extraction',
      ),
    ],
    documents: [
      JobDocument(
        title: 'FloorPlan_SanitaryZones.pdf',
        sizeAndType: '4.8 MB • Schematic',
      ),
    ],
  );

  group('Provider 4-Step Jobs Flow Widget Tests', () {
    testWidgets('Amazon promo banner invokes optional tap callback', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: AmazonPromoBanner(onTap: () => tapped = true),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('amazon_promo_banner')));

      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Screen 1 (ProviderJobsScreen) renders jobs, filter chips, and bottom nav',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final mockRepo = MockProviderJobsRepository(jobs: [testJob]);

        await tester.pumpWidget(
          MaterialApp(home: ProviderJobsScreen(repository: mockRepo)),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_jobs_back_button')),
          findsOneWidget,
        );
        expect(
          find.text('Jobs'),
          findsNWidgets(2),
        ); // Top bar title and bottom nav label
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Plumbing'), findsOneWidget);
        expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
        expect(find.text('Sponsored'), findsOneWidget);
        expect(
          find.text('Grow Your Business\nwith Amazon Ads'),
          findsOneWidget,
        );
        expect(find.text('Reach more customers'), findsOneWidget);
        expect(find.text('Start Advertising'), findsOneWidget);
        expect(find.text('Expert Plumbing'), findsOneWidget);
        expect(find.text('£1,200'), findsOneWidget);
        expect(find.text('Book Now'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Verify bottom nav is present with Jobs tab selected
        expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
      },
    );

    testWidgets(
      'Screen 2 (ProviderJobDetailsScreen) renders all detail cards and metric row',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final mockRepo = MockProviderJobsRepository(jobs: [testJob]);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderJobDetailsScreen(
              jobId: testJob.id,
              jobModel: testJob,
              repository: mockRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Job Details'), findsOneWidget);
        expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
        expect(find.text('Sponsored'), findsOneWidget);
        expect(
          find.text('Grow Your Business\nwith Amazon Ads'),
          findsOneWidget,
        );
        expect(find.text('Reach more customers'), findsOneWidget);
        expect(find.text('Start Advertising'), findsOneWidget);
        expect(find.text('Commercial Facility'), findsOneWidget);
        expect(find.text('ABC Hotel Group & Suites'), findsOneWidget);
        expect(find.text('EST. VALUE'), findsOneWidget);
        expect(find.text('DURATION'), findsOneWidget);
        expect(find.text('LOCATION'), findsOneWidget);
        expect(find.text('PROJECT SCOPE'), findsOneWidget);
        expect(find.text('18,500 sq ft'), findsOneWidget);
        expect(find.text('Bi-weekly'), findsOneWidget);
        expect(find.text('PREREQUISITES'), findsOneWidget);
        expect(find.text('All Met'), findsOneWidget);
        expect(find.text('Decline'), findsOneWidget);
        expect(find.text('Accept & Submit'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Screen 3 (ProviderConfirmAvailabilityScreen) validates and submits confirmation',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final mockRepo = MockProviderJobsRepository(jobs: [testJob]);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderConfirmAvailabilityScreen(
              job: testJob,
              repository: mockRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Confirm Availability'), findsOneWidget);
        expect(find.text('PROJECT DETAILS'), findsOneWidget);
        expect(find.text('Job Accepted'), findsOneWidget);
        expect(find.text('Project Value'), findsOneWidget);
        expect(find.text('Estimated Completion'), findsOneWidget);
        expect(find.text('Additional Notes'), findsOneWidget);
        expect(find.text('Send Confirmation'), findsOneWidget);

        await tester.tap(find.byKey(const Key('provider_confirm_send_button')));
        await tester.pumpAndSettle();

        // Navigated to Screen 4 (Project Assigned)
        expect(find.text('Project Assigned'), findsOneWidget);
        expect(find.text('View Project'), findsOneWidget);
        expect(find.text('Back to Dashboard'), findsOneWidget);
        expect(mockRepo.confirmCalled, isTrue);
      },
    );

    testWidgets(
      'Screen 4 (ProviderProjectAssignedScreen) displays summary card with client and dates',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderProjectAssignedScreen(
              job: testJob,
              startDate: DateTime(2026, 8, 12),
              completion: '5 Days',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Project Assigned'), findsOneWidget);
        expect(find.text('PROJECT NAME'), findsOneWidget);
        expect(find.text('CLIENT'), findsOneWidget);
        expect(find.text('START DATE'), findsOneWidget);
        expect(find.text('COMPLETION'), findsOneWidget);
        expect(find.text('12 Aug 2026'), findsOneWidget);
        expect(find.text('5 Days'), findsOneWidget);
        expect(find.text('View Project'), findsOneWidget);
        expect(find.text('Back to Dashboard'), findsOneWidget);
      },
    );

    testWidgets(
      'Screen 2 (ProviderJobDetailsScreen) Decline calls repository declineJob API',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final mockRepo = MockProviderJobsRepository(jobs: [testJob]);

        await tester.pumpWidget(
          MaterialApp(
            home: ProviderJobDetailsScreen(
              jobId: testJob.id,
              jobModel: testJob,
              repository: mockRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('provider_job_details_decline_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('provider_job_details_confirm_decline_button')),
        );
        await tester.pumpAndSettle();

        expect(mockRepo.declineCalled, isTrue);
        expect(mockRepo.declinedJobId, testJob.id);
      },
    );
  });
}
