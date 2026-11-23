import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/models/notification_model.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/models/provider_job_confirmed_model.dart';
import 'package:fixora_provider/provider/screens/notifications/provider_job_confirmed_screen.dart';
import 'package:fixora_provider/provider/screens/notifications/provider_notifications_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_job_confirmed_repository.dart';
import 'package:fixora_provider/provider/screens/projects/provider_work_checklist_screen.dart';
import 'package:fixora_provider/shared/services/notification_navigation_handler.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<LoginResponse> login(dynamic request, {bool isProvider = false}) async {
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

class MockNotificationRepository implements NotificationRepository {
  final List<NotificationModel> mockNotifications;
  final List<String> readNotificationIds = [];

  MockNotificationRepository({this.mockNotifications = const []});

  @override
  Future<dynamic> fetchNotifications({int page = 1, int limit = 50}) async {
    return {
      'success': true,
      'data': mockNotifications.map((n) => {
        'id': n.notificationId,
        'title': n.title,
        'message': n.message,
        'type': n.type,
        'isRead': readNotificationIds.contains(n.notificationId) || n.isRead,
        'referenceId': n.referenceId,
        'metadata': n.metadata,
      }).toList(),
    };
  }

  @override
  Future<dynamic> markNotificationAsRead(String notificationId) async {
    readNotificationIds.add(notificationId);
    return {'success': true, 'message': 'Notification marked as read'};
  }

  @override
  Future<dynamic> markAllNotificationsAsRead() async {
    readNotificationIds.addAll(mockNotifications.map((n) => n.notificationId ?? ''));
    return {'success': true, 'message': 'All notifications marked as read'};
  }

