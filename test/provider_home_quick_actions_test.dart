import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/models/provider_rfq_models.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_rfq_repository.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_earnings_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_payment_history_screen.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_projects_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfqs_screen.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class _StubAuthRepo implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubNotificationRepo implements NotificationRepository {
  @override
  Future<int?> getDomesticUnreadCount() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeProjectRepo implements IProviderProjectRepository {
  final List<ProviderProjectModel> items;

  _FakeProjectRepo(this.items);

  @override
  Future<List<ProviderProjectModel>> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) async {
    if (tab == ProviderProjectTab.upcoming) {
      return items
          .where((p) => p.status == ProviderProjectStatus.upcoming)
          .toList();
    }
    if (tab == ProviderProjectTab.active) {
      return items
          .where(
            (p) =>
                p.status == ProviderProjectStatus.inProgress ||
                p.status == ProviderProjectStatus.onHold,
          )
          .toList();
    }
    return List.from(items);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRfqRepo implements IProviderRfqRepository {
  final List<ProviderRfqModel> items;

  _FakeRfqRepo(this.items);

  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async {
    return List.from(items);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeEarningsRepo implements IProviderEarningsRepository {
  @override
  Future<ProviderEarningsSummary> getEarningsSummary() async {
    return const ProviderEarningsSummary(
      totalEarnings: 1200,
      availableForPayout: 450,
      pendingPayout: 0,
      totalEarned: 1200,
      thisMonthEarned: 450,
      totalPaidOut: 750,
      currencySymbol: '£',
      changePercentage: 8.0,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Widget _wrapWithProviders(Widget child) {
  final notifRepo = _StubNotificationRepo();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(_StubAuthRepo(), notifRepo),
      ),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Quick actions (Schedule, Earnings, Invoices, Jobs), Dispatch Zone Pill, and Upcoming Jobs render without overflow at 360x800 and 392x850',
    (tester) async {
      final overflowErrors = <FlutterErrorDetails>[];
      final origOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('RenderFlex overflowed')) {
          overflowErrors.add(details);
        }
        origOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = origOnError);

      await SharedPreferencesHelper.saveToken('test-token');
      await SharedPreferencesHelper.saveUserName('MasonBees Facilities');
      await SharedPreferencesHelper.saveUserInfo(
        jsonEncode({
          'city': 'Richmond',
          'activeProjects': 99, // Should be superseded by live repository data
          'pendingQuotes': 99,
        }),
      );

      final fakeProjects = _FakeProjectRepo([
        const ProviderProjectModel(
          id: 'p1',
          title: 'HVAC Inspection',
          clientName: 'Canary Wharf Ltd',
          siteLocation: 'London E14',
          status: ProviderProjectStatus.inProgress,
          serviceCategory: 'HVAC',
          agreedValue: 320,
        ),
        const ProviderProjectModel(
          id: 'p2',
          title: 'Boiler Servicing',
          clientName: 'Thames Estates',
          siteLocation: 'Richmond',
          status: ProviderProjectStatus.upcoming,
          serviceCategory: 'Plumbing',
          agreedValue: 180,
        ),
      ]);
      final fakeRfqs = _FakeRfqRepo([
        const ProviderRfqModel(id: 'r1', title: 'Lighting Upgrade'),
        const ProviderRfqModel(id: 'r2', title: 'Panel Inspection'),
      ]);
      final fakeEarnings = _FakeEarningsRepo();

      for (final viewport in [const Size(360, 800), const Size(392, 850)]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          _wrapWithProviders(
            ProviderHomeScreen(
              projectRepository: fakeProjects,
              rfqRepository: fakeRfqs,
              earningsRepository: fakeEarnings,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const Key('provider_action_schedule')),
            matching: find.text('Schedule'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('provider_quick_wallet_btn')),
            matching: find.text('Earnings'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('provider_quick_invoices_btn')),
            matching: find.text('Invoices'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('provider_action_rfq_inbox')),
            matching: find.text('Jobs'),
          ),
          findsOneWidget,
        );

        // Dispatch Zone Pill uses live city + singular Active Work Order
        expect(find.text('Richmond Dispatch Zone'), findsOneWidget);
        expect(
          find.text('1 Active Work Order • Live GPS Active'),
          findsOneWidget,
        );

        // Upcoming Jobs summary uses live active + pending counts (not stale 99)
        expect(find.text('Upcoming Jobs'), findsOneWidget);
        expect(
          find.text('1 in progress • 2 pending confirmation'),
          findsOneWidget,
        );
        expect(find.text('See All'), findsOneWidget);
      }

      expect(overflowErrors, isEmpty);
    },
  );

  testWidgets(
    'Quick actions route cleanly to Schedule, Earnings, Invoices (Payment History), Jobs, and Dispatch Zone Pill opens Projects',
    (tester) async {
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await SharedPreferencesHelper.saveToken('test-token');
      await SharedPreferencesHelper.saveUserName('MasonBees Facilities');

      final fakeProjects = _FakeProjectRepo([
        const ProviderProjectModel(
          id: 'p1',
          title: 'Electrical Audit',
          clientName: 'Mayfair Group',
          siteLocation: 'London W1',
          status: ProviderProjectStatus.upcoming,
          serviceCategory: 'Electrical',
        ),
      ]);
      final fakeRfqs = _FakeRfqRepo([
        const ProviderRfqModel(id: 'r1', title: 'Circuit Upgrade'),
      ]);
      final fakeEarnings = _FakeEarningsRepo();

      await tester.pumpWidget(
        _wrapWithProviders(
          ProviderHomeScreen(
            projectRepository: fakeProjects,
            rfqRepository: fakeRfqs,
            earningsRepository: fakeEarnings,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Upcoming summary still displays pending confirmation when active == 0
      expect(
        find.text('0 in progress • 1 pending confirmation'),
        findsOneWidget,
      );

      // 1. Invoices -> ProviderPaymentHistoryScreen
      final invoicesBtn = find.byKey(const Key('provider_quick_invoices_btn'));
      await tester.ensureVisible(invoicesBtn);
      await tester.tap(invoicesBtn);
      await tester.pumpAndSettle();
      expect(find.byType(ProviderPaymentHistoryScreen), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(ProviderPaymentHistoryScreen)),
      ).pop();
      await tester.pumpAndSettle();

      // 2. Earnings -> ProviderEarningsScreen
      final earningsBtn = find.byKey(const Key('provider_quick_wallet_btn'));
      await tester.ensureVisible(earningsBtn);
      await tester.tap(earningsBtn);
      await tester.pumpAndSettle();
      expect(find.byType(ProviderEarningsScreen), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(ProviderEarningsScreen)),
      ).pop();
      await tester.pumpAndSettle();

      // 3. Schedule -> ProviderScheduleScreen
      final scheduleBtn = find.byKey(const Key('provider_action_schedule'));
      await tester.ensureVisible(scheduleBtn);
      await tester.tap(scheduleBtn);
      await tester.pumpAndSettle();
      expect(find.byType(ProviderScheduleScreen), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(ProviderScheduleScreen)),
      ).pop();
      await tester.pumpAndSettle();

      // 4. Jobs -> ProviderRfqsScreen
      final jobsBtn = find.byKey(const Key('provider_action_rfq_inbox'));
      await tester.ensureVisible(jobsBtn);
      await tester.tap(jobsBtn);
      await tester.pumpAndSettle();
      expect(find.byType(ProviderRfqsScreen), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(ProviderRfqsScreen)),
      ).pop();
      await tester.pumpAndSettle();

      // 5. Dispatch Zone Pill -> ProviderProjectsScreen
      final dispatchPill = find.byKey(const Key('provider_action_projects'));
      await tester.ensureVisible(dispatchPill);
      await tester.tap(dispatchPill);
      await tester.pumpAndSettle();
      expect(find.byType(ProviderProjectsScreen), findsOneWidget);
    },
  );
}
