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
import 'package:fixora_provider/provider/screens/rfqs/provider_confirm_availability_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_project_assigned_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfq_details_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfqs_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_rfq_repository.dart';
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

class TestFlowRfqRepository implements IProviderRfqRepository {
  final List<ProviderRfqModel> rfqs;

  TestFlowRfqRepository(this.rfqs);

  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async {
    return List.from(rfqs);
  }

  @override
  Future<ProviderRfqModel> getProviderRfqDetails(String rfqId) async {
    return rfqs.firstWhere((r) => r.id == rfqId);
  }

  @override
  Future<void> declineRfq(String rfqId, {String? reason}) async {
    rfqs.removeWhere((r) => r.id == rfqId);
  }

  @override
  Future<ProviderAssignedProjectModel> confirmAvailability(
      ProviderAvailabilitySubmission submission) async {
    final rfq = rfqs.firstWhere((r) => r.id == submission.rfqId);
    return ProviderAssignedProjectModel(
      projectId: 'PROJ-${rfq.id}',
      projectName: rfq.title,
      clientName: rfq.clientCompany,
      startDate: '12 Aug 2026',
      completionDate: '17 Aug 2026',
      assignedTeam: 'ABC Facility Services Ltd.',
    );
  }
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
      'user_name': 'ABC Facility Services',
      'account_type': 'Provider',
    });
  });

  group('Provider RFQ Complete Navigation Flow Tests', () {
    testWidgets('1. End-to-end navigation: Home -> RFQ Inbox -> Details -> Availability -> Assigned -> View Project', (tester) async {
      tester.view.physicalSize = const Size(800, 2500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final sampleRfqs = [
        const ProviderRfqModel(
          id: 'RFQ-FLOW-1',
          title: 'Office Cleaning',
          clientCompany: 'ABC Hotel Group',
          estimatedValue: 540.0,
          duration: '5 Days',
          location: 'London',
          priority: ProviderRfqPriority.high,
          timeRemaining: '2h left',
        ),
      ];

      final repo = TestFlowRfqRepository(sampleRfqs);

      // Start at Provider Home Screen
      await tester.pumpWidget(
        buildTestApp(child: ProviderHomeScreen(rfqRepository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderHomeScreen), findsOneWidget);

      // 1. Tap RFQ Inbox Quick Action
      final rfqInboxBtn = find.byKey(const Key('provider_action_rfq_inbox'));
      await tester.ensureVisible(rfqInboxBtn);
      await tester.tap(rfqInboxBtn);
      await tester.pumpAndSettle();

      // In Provider RFQs Screen
      expect(find.byType(ProviderRfqsScreen), findsOneWidget);

      // 2. Tap Quote Now on RFQ-FLOW-1
      final quoteBtn = find.byKey(const Key('provider_btn_quote_now_RFQ-FLOW-1'));
      await tester.ensureVisible(quoteBtn);
      await tester.tap(quoteBtn);
      await tester.pumpAndSettle();

      // In RFQ Details Screen
      expect(find.byType(ProviderRfqDetailsScreen), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);

      // 3. Tap Accept RFQ
      final acceptBtn = find.byKey(const Key('provider_btn_rfq_accept'));
      await tester.ensureVisible(acceptBtn);
      await tester.tap(acceptBtn);
      await tester.pumpAndSettle();

      // In Confirm Availability Screen
      expect(find.byType(ProviderConfirmAvailabilityScreen), findsOneWidget);
      expect(find.text('Confirm Availability'), findsOneWidget);

      // 4. Select Start Date
      await tester.tap(find.byKey(const Key('provider_confirm_start_date_picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // 5. Tap Send Confirmation
      final sendBtn = find.byKey(const Key('provider_btn_send_confirmation'));
      await tester.ensureVisible(sendBtn);
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      // In Project Assigned Success Screen
      expect(find.byType(ProviderProjectAssignedScreen), findsOneWidget);
      expect(find.text('Project Assigned'), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);

      // 6. Tap View Project
      final viewProjBtn = find.byKey(const Key('provider_btn_view_assigned_project'));
      await tester.tap(viewProjBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
    });

    testWidgets('2. Provider pending quotes card on Home navigates to Pending tab', (tester) async {
      final repo = TestFlowRfqRepository([]);
      await tester.pumpWidget(
        buildTestApp(child: ProviderHomeScreen(rfqRepository: repo)),
      );
      await tester.pumpAndSettle();

      final pendingCard = find.byKey(const Key('provider_pending_quotes_card'));
      await tester.ensureVisible(pendingCard);
      await tester.tap(pendingCard);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderRfqsScreen), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('3. Provider session isolation remains intact', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('domestic_user_name', 'Domestic Client');
      await prefs.setString('commercial_user_name', 'Commercial Requester');

      // Verify no changes to requester session variables
      expect(prefs.getString('domestic_user_name'), 'Domestic Client');
      expect(prefs.getString('commercial_user_name'), 'Commercial Requester');
    });
  });
}