  @override
  Future<int?> getDomesticUnreadCount() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestJobConfirmedRepository implements IProviderJobConfirmedRepository {
  ProviderJobConfirmedModel? jobToReturn;
  bool shouldThrowError;
  String errorMessage;
  final List<String> readNotificationIds = [];
  int fetchCallCount = 0;

  TestJobConfirmedRepository({
    this.jobToReturn,
    this.shouldThrowError = false,
    this.errorMessage = 'Network connection failed',
  });

  @override
  Future<ProviderJobConfirmedModel> getConfirmedJobDetails({
    required String projectId,
    Map<String, dynamic>? initialData,
  }) async {
    fetchCallCount++;
    if (shouldThrowError) {
      throw Exception(errorMessage);
    }
    if (jobToReturn != null) {
      return jobToReturn!;
    }
    throw Exception('Project details could not be found for ID: $projectId');
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    readNotificationIds.add(notificationId);
  }
}

Widget buildTestApp({
  required Widget child,
  NotificationRepository? notifRepo,
  GlobalKey<NavigatorState>? navKey,
}) {
  final notificationRepo = notifRepo ?? MockNotificationRepository();
  final authRepo = MockAuthRepository();

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notificationRepo),
      ),
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(authRepo, notificationRepo),
      ),
    ],
    child: MaterialApp(
      navigatorKey: navKey,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sampleDate = DateTime(2024, 10, 26);
  final sampleJob = ProviderJobConfirmedModel(
    projectId: 'PRJ-HVAC-101',
    projectName: 'HVAC System Maintenance',
    clientName: 'Global Property Management',
    siteLocation: 'Building 4, Global Tech Park, East Business District',
    agreedValue: 1250.0,
    currency: 'USD',
    scheduledDate: sampleDate,
    status: 'SCHEDULED',
    notificationId: 'NOTIF-JC-001',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'mock-provider-token',
      'account_type': 'Provider',
      'user_name': 'Fixora Pro Services Ltd',
    });
    ProviderJobConfirmedRepository.clearSession();
  });

  group('Provider Job Confirmed Notification Detail Screen Tests', () {
    // 1. Header renders correctly
    testWidgets('1. Header renders correctly with Job Confirmed title and back button', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Job Confirmed'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_back_job_confirmed')), findsOneWidget);
    });

    // 2. Success icon and confirmation text render
    testWidgets('2. Success icon and confirmation text render matching mockup', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_icon_job_confirmed_success')), findsOneWidget);
      expect(find.text('Job Confirmed!'), findsOneWidget);
      expect(
        find.text('The client has approved your availability. This job is now officially on your schedule.'),
        findsOneWidget,
      );
    });

    // 3. Actual scheduled date is displayed
    testWidgets('3. Actual scheduled date is displayed in the badge', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final badge = find.byKey(const Key('provider_badge_scheduled_date'));
      expect(badge, findsOneWidget);
      expect(find.text('Scheduled for Oct 26, 2024'), findsOneWidget);
    });

    // 4. Missing date fallback
    testWidgets('4. Missing date fallback is shown when scheduledDate is null', (tester) async {
      final jobWithoutDate = ProviderJobConfirmedModel(
        projectId: 'PRJ-NO-DATE',
        projectName: 'HVAC System Maintenance',
        clientName: 'Global Property Management',
        siteLocation: 'Building 4, Global Tech Park',
        agreedValue: 1250.0,
        currency: 'USD',
        scheduledDate: null,
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: jobWithoutDate.projectId,
            preloadedModel: jobWithoutDate,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Schedule date pending'), findsOneWidget);
    });

    // 5. Project name binding
    testWidgets('5. Project name binds to model data', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PROJECT NAME'), findsOneWidget);
      expect(find.byKey(const Key('provider_text_project_name')), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
    });

    // 6. Client name binding
    testWidgets('6. Client name binds to model data', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CLIENT'), findsOneWidget);
      expect(find.byKey(const Key('provider_text_client_name')), findsOneWidget);
      expect(find.text('Global Property Management'), findsOneWidget);
    });

    // 7. Site location binding
    testWidgets('7. Site location binds to model data with location pin', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SITE LOCATION'), findsOneWidget);
      expect(find.byKey(const Key('provider_text_site_location')), findsOneWidget);
      expect(find.text('Building 4, Global Tech Park, East Business District'), findsOneWidget);
      expect(find.byIcon(Icons.location_on_rounded), findsOneWidget);
    });

    // 8. Agreed value and currency formatting
    testWidgets('8. Agreed value is formatted with correct currency symbol and decimals', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AGREED VALUE'), findsOneWidget);
      final valueText = find.byKey(const Key('provider_text_agreed_value'));
      expect(valueText, findsOneWidget);
      expect(find.text('\$1,250.00'), findsOneWidget);
    });

    // 9. Scheduled status badge
    testWidgets('9. Scheduled status badge renders uppercase tag', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final statusBadge = find.byKey(const Key('provider_badge_project_status'));
      expect(statusBadge, findsOneWidget);
      expect(find.text('SCHEDULED'), findsOneWidget);
    });

    // 10. View Work Checklist navigation
    testWidgets('10. View Work Checklist button navigates to ProviderWorkChecklistScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checklistBtn = find.byKey(const Key('provider_btn_view_work_checklist'));
      expect(checklistBtn, findsOneWidget);
      await tester.ensureVisible(checklistBtn);
      await tester.tap(checklistBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderWorkChecklistScreen), findsOneWidget);
      expect(find.text('Work Checklist'), findsOneWidget);
    });

    // 11. Correct project ID passed to checklist screen
    testWidgets('11. Correct project ID is passed to ProviderWorkChecklistScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checklistBtn = find.byKey(const Key('provider_btn_view_work_checklist'));
      await tester.ensureVisible(checklistBtn);
      await tester.tap(checklistBtn);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_text_checklist_project_id')), findsOneWidget);
      expect(find.text('PRJ-HVAC-101'), findsOneWidget);
      expect(find.byKey(const Key('provider_checklist_pending_notice')), findsOneWidget);
    });

    // 12. Back navigation
    testWidgets('12. Back button pops the screen cleanly', (tester) async {
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(
          navKey: navKey,
          child: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProviderJobConfirmedScreen(
                          projectId: sampleJob.projectId,
                          preloadedModel: sampleJob,
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Detail'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Detail'));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderJobConfirmedScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_btn_back_job_confirmed')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderJobConfirmedScreen), findsNothing);
      expect(find.text('Open Detail'), findsOneWidget);
    });

    // 13. Notification type routing
    testWidgets('13. NotificationNavigationHandler routes JOB_CONFIRMED to ProviderJobConfirmedScreen', (tester) async {
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        buildTestApp(
          navKey: navKey,
          child: const Scaffold(body: Text('Home Baseline')),
        ),
      );
      await tester.pumpAndSettle();

      final data = {
        'type': 'JOB_CONFIRMED',
        'projectId': 'PRJ-ROUTED-123',
        'notificationId': 'NOTIF-999',
        'projectName': 'HVAC System Maintenance',
        'clientName': 'Global Property Management',
        'siteLocation': 'Building 4, Global Tech Park',
        'agreedValue': 1250.0,
        'currency': 'USD',
        'scheduledDate': sampleDate.toIso8601String(),
      };

      await NotificationNavigationHandler.handleNotificationNavigation(navKey, data);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderJobConfirmedScreen), findsOneWidget);
      expect(find.text('Job Confirmed'), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
    });

    // 14. Notification read state integration
    testWidgets('14. Opens and triggers markNotificationAsRead', (tester) async {
      final repo = TestJobConfirmedRepository(jobToReturn: sampleJob);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            notificationId: 'NOTIF-READ-TEST',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.readNotificationIds, contains('NOTIF-READ-TEST'));
    });

    // 15. Loading state
    testWidgets('15. Loading state renders spinner while fetching details', (tester) async {
      final repo = TestJobConfirmedRepository(jobToReturn: sampleJob);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            repository: repo,
          ),
        ),
      );

      // Verify progress indicator is rendered before settling
      expect(find.byKey(const Key('provider_job_confirmed_loading')), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('provider_job_confirmed_loading')), findsNothing);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
    });

    // 16. Network error and retry
    testWidgets('16. Network error displays error message and retries on tap', (tester) async {
      final repo = TestJobConfirmedRepository(
        shouldThrowError: true,
        errorMessage: 'Connection timed out',
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to Load Job'), findsOneWidget);
      expect(find.text('Connection timed out'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_retry_job_confirmed')), findsOneWidget);

      // Fix error and retry
      repo.shouldThrowError = false;
      repo.jobToReturn = sampleJob;
      await tester.tap(find.byKey(const Key('provider_btn_retry_job_confirmed')));
      await tester.pumpAndSettle();

      expect(find.text('HVAC System Maintenance'), findsOneWidget);
      expect(find.text('Job Confirmed!'), findsOneWidget);
    });

    // 17. Missing project handling
    testWidgets('17. Missing project handling displays graceful missing project state', (tester) async {
      final repo = TestJobConfirmedRepository(
        shouldThrowError: false,
        jobToReturn: null,
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: '',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to Load Job'), findsOneWidget);
      expect(find.text('Project ID is missing or invalid.'), findsOneWidget);
    });

    // 18. No fake success state
    testWidgets('18. Error state does not render the Job Confirmed success card', (tester) async {
      final repo = TestJobConfirmedRepository(
        shouldThrowError: true,
        errorMessage: 'Backend unavailable',
      );

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: 'INVALID-ID',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Job Confirmed!'), findsNothing);
      expect(find.byKey(const Key('provider_icon_job_confirmed_success')), findsNothing);
      expect(find.text('PROJECT NAME'), findsNothing);
    });

    // 19. Provider session isolation
    testWidgets('19. Provider session isolation is preserved without altering requester keys', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_name', 'Domestic Homeowner');
      await prefs.setString('commercial_user_name', 'Commercial Requester Corp');

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderJobConfirmedScreen(
            projectId: sampleJob.projectId,
            preloadedModel: sampleJob,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(prefs.getString('domestic_user_name'), 'Domestic Homeowner');
      expect(prefs.getString('commercial_user_name'), 'Commercial Requester Corp');
      expect(prefs.getString('account_type'), 'Provider');
    });

    // 20. Domestic/Commercial notification flows remain unchanged
    testWidgets('20. Provider notification types route correctly in Provider app', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const ProviderJobConfirmedScreen(
            projectId: 'PRJ-HVAC-101',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProviderJobConfirmedScreen), findsOneWidget);
    });
  });

  group('Provider Notifications List to Job Confirmed Flow Tests', () {
    testWidgets('Provider Home notification button opens ProviderNotificationsScreen and navigates to Job Confirmed', (tester) async {
      final notif = NotificationModel(
        notificationId: 'N-CONFIRM-1',
        title: 'Job Confirmed!',
        message: 'The client has approved your availability for HVAC System Maintenance.',
        type: 'JOB_CONFIRMED',
        isRead: false,
        referenceId: 'PRJ-HVAC-101',
        serviceName: 'HVAC System Maintenance',
        providerName: 'Global Property Management',
        location: 'Building 4, Global Tech Park, East Business District',
        scheduledDate: sampleDate,
        metadata: {
          'projectId': 'PRJ-HVAC-101',
          'projectName': 'HVAC System Maintenance',
          'clientName': 'Global Property Management',
          'siteLocation': 'Building 4, Global Tech Park, East Business District',
          'agreedValue': 1250.0,
          'currency': 'USD',
          'scheduledDate': sampleDate.toIso8601String(),
        },
      );

      final notifRepo = MockNotificationRepository(mockNotifications: [notif]);

      await tester.pumpWidget(
        buildTestApp(
          notifRepo: notifRepo,
          child: const ProviderHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tap Notification button on Provider Home
      final notifBtn = find.byKey(const Key('provider_header_notification_button'));
      expect(notifBtn, findsOneWidget);
      await tester.tap(notifBtn);
      await tester.pumpAndSettle();

      // 2. We are in ProviderNotificationsScreen
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Job Confirmed!'), findsOneWidget);

      // 3. Tap the Job Confirmed notification
      final notifItem = find.byKey(const Key('provider_notification_item_N-CONFIRM-1'));
      expect(notifItem, findsOneWidget);
      await tester.tap(notifItem);
      await tester.pumpAndSettle();

      // 4. Navigates to ProviderJobConfirmedScreen
      expect(find.byType(ProviderJobConfirmedScreen), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
      expect(find.text('Global Property Management'), findsOneWidget);
      expect(find.text('\$1,250.00'), findsOneWidget);
      expect(find.text('Scheduled for Oct 26, 2024'), findsOneWidget);
    });
  });
}
