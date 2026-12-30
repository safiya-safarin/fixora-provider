import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/jobs/provider_jobs_screen.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_start_job_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_rams_approval_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_projects_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockProjectsAuthRepository implements AuthRepository {
  @override
  Future<LoginResponse> login(
    dynamic request, {
    bool isProvider = false,
  }) async {
    return LoginResponse(
      success: true,
      message: 'Login successful',
      token: 'mock-provider-token',
      user: {'accountType': 'Provider', 'email': 'provider@fixora.co.uk'},
      accountType: 'Provider',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockProjectsNotificationRepository implements NotificationRepository {
  @override
  Future<dynamic> fetchNotifications({int page = 1, int limit = 50}) async => {
    'success': true,
    'data': [],
  };

  @override
  Future<int?> getDomesticUnreadCount() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestProviderProjectRepository implements IProviderProjectRepository {
  List<ProviderProjectModel> projects;
  bool shouldThrowError;
  String errorMessage;
  bool startJobShouldFail;

  TestProviderProjectRepository({
    this.projects = const [],
    this.shouldThrowError = false,
    this.errorMessage = 'Network connection failed',
    this.startJobShouldFail = false,
  });

  @override
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) async {
    if (shouldThrowError) {
      throw Exception(errorMessage);
    }
    switch (tab) {
      case ProviderProjectTab.all:
        return List.from(projects);
      case ProviderProjectTab.active:
        return projects
            .where(
              (p) =>
                  p.status == ProviderProjectStatus.inProgress ||
                  p.status == ProviderProjectStatus.onHold,
            )
            .toList();
      case ProviderProjectTab.upcoming:
        return projects
            .where((p) => p.status == ProviderProjectStatus.upcoming)
            .toList();
      case ProviderProjectTab.completed:
        return projects
            .where((p) => p.status == ProviderProjectStatus.completed)
            .toList();
    }
  }

  @override
  Future<ProviderProjectModel> getProjectDetails(String projectId) async {
    final match = projects.firstWhere((p) => p.id == projectId);
    return match;
  }

  @override
  Future<ProviderProjectModel> startJob(String projectId) async {
    if (startJobShouldFail) {
      throw Exception('Server failed to start job.');
    }
    final idx = projects.indexWhere((p) => p.id == projectId);
    if (idx != -1) {
      final updated = projects[idx].copyWith(
        status: ProviderProjectStatus.inProgress,
        progressPercentage: 10,
        startDate: DateTime.now(),
      );
      projects[idx] = updated;
      return updated;
    }
    throw Exception('Project not found');
  }

  @override
  Future<Map<String, int>> getProjectSummaryCounts() async {
    final inProgress = projects
        .where(
          (p) =>
              p.status == ProviderProjectStatus.inProgress ||
              p.status == ProviderProjectStatus.onHold,
        )
        .length;
    final upcoming = projects
        .where((p) => p.status == ProviderProjectStatus.upcoming)
        .length;
    final finished = projects
        .where((p) => p.status == ProviderProjectStatus.completed)
        .length;

    return {
      'inProgress': inProgress,
      'upcoming': upcoming,
      'finished': finished,
      'total': projects.length,
    };
  }
}

Widget buildTestApp({required Widget child}) {
  final notifRepo = MockProjectsNotificationRepository();
  final authRepo = MockProjectsAuthRepository();

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(authRepo, notifRepo),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sampleProjects = [
    ProviderProjectModel(
      id: 'PRJ-1',
      title: 'Office HVAC Maintenance',
      clientName: 'London Business Centre',
      siteLocation: 'London',
      status: ProviderProjectStatus.inProgress,
      startDate: DateTime(2023, 10, 24),
      serviceCategory: 'HVAC Services',
      progressPercentage: 65,
    ),
    ProviderProjectModel(
      id: 'PRJ-2',
      title: 'Commercial Plumbing Repair',
      clientName: 'Grand Hotel',
      siteLocation: 'Manchester',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2023, 10, 26, 9, 30),
      serviceCategory: 'Plumbing',
    ),
    ProviderProjectModel(
      id: 'PRJ-3',
      title: 'Office Electrical Inspection',
      clientName: 'Westfield Properties',
      siteLocation: 'London',
      status: ProviderProjectStatus.completed,
      completionDate: DateTime(2023, 10, 20),
      serviceCategory: 'Electrical',
      paymentStatus: ProviderPaymentStatus.paid,
    ),
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'mock-provider-token',
      'account_type': 'Provider',
      'user_name': 'Fixora Pro Services Ltd',
    });
    ProviderProjectRepository.clearSession();
  });

  group('Provider My Projects Screen Tests', () {
    testWidgets('Projects tab is active and navigation responds at 392 x 850', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectsScreen(
            repository: TestProviderProjectRepository(projects: sampleProjects),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final nav = tester.widget<ProviderBottomNavWidget>(
        find.byType(ProviderBottomNavWidget),
      );
      expect(nav.currentIndex, 2);

      final projectsTab = find.byKey(
        const Key('provider_bottom_nav_projects'),
      );
      final projectsLabel = tester.widget<Text>(
        find.descendant(of: projectsTab, matching: find.text('Projects')),
      );
      expect(projectsLabel.style?.color, const Color(0xFF0F766E));

      await tester.tap(projectsTab);
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProjectsScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_bottom_nav_jobs')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderJobsScreen), findsOneWidget);
      expect(
        tester
            .widget<ProviderBottomNavWidget>(
              find.byType(ProviderBottomNavWidget),
            )
            .currentIndex,
        1,
      );

      await tester.tap(find.byKey(const Key('provider_bottom_nav_profile')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProfileScreen), findsOneWidget);
    });

    testWidgets(
      '1. My Projects screen renders header with title and subtitle',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = TestProviderProjectRepository(projects: sampleProjects);

        await tester.pumpWidget(
          buildTestApp(child: ProviderProjectsScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        expect(find.text('My Projects'), findsOneWidget);
        expect(find.text('MASONBEES PRO'), findsOneWidget);
        expect(find.text('Live'), findsOneWidget);
        expect(
          find.text('Manage and track all service projects'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_btn_back_projects')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_btn_notifications_projects')),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
        expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
        expect(find.text('Start Advertising'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Amazon banner stays above project cards for every filter tab',
      (tester) async {
        tester.view.physicalSize = const Size(392, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderProjectsScreen(
              repository: TestProviderProjectRepository(
                projects: sampleProjects,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (final tabKey in [
          const Key('provider_tab_all'),
          const Key('provider_tab_active'),
          const Key('provider_tab_upcoming'),
          const Key('provider_tab_completed'),
        ]) {
          expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
          await tester.tap(find.byKey(tabKey));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('Header, tabs, banner, and cards scroll above fixed nav', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectsScreen(
            repository: TestProviderProjectRepository(projects: sampleProjects),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollView = find.byKey(
        const Key('provider_projects_scroll_view'),
      );
      final scrollable = find.descendant(
        of: scrollView,
        matching: find.byType(Scrollable),
      );
      final navigation = find.byType(ProviderBottomNavWidget);
      final initialNavigationTop = tester.getTopLeft(navigation).dy;

      expect(find.text('My Projects'), findsOneWidget);
      expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
      expect(find.byKey(const Key('provider_project_card_PRJ-1')), findsOneWidget);

      await tester.drag(find.text('My Projects'), const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        greaterThan(0),
      );
      expect(tester.getTopLeft(navigation).dy, initialNavigationTop);

      await tester.drag(
        find.byKey(const Key('amazon_promo_banner')),
        const Offset(0, -700),
      );
      await tester.pumpAndSettle();

      expect(find.text('Office Electrical Inspection'), findsOneWidget);
      expect(find.text('Electrical'), findsOneWidget);
      expect(
        tester.getBottomRight(
          find.byKey(const Key('provider_project_card_PRJ-3')),
        ).dy,
        lessThanOrEqualTo(initialNavigationTop),
      );
      expect(tester.getTopLeft(navigation).dy, initialNavigationTop);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Project cards match status-specific content at 392 x 850', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectsScreen(
            repository: TestProviderProjectRepository(projects: sampleProjects),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final banner = tester.getTopLeft(
        find.byKey(const Key('amazon_promo_banner')),
      );
      final activeCard = tester.getTopLeft(
        find.byKey(const Key('provider_project_card_PRJ-1')),
      );
      expect(banner.dy, lessThan(activeCard.dy));
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('London Business Centre • London'), findsOneWidget);
      expect(find.text('Due: Oct 24, 2023'), findsOneWidget);
      expect(find.text('Work Progress'), findsOneWidget);
      expect(find.text('65%'), findsOneWidget);
      expect(find.text('Update'), findsOneWidget);
      expect(find.text('HVAC Services'), findsOneWidget);
      final projectCard = tester.widget<Container>(
        find.byKey(const Key('provider_project_card_PRJ-1')),
      );
      final projectDecoration = projectCard.decoration! as BoxDecoration;
      expect(projectDecoration.borderRadius, BorderRadius.circular(24));
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('provider_tab_upcoming')));
      await tester.pumpAndSettle();
      expect(find.text('CONFIRMED'), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
      expect(find.text('Grand Hotel • Manchester'), findsOneWidget);
      expect(find.text('Oct 26, 2023 • 09:30 AM'), findsOneWidget);
      expect(find.text('Plumbing'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('provider_tab_completed')));
      await tester.pumpAndSettle();
      expect(find.text('Office Electrical Inspection'), findsOneWidget);
      expect(find.text('Westfield Properties • London'), findsOneWidget);
      expect(find.text('Completed on Oct 20, 2023'), findsOneWidget);
      expect(find.text('PAID'), findsOneWidget);
      expect(find.text('Electrical'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '2. Summary cards render actual project counts and tap selects corresponding tab',
      (tester) async {
        final repo = TestProviderProjectRepository(projects: sampleProjects);

        await tester.pumpWidget(
          buildTestApp(child: ProviderProjectsScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        // IN PROGRESS card
        expect(
          find.byKey(const Key('provider_summary_card_in_progress')),
          findsOneWidget,
        );
        expect(
          find.text('01'),
          findsNWidgets(3),
        ); // 1 in progress, 1 upcoming, 1 finished
        expect(find.text('In Progress'), findsWidgets);
        expect(find.text('Pending'), findsOneWidget);
        expect(find.text('Finished'), findsOneWidget);

        // Tap In Progress card -> selects Active tab
        await tester.tap(
          find.byKey(const Key('provider_summary_card_in_progress')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Office HVAC Maintenance'), findsOneWidget);
        expect(find.text('Commercial Plumbing Repair'), findsNothing);

        // Tap Upcoming card -> selects Upcoming tab
        await tester.tap(
          find.byKey(const Key('provider_summary_card_upcoming')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
        expect(find.text('Office HVAC Maintenance'), findsNothing);

        // Tap Finished card -> selects Completed tab
        await tester.tap(
          find.byKey(const Key('provider_summary_card_finished')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Office Electrical Inspection'), findsOneWidget);
        expect(find.text('Commercial Plumbing Repair'), findsNothing);
      },
    );

    testWidgets('3. Filter tabs switch views and preserve counts', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = TestProviderProjectRepository(projects: sampleProjects);

      await tester.pumpWidget(
        buildTestApp(child: ProviderProjectsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      // All tab shows all 3
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
      expect(find.text('Office Electrical Inspection'), findsOneWidget);

      // Switch to Active
      await tester.tap(find.byKey(const Key('provider_tab_active')));
      await tester.pumpAndSettle();
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsNothing);

      // Switch to Upcoming
      await tester.tap(find.byKey(const Key('provider_tab_upcoming')));
      await tester.pumpAndSettle();
      expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
      expect(find.text('Office HVAC Maintenance'), findsNothing);

      // Switch to Completed
      await tester.tap(find.byKey(const Key('provider_tab_completed')));
      await tester.pumpAndSettle();
      expect(find.text('Office Electrical Inspection'), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsNothing);
    });

    testWidgets(
      '4. Tapping a project card navigates to ProviderProjectDetailsScreen',
      (tester) async {
        final repo = TestProviderProjectRepository(projects: sampleProjects);

        await tester.pumpWidget(
          buildTestApp(child: ProviderProjectsScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final card = find.byKey(const Key('provider_project_card_PRJ-1'));
        expect(card, findsOneWidget);
        await tester.tap(card);
        await tester.pumpAndSettle();

        expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
        expect(find.text('Project Overview'), findsOneWidget);
        expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      },
    );

    testWidgets(
      '5. Start Job card action opens Project Details and requires readiness confirmation to start',
      (tester) async {
        final repo = TestProviderProjectRepository(
          projects: List.from(sampleProjects),
        );

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderProjectsScreen(
              initialTab: ProviderProjectTab.upcoming,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final startJobBtn = find.byKey(
          const Key('provider_btn_start_job_PRJ-2'),
        );
        expect(startJobBtn, findsOneWidget);
        await tester.tap(startJobBtn);
        await tester.pumpAndSettle();

        // Navigated to ProviderProjectDetailsScreen
        expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);

        // Tap Start Job on Project Details screen
        final detailStartBtn = find.byKey(
          const Key('provider_detail_btn_start_job'),
        );
        expect(detailStartBtn, findsOneWidget);
        await tester.tap(detailStartBtn);
        await tester.pumpAndSettle();

        // RAMS sign-off is required before the start confirmation.
        expect(find.byType(ProviderRamsApprovalScreen), findsOneWidget);
        expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
        await tester.tap(find.byKey(const Key('provider_rams_submit_button')));
        await tester.pumpAndSettle();

        // Navigated to ProviderStartJobScreen (Readiness checks)
        expect(find.byType(ProviderStartJobScreen), findsOneWidget);

        // Confirm readiness checks
        await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_tools')),
        );
        await tester.tap(
          find.byKey(const Key('provider_start_job_checkbox_details')),
        );
        await tester.pumpAndSettle();

        // Submit Start Job
        await tester.tap(
          find.byKey(const Key('provider_start_job_btn_submit')),
        );
        await tester.pumpAndSettle();

        expect(
          repo.projects.firstWhere((p) => p.id == 'PRJ-2').status,
          equals(ProviderProjectStatus.inProgress),
        );
      },
    );

    testWidgets('6. Direct card tap opens ProviderProjectDetailsScreen', (
      tester,
    ) async {
      final repo = TestProviderProjectRepository(
        projects: List.from(sampleProjects),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectsScreen(
            initialTab: ProviderProjectTab.upcoming,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cardFinder = find.byKey(const Key('provider_project_card_PRJ-2'));
      expect(cardFinder, findsOneWidget);
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('7. Empty states display correct message for each tab', (
      tester,
    ) async {
      final repo = TestProviderProjectRepository(projects: []);

      await tester.pumpWidget(
        buildTestApp(child: ProviderProjectsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_projects_empty_all')),
        findsOneWidget,
      );
      expect(find.text('No projects found'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_tab_active')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('provider_projects_empty_active')),
        findsOneWidget,
      );
      expect(find.text('No active projects in progress'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_tab_upcoming')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('provider_projects_empty_upcoming')),
        findsOneWidget,
      );
      expect(find.text('No upcoming projects scheduled'), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_tab_completed')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('provider_projects_empty_completed')),
        findsOneWidget,
      );
      expect(find.text('No completed projects'), findsOneWidget);
    });

    testWidgets(
      '8. API error state displays retry button and recovers on tap',
      (tester) async {
        final repo = TestProviderProjectRepository(
          projects: sampleProjects,
          shouldThrowError: true,
          errorMessage: 'Network timeout',
        );

        await tester.pumpWidget(
          buildTestApp(child: ProviderProjectsScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Network timeout'), findsOneWidget);
        final retryBtn = find.byKey(const Key('provider_btn_retry_projects'));
        expect(retryBtn, findsOneWidget);

        // Clear error and tap retry
        repo.shouldThrowError = false;
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();

        expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      },
    );

    testWidgets('9. Existing Provider bottom navigation is preserved', (
      tester,
    ) async {
      final repo = TestProviderProjectRepository(projects: sampleProjects);

      await tester.pumpWidget(
        buildTestApp(child: ProviderProjectsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });

    testWidgets(
      '10. Provider Home Quick Action Projects opens ProviderProjectsScreen',
      (tester) async {
        final repo = TestProviderProjectRepository(projects: sampleProjects);

        await tester.pumpWidget(
          buildTestApp(child: ProviderHomeScreen(projectRepository: repo)),
        );
        await tester.pumpAndSettle();

        final projAction = find.byKey(const Key('provider_action_projects'));
        expect(projAction, findsOneWidget);
        await tester.tap(projAction);
        await tester.pumpAndSettle();

        expect(find.byType(ProviderProjectsScreen), findsOneWidget);
        expect(find.text('My Projects'), findsOneWidget);
      },
    );

    testWidgets(
      '11. Provider Home Quick Action Projects opens ProviderProjectsScreen on All tab',
      (tester) async {
        final repo = TestProviderProjectRepository(projects: sampleProjects);

        await tester.pumpWidget(
          buildTestApp(child: ProviderHomeScreen(projectRepository: repo)),
        );
        await tester.pumpAndSettle();

        final activeMetric = find.byKey(
          const Key('provider_action_projects'),
        );
        await tester.ensureVisible(activeMetric);
        expect(activeMetric, findsOneWidget);
        await tester.tap(activeMetric);
        await tester.pumpAndSettle();

        expect(find.byType(ProviderProjectsScreen), findsOneWidget);
        expect(find.text('Office HVAC Maintenance'), findsOneWidget);
        expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
      },
    );

    testWidgets(
      '12. Provider Home Upcoming Jobs See All opens ProviderProjectsScreen on Upcoming tab',
      (tester) async {
        final repo = TestProviderProjectRepository(projects: sampleProjects);

        await tester.pumpWidget(
          buildTestApp(child: ProviderHomeScreen(projectRepository: repo)),
        );
        await tester.pumpAndSettle();

        final viewAll = find.text('See All');
        await tester.ensureVisible(viewAll);
        await tester.tap(viewAll);
        await tester.pumpAndSettle();

        expect(find.byType(ProviderProjectsScreen), findsOneWidget);
        expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
        expect(find.text('Office HVAC Maintenance'), findsNothing);
      },
    );

    testWidgets('13. Notification bell is shown on My Projects screen', (
      tester,
    ) async {
      final repo = TestProviderProjectRepository(projects: sampleProjects);

      await tester.pumpWidget(
        buildTestApp(child: ProviderProjectsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_btn_notifications_projects')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
      expect(
        find.byKey(const Key('provider_btn_back_projects')),
        findsOneWidget,
      );
    });

    testWidgets('14. Provider authentication isolation is preserved', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_name', 'Domestic Client');
      await prefs.setString(
        'commercial_user_name',
        'Commercial Requester Corp',
      );

      final repo = TestProviderProjectRepository(projects: sampleProjects);

      await tester.pumpWidget(
        buildTestApp(child: ProviderProjectsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(prefs.getString('domestic_user_name'), 'Domestic Client');
      expect(
        prefs.getString('commercial_user_name'),
        'Commercial Requester Corp',
      );
      expect(prefs.getString('account_type'), 'Provider');
    });

    testWidgets('RAMS approval banner fits at 392 x 850 without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final ramsProject = ProviderProjectModel(
        id: 'RAMS-2026',
        title: 'Office Cleaning & Hygiene',
        clientName: 'ABC Hotel Group',
        siteLocation: 'HQ Level 3, London, EC2M 7PP',
        status: ProviderProjectStatus.upcoming,
        scheduledDateTime: DateTime(2026, 8, 12, 14),
        serviceCategory: 'Commercial Cleaning',
      );
      final repo = TestProviderProjectRepository(projects: [ramsProject]);
      await tester.pumpWidget(
        MaterialApp(
          home: ProviderRamsApprovalScreen(
            projectId: ramsProject.id,
            project: ramsProject,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RAMS DOCUMENTS'), findsOneWidget);
      expect(find.text('WORKER SIGN-OFF'), findsOneWidget);
      expect(find.text('Office Cleaning & Hygiene'), findsOneWidget);
      expect(find.text('ABC Hotel Group • HQ Level 3, London, EC2M 7PP'), findsOneWidget);
      expect(find.text('12 August 2026 • 2:00 PM'), findsOneWidget);
      expect(find.text('RA-2026 Hazard Assessment'), findsOneWidget);
      expect(find.text('MS-2026 Method Statement'), findsOneWidget);
      expect(find.text('Site Briefing & Fire Evacuation'), findsOneWidget);
      expect(find.text('UK RAMS & COSHH controls'), findsOneWidget);
      expect(find.text('Health & Safety Act 1974 compliance'), findsOneWidget);
      expect(find.text('David M. Miller  •  Signed & GPS Verified'), findsOneWidget);
      expect(
        find.textContaining('Locked until MasonBees Safety Desk approves'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
      expect(find.text('Submit RAMS & Request Start'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Provider Home displays Amazon banner without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHomeScreen(
            projectRepository: TestProviderProjectRepository(
              projects: sampleProjects,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('amazon_promo_banner')), findsOneWidget);
      expect(find.text('Grow Your Business\nwith Amazon Ads'), findsOneWidget);
      expect(find.text('Start Advertising'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
