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
import 'package:fixora_provider/provider/models/provider_rfq_models.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_project_assigned_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';

class MockAuthRepository implements AuthRepository {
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

class MockNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildTestApp({required Widget child}) {
  final notifRepo = MockNotificationRepository();
  final authRepo = MockAuthRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<NotificationProvider>(
        create: (_) => NotificationProvider(notifRepo),
      ),
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(authRepo, notifRepo),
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
      'auth_token': 'mock-provider-token',
      'account_type': 'Provider',
    });
  });

  const sampleAssigned = ProviderAssignedProjectModel(
    projectId: 'PROJ-999',
    projectName: 'Office Cleaning',
    clientName: 'ABC Hotel Group',
    startDate: '12 Aug 2026',
    completionDate: '17 Aug 2026',
    assignedTeam: 'ABC Facility Services Ltd.',
  );

  group('Provider Project Assigned Screen Tests (Screenshot 3 Right Side)', () {
    testWidgets('1. Header success badge, title and subtitle render', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderProjectAssignedScreen(
            assignedProject: sampleAssigned,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byKey(const Key('provider_project_assigned_back_button')), findsOneWidget);
      expect(find.text('Project Assigned'), findsOneWidget);
      expect(
        find.text('This project has been officially added\nto your schedule.'),
        findsOneWidget,
      );
    });

    testWidgets('2. Project summary card renders actual server response values', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderProjectAssignedScreen(
            assignedProject: sampleAssigned,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PROJECT NAME'), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('CLIENT'), findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);
      expect(find.text('START DATE'), findsOneWidget);
      expect(find.text('12 Aug 2026'), findsOneWidget);
      expect(find.text('COMPLETION'), findsOneWidget);
      expect(find.text('17 Aug 2026'), findsOneWidget);
      expect(find.text('ASSIGNED TEAM'), findsOneWidget);
      expect(find.text('ABC Facility Services Ltd.'), findsOneWidget);
    });

    testWidgets('3. Information notice renders notification message', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderProjectAssignedScreen(
            assignedProject: sampleAssigned,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Notifications have been sent to the assigned team members. You can manage project milestones in the dashboard.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('4. View Project button navigates to project details with assigned project ID', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderProjectAssignedScreen(
            assignedProject: sampleAssigned,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewBtn = find.byKey(const Key('provider_btn_view_assigned_project'));
      expect(viewBtn, findsOneWidget);
      await tester.tap(viewBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('5. Back to Dashboard button navigates to Provider Home', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderProjectAssignedScreen(
            assignedProject: sampleAssigned,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dashBtn = find.byKey(const Key('provider_btn_back_to_dashboard'));
      expect(dashBtn, findsOneWidget);
      await tester.tap(dashBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHomeScreen), findsOneWidget);
    });
  });
}
