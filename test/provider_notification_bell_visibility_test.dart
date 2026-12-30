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
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_projects_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/models/provider_rfq_models.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfqs_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_rfq_repository.dart';
import 'package:fixora_provider/provider/screens/schedule/provider_schedule_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_earnings_screen.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_general_settings_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_help_support_screen.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/steps/provider_company_information_step.dart';
import 'package:fixora_provider/provider/screens/profile/document_verification/provider_contractor_declaration_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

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
  @override
  Future<dynamic> fetchNotifications({int page = 1, int limit = 50}) async =>
      {'success': true, 'data': []};

  @override
  Future<int?> getDomesticUnreadCount() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProviderRfqRepository implements IProviderRfqRepository {
  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProviderProjectRepository implements IProviderProjectRepository {
  @override
  Future<List<ProviderProjectModel>> getProjects(
          {ProviderProjectTab tab = ProviderProjectTab.all}) async =>
      [];

  @override
  Future<Map<String, int>> getProjectSummaryCounts() async => {
        'total': 0,
        'inProgress': 0,
        'pending': 0,
        'finished': 0,
      };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProviderEarningsRepository implements IProviderEarningsRepository {
  @override
  Future<ProviderEarningsSummary> getEarningsSummary() async =>
      ProviderEarningsSummary.reference;

  @override
  Future<List<ProviderEarningsChartPoint>> getEarningsChart(
          {String period = '6months'}) async =>
      [];

  @override
  Future<List<ProviderEarningTransaction>> getRecentEarnings(
          {int limit = 5}) async =>
      [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildTestApp({required Widget child}) {
  final authRepo = MockAuthRepository();
  final notifRepo = MockNotificationRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(authRepo, notifRepo),
      ),
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
    ],
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'user_type': 'Provider',
      'user_name': 'Fixora Pro Ltd',
      'token': 'mock-token',
    });
  });

  group('Provider Notification Bell Visibility Tests', () {
    testWidgets('1. Provider Home displays exactly one notification bell button', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Home header notification bell must exist
      final homeBell = find.byKey(const Key('provider_header_notification_button'));
      expect(homeBell, findsOneWidget);

      // Verify it contains the notifications icon
      expect(
        find.descendant(
          of: homeBell,
          matching: find.byIcon(Icons.notifications_none_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('2. Provider Home notification bell navigates to ProviderNotificationsScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final homeBell = find.byKey(const Key('provider_header_notification_button'));
      await tester.tap(homeBell);
      await tester.pumpAndSettle();

      // Navigated to ProviderNotificationsScreen
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
    });

    testWidgets('3. Provider RFQs screen does NOT display notification bell icon', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderRfqsScreen(repository: FakeProviderRfqRepository()),
        ),
      );
      await tester.pumpAndSettle();

      // Bell key must not exist
      expect(find.byKey(const Key('provider_rfqs_notification_button')), findsNothing);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
      expect(find.byIcon(Icons.notifications_rounded), findsNothing);

      // Header actions & title must still be present
      expect(find.text('RFQs'), findsOneWidget);
      expect(find.byKey(const Key('provider_rfqs_back_button')), findsOneWidget);
    });

    testWidgets('4. Provider Projects screen renders header notification bell icon', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderProjectsScreen(repository: FakeProviderProjectRepository()),
        ),
      );
      await tester.pumpAndSettle();

      // Bell key must exist in redesigned header
      expect(find.byKey(const Key('provider_btn_notifications_projects')), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

      // Header back button & title must still be present
      expect(find.text('My Projects'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_back_projects')), findsOneWidget);
    });

    testWidgets('5. Provider Schedule screen does NOT display notification bell button', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderScheduleScreen(
            initialDate: DateTime(2026, 11, 13),
            initialJobs: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Bell key must not exist
      expect(find.byKey(const Key('provider_schedule_notification_button')), findsNothing);
      expect(find.byIcon(Icons.notifications_rounded), findsNothing);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);

      // Title & subtitle must still be present
      expect(find.text('My Schedule'), findsOneWidget);
      expect(find.text('Manage your daily work schedule.'), findsOneWidget);
    });

    testWidgets('6. Provider Earnings screen does NOT display notification bell in app bar', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderEarningsScreen(repository: FakeProviderEarningsRepository()),
        ),
      );
      await tester.pumpAndSettle();

      // Header title and more_vert action present
      expect(find.widgetWithText(AppBar, 'Earnings'), findsOneWidget);
      expect(find.byKey(const Key('provider_earnings_btn_more')), findsOneWidget);
      // No notification bell in header
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
      expect(find.byIcon(Icons.notifications_rounded), findsNothing);
    });

    testWidgets('7. Provider Profile screen does NOT display notification bell icon', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Profile title & Edit button present
      expect(find.widgetWithText(AppBar, 'Profile'), findsOneWidget);
      expect(find.byKey(const Key('provider_profile_edit_button')), findsOneWidget);
      // No notification bell
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
      expect(find.byIcon(Icons.notifications_rounded), findsNothing);
    });

    testWidgets('8. Provider General Settings screen has search button and NO notification bell in app bar', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderGeneralSettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('General Settings'), findsOneWidget);
      expect(find.byKey(const Key('provider_settings_search_button')), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
    });

    testWidgets('9. Provider Help & Support screen has search button and NO notification bell in app bar', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderHelpSupportScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Help & Support'), findsOneWidget);
      expect(find.byKey(const Key('provider_help_support_search_button')), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
    });

    testWidgets('10. Provider Document Verification step screen does NOT display notification bell', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderCompanyInformationStep(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Company Information'), findsWidgets);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
      expect(find.byIcon(Icons.notifications_rounded), findsNothing);
    });

    testWidgets('11. Provider Contractor Declaration screen does NOT display notification bell', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderContractorDeclarationScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Contractor Declaration'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
      expect(find.byIcon(Icons.notifications_rounded), findsNothing);
    });

    testWidgets('12. Provider bottom navigation renders all five tabs', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const Scaffold(
            bottomNavigationBar: ProviderBottomNavWidget(currentIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('earnings'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_home')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_jobs')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_projects')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_earnings')), findsOneWidget);
      expect(find.byKey(const Key('provider_bottom_nav_profile')), findsOneWidget);
    });

    testWidgets('13. Requester notification screen is unaffected and renders properly', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderNotificationsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);
    });
  });
}

