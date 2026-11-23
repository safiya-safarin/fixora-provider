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
import 'package:fixora_provider/provider/screens/notifications/provider_notifications_screen.dart';
import 'package:fixora_provider/provider/screens/notifications/provider_job_confirmed_screen.dart';
import 'package:fixora_provider/provider/services/provider_notification_demo_data.dart';
import 'package:fixora_provider/provider/screens/projects/provider_completion_report_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_live_work_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/screens/payments/provider_payment_status_screen.dart';
import 'package:fixora_provider/provider/screens/payments/provider_request_payment_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfq_details_screen.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';

class FakeAuthRepo implements AuthRepository {
  @override
  Future<LoginResponse> login(dynamic request, {bool isProvider = false}) async =>
      LoginResponse(success: true, message: 'OK');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeNotificationRepo implements NotificationRepository {
  @override
  Future<dynamic> fetchNotifications({int page = 1, int limit = 20}) async =>
      {'success': true, 'data': []};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildTestHarness({required Widget child}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(FakeAuthRepo(), FakeNotificationRepo()),
      ),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(FakeNotificationRepo()),
      ),
    ],
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProviderNotificationDemoData.resetDemoData();
    ProviderNotificationDemoData.isDemoEnabled = true;
  });

  group('Provider Notification Demo UI Tests', () {
    testWidgets('1. Notification screen renders demo notifications without calling API', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      // Verify Header elements
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_back_notifications_list')), findsOneWidget);

      // Verify unread badge is present with count
      expect(find.byKey(const Key('provider_notifications_unread_badge')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_mark_all_read')), findsOneWidget);

      // Verify filter tabs are rendered
      expect(find.byKey(const Key('provider_notif_tab_all')), findsOneWidget);
      expect(find.byKey(const Key('provider_notif_tab_rfqs')), findsOneWidget);
      expect(find.byKey(const Key('provider_notif_tab_jobs')), findsOneWidget);
      expect(find.byKey(const Key('provider_notif_tab_payments')), findsOneWidget);

      // Verify realistic notifications appear
      expect(find.text('New RFQ Received'), findsOneWidget);
      expect(find.text('Quote Accepted'), findsOneWidget);
      expect(find.text('Job Confirmed!'), findsOneWidget);
      expect(find.text('Upcoming Scheduled Job'), findsOneWidget);
      expect(find.text('Job Rescheduled'), findsOneWidget);
      expect(find.text('Live Work Session Active'), findsOneWidget);
    });

    testWidgets('2. Filter tabs filter notifications into RFQs, Jobs, and Payments', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      // Switch to RFQs tab
      await tester.tap(find.byKey(const Key('provider_notif_tab_rfqs')));
      await tester.pumpAndSettle();

      expect(find.text('New RFQ Received'), findsOneWidget);
      expect(find.text('Quote Accepted'), findsOneWidget);
      expect(find.text('Live Work Session Active'), findsNothing);

      // Switch to Jobs tab
      await tester.tap(find.byKey(const Key('provider_notif_tab_jobs')));
      await tester.pumpAndSettle();

      expect(find.text('Job Confirmed!'), findsOneWidget);
      expect(find.text('Upcoming Scheduled Job'), findsOneWidget);
      expect(find.text('Live Work Session Active'), findsOneWidget);
      expect(find.text('New RFQ Received'), findsNothing);

      // Switch to Payments tab
      await tester.tap(find.byKey(const Key('provider_notif_tab_payments')));
      await tester.pumpAndSettle();

      expect(find.text('Payment Request Ready'), findsOneWidget);
      expect(find.text('Payment Status Updated'), findsOneWidget);
      expect(find.text('Job Confirmed!'), findsNothing);
    });

    testWidgets('3. Mark all as read updates all items and removes unread badge', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      expect(ProviderNotificationDemoData.getUnreadCount(), greaterThan(0));
      expect(find.byKey(const Key('provider_btn_mark_all_read')), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_btn_mark_all_read')));
      await tester.pumpAndSettle();

      expect(ProviderNotificationDemoData.getUnreadCount(), 0);
      expect(find.byKey(const Key('provider_notifications_unread_badge')), findsNothing);
      expect(find.byKey(const Key('provider_btn_mark_all_read')), findsNothing);
    });

    testWidgets('4. Empty state is displayed when notifications list is cleared', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      ProviderNotificationDemoData.clearAllNotifications();

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('No notifications yet'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);
    });

    testWidgets('5. Tapping New RFQ notification navigates to ProviderRfqDetailsScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-001'));
      expect(notifFinder, findsOneWidget);

      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRfqDetailsScreen), findsOneWidget);
    });

    testWidgets('6. Tapping RFQ Accepted notification navigates to ProviderProjectDetailsScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-002'));
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('7. Tapping Job Confirmed notification navigates to ProviderJobConfirmedScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-003'));
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderJobConfirmedScreen), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
      expect(find.text('Global Property Management'), findsOneWidget);
    });

    testWidgets('8. Tapping Upcoming Job notification navigates to ProviderProjectDetailsScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-004'));
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('9. Tapping Job Rescheduled notification navigates to ProviderScheduleScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-005'));
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderScheduleScreen), findsOneWidget);
    });

    testWidgets('10. Tapping Work Started notification navigates to ProviderLiveWorkScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-006'));
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderLiveWorkScreen), findsOneWidget);
    });

    testWidgets('11. Tapping Completion Reminder notification navigates to ProviderCompletionReportScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-007'));
      await tester.scrollUntilVisible(notifFinder, 200);
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderCompletionReportScreen), findsOneWidget);
    });

    testWidgets('12. Tapping Completion Submitted notification navigates to ProviderCompletionReportScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-008'));
      await tester.scrollUntilVisible(notifFinder, 200);
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderCompletionReportScreen), findsOneWidget);
    });

    testWidgets('13. Tapping Payment Requested notification navigates to ProviderRequestPaymentScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-009'));
      await tester.scrollUntilVisible(notifFinder, 200);
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRequestPaymentScreen), findsOneWidget);
    });

    testWidgets('14. Tapping Payment Updated notification navigates to ProviderPaymentStatusScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderNotificationsScreen()),
      );
      await tester.pumpAndSettle();

      final notifFinder = find.byKey(const Key('provider_notification_item_notif-demo-010'));
      await tester.scrollUntilVisible(notifFinder, 200);
      await tester.tap(notifFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPaymentStatusScreen), findsOneWidget);
    });

    testWidgets('15. Provider Home header notification button navigates to ProviderNotificationsScreen and back', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestHarness(child: const ProviderHomeScreen()),
      );
      await tester.pumpAndSettle();

      // Tap header notification button
      final notifBellFinder = find.byKey(const Key('provider_header_notification_button'));
      expect(notifBellFinder, findsOneWidget);
      await tester.tap(notifBellFinder);
      await tester.pumpAndSettle();

      // Landed on ProviderNotificationsScreen
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);

      // Back navigation returns to ProviderHomeScreen
      final backBtn = find.byKey(const Key('provider_btn_back_notifications_list'));
      expect(backBtn, findsOneWidget);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHomeScreen), findsOneWidget);
      expect(find.byType(ProviderNotificationsScreen), findsNothing);
    });
  });
}
