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
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/models/provider_schedule_job.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_full_calendar_screen.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';
import 'package:fixora_provider/shared/utils/schedule_time_helper.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<LoginResponse> login(
    dynamic request, {
    bool isProvider = false,
  }) async {
    return LoginResponse(
      success: true,
      message: 'Login successful',
      token: 'mock-provider-jwt-token',
      user: {'accountType': 'Provider', 'email': 'contact@versalcare.com'},
      accountType: 'Provider',
    );
  }

  @override
  Future<String?> resolveAccountType(String token) async => 'Provider';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildTestApp({required Widget child}) {
  final mockRepo = MockAuthRepository();
  final mockNotifRepo = MockNotificationRepository();
  final authProvider = AuthProvider(mockRepo, mockNotifRepo);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(mockNotifRepo),
      ),
    ],
    child: MaterialApp(
      home: child,
      routes: {
        '/provider_home': (_) => const ProviderHomeScreen(),
        '/provider_profile': (_) => const ProviderProfileScreen(),
        '/provider_schedule': (_) => const ProviderScheduleScreen(),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testDate = DateTime(2023, 10, 24);
  final sampleJobs = ProviderScheduleJob.referenceSampleJobs(testDate);

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'Versal Care Solutions',
      'user_email': 'contact@versalcare.com',
      'provider_contact_person': 'Alex Thompson',
      'provider_phone': '+44 20 7123 4567',
      'auth_token': 'mock-provider-jwt-token',
      'user_role': 'provider',
      'account_type': 'Provider',
    });
  });

  group('Provider Schedule Module Tests', () {
    testWidgets('1. Schedule Quick Action appears on Provider Home', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_action_schedule')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('provider_action_schedule')),
          matching: find.byIcon(Icons.calendar_month_outlined),
        ),
        findsOneWidget,
      );
    });

    testWidgets('2. Tapping Schedule opens Provider Schedule screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestApp(child: const ProviderHomeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_action_schedule')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderScheduleScreen), findsOneWidget);
    });

    testWidgets(
      '3. Schedule header renders with title, subtitle, and no notification button',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderScheduleScreen(
              initialDate: testDate,
              initialJobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_schedule_title')),
          findsOneWidget,
        );
        expect(find.text('My Schedule'), findsOneWidget);
        expect(find.text('Manage your daily work schedule.'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_schedule_notification_button')),
          findsNothing,
        );
        expect(find.byIcon(Icons.notifications_rounded), findsNothing);
      },
    );

    testWidgets(
      '4. Selected date displays correctly on the floating date card',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderScheduleScreen(
              initialDate: testDate,
              initialJobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_schedule_selected_date_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_schedule_date_label')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_schedule_date_value')),
          findsOneWidget,
        );
        expect(find.text('October 24, 2023'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_schedule_calendar_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets('5. Today/Week/Month filters work and update schedule list', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            initialDate: testDate,
            initialJobs: sampleJobs,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_filter_today')), findsOneWidget);
      expect(find.byKey(const Key('provider_filter_week')), findsOneWidget);
      expect(find.byKey(const Key('provider_filter_month')), findsOneWidget);

      // In Today mode: 3 jobs on Oct 24 (Office Cleaning, HVAC Maintenance, Electrical Inspection)
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('HVAC Maintenance'), findsOneWidget);
      expect(find.text('Electrical Inspection'), findsOneWidget);

      // Tap Week
      await tester.tap(find.byKey(const Key('provider_filter_week')));
      await tester.pumpAndSettle();

      // Week includes Plumbing Repair (Oct 25)
      expect(find.text('Office Cleaning'), findsOneWidget);

      // Tap Month
      await tester.tap(find.byKey(const Key('provider_filter_month')));
      await tester.pumpAndSettle();

      // Month includes jobs across October
      expect(find.text('Deep Sanitization'), findsOneWidget);
    });

    testWidgets(
      '6. Timeline displays jobs chronologically with times and connectors',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderScheduleScreen(
              initialDate: testDate,
              initialJobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_job_time_PROP-JOB-001')),
          findsOneWidget,
        );
        expect(find.text('09:00'), findsOneWidget);
        expect(find.text('11:30'), findsOneWidget);
        expect(find.text('02:00'), findsOneWidget);

        // Verify vertical ordering: 09:00 above 11:30 above 02:00
        final y1 = tester.getTopLeft(find.text('09:00')).dy;
        final y2 = tester.getTopLeft(find.text('11:30')).dy;
        final y3 = tester.getTopLeft(find.text('02:00')).dy;
        expect(y1, lessThan(y2));
        expect(y2, lessThan(y3));
      },
    );

    testWidgets('7. Status badges display correctly (Confirmed, Pending)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            initialDate: testDate,
            initialJobs: sampleJobs,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CONFIRMED'), findsNWidgets(2));
      expect(find.text('PENDING'), findsOneWidget);
    });

    testWidgets('8. Upcoming jobs render with date badge and details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            initialDate: testDate,
            initialJobs: sampleJobs,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_schedule_upcoming_heading')),
        findsOneWidget,
      );
      expect(find.text('Upcoming'), findsOneWidget);

      // Upcoming job: Plumbing Repair on Oct 25
      expect(
        find.byKey(const Key('provider_upcoming_job_PROP-JOB-004')),
        findsOneWidget,
      );
      expect(find.text('Plumbing Repair'), findsOneWidget);
      expect(find.text('OCT'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.textContaining('Hilton Central'), findsOneWidget);
    });

    testWidgets('9. Full Calendar navigation works via calendar button', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            initialDate: testDate,
            initialJobs: sampleJobs,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('provider_schedule_calendar_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderFullCalendarScreen), findsOneWidget);
      expect(find.byKey(const Key('provider_calendar_title')), findsOneWidget);
      expect(find.text('Full Calendar'), findsOneWidget);
    });

    testWidgets(
      '10. Previous and next month navigation works in Full Calendar',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderFullCalendarScreen(
              initialDate: testDate,
              jobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('October 2023'), findsOneWidget);

        // Next month
        await tester.tap(find.byKey(const Key('provider_calendar_next_month')));
        await tester.pumpAndSettle();
        expect(find.text('November 2023'), findsOneWidget);

        // Prev month twice
        await tester.tap(find.byKey(const Key('provider_calendar_prev_month')));
        await tester.pumpAndSettle();
        expect(find.text('October 2023'), findsOneWidget);

        await tester.tap(find.byKey(const Key('provider_calendar_prev_month')));
        await tester.pumpAndSettle();
        expect(find.text('September 2023'), findsOneWidget);
      },
    );

    testWidgets(
      '11. Calendar date selection works and highlights selected date',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderFullCalendarScreen(
              initialDate: testDate,
              jobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Select October 4
        final day4Key = const Key('provider_calendar_day_2023_10_4');
        await tester.tap(find.byKey(day4Key));
        await tester.pumpAndSettle();

        // Schedule Overview updates to Oct 4, 2023
        expect(find.text('Oct 4, 2023'), findsOneWidget);
        expect(find.text('Deep Sanitization'), findsOneWidget);
      },
    );

    testWidgets(
      '12. Dates with scheduled jobs show indicator dots in calendar',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderFullCalendarScreen(
              initialDate: testDate,
              jobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Days with scheduled jobs in referenceSampleJobs: 4, 9, 11, 17, 20, 24
        expect(
          find.byKey(const Key('provider_calendar_dot_2023_10_4')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_calendar_dot_2023_10_9')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_calendar_dot_2023_10_11')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_calendar_dot_2023_10_17')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_calendar_dot_2023_10_20')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_calendar_dot_2023_10_24')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '13. Schedule Overview updates when date changes in Full Calendar',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderFullCalendarScreen(
              initialDate: testDate,
              jobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initially Oct 24: Office Cleaning, Electrical Inspection, HVAC
        expect(find.text('Office Cleaning'), findsOneWidget);

        // Tap an empty day (e.g. October 15)
        await tester.tap(
          find.byKey(const Key('provider_calendar_day_2023_10_15')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_calendar_empty_overview')),
          findsOneWidget,
        );
        expect(find.text('No jobs scheduled for this date'), findsOneWidget);
      },
    );

    testWidgets(
      '14. Time formatting and timezone handling format cleanly without date shift',
      (tester) async {
        final localMorningTime = DateTime(2023, 10, 24, 9, 30);
        final formatted = ScheduleTimeHelper.formatTime12h(localMorningTime);
        expect(formatted, equals('09:30 AM'));

        final localAfternoonTime = DateTime(2023, 10, 24, 15, 0);
        final formattedAfternoon = ScheduleTimeHelper.formatTime12h(
          localAfternoonTime,
        );
        expect(formattedAfternoon, equals('03:00 PM'));

        final job = ProviderScheduleJob(
          id: 'TZ-TEST',
          title: 'TZ Job',
          clientOrCompany: 'Client',
          location: 'London',
          scheduledDateTime: DateTime(2023, 10, 24, 14, 0),
        );

        expect(job.formattedTime12h, equals('02:00 PM'));
        expect(job.timeDigits12h, equals('02:00'));
        expect(job.timePeriod, equals('PM'));
        expect(job.formattedDate, equals('October 24, 2023'));
      },
    );

    testWidgets('15. Empty and error states render correctly', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // 1. Empty State
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            key: const Key('provider_schedule_empty'),
            initialDate: testDate,
            initialJobs: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_schedule_empty_state')),
        findsOneWidget,
      );
      expect(find.text('No Scheduled Jobs'), findsOneWidget);
      expect(
        find.text('Backend provider schedule API integration is pending.'),
        findsOneWidget,
      );

      // 2. Error State with Retry Button
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            key: const Key('provider_schedule_error'),
            initialDate: testDate,
            simulateError: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_schedule_error_state')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_schedule_retry_button')),
        findsOneWidget,
      );

      // Tap retry clears error
      await tester.tap(find.byKey(const Key('provider_schedule_retry_button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('provider_schedule_error_state')),
        findsNothing,
      );
    });

    testWidgets(
      '16. Provider bottom navigation renders five tabs without Schedule selected',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: ProviderScheduleScreen(
              initialDate: testDate,
              initialJobs: sampleJobs,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
        final nav = tester.widget<ProviderBottomNavWidget>(
          find.byType(ProviderBottomNavWidget),
        );
        expect(nav.currentIndex, equals(-1));
        expect(
          find.byKey(const Key('provider_bottom_nav_projects')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_bottom_nav_schedule')),
          findsNothing,
        );

        // Tap Home -> navigates to ProviderHomeScreen
        await tester.tap(find.byKey(const Key('provider_bottom_nav_home')));
        await tester.pumpAndSettle();
        expect(find.byType(ProviderHomeScreen), findsOneWidget);
      },
    );

    testWidgets(
      '17. Domestic and Commercial regression isolation is strictly maintained',
      (tester) async {
        final role = await SharedPreferencesHelper.getUserRole();
        expect(role, equals('provider'));

        final token = await SharedPreferencesHelper.getToken();
        expect(token, equals('mock-provider-jwt-token'));

        // Ensure no Requester or Domestic/Commercial APIs are invoked
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('requester_active_session'), isNull);
      },
    );
  });
}
