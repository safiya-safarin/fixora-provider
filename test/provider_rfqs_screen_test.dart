import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/models/provider_rfq_models.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfq_details_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfqs_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_rfq_repository.dart';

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

class FakeProviderRfqRepository implements IProviderRfqRepository {
  final List<ProviderRfqModel> newRfqs;
  final List<ProviderRfqModel> pendingRfqs;
  bool throwError = false;

  FakeProviderRfqRepository({
    this.newRfqs = const [],
    this.pendingRfqs = const [],
  });

  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async {
    if (throwError) throw Exception('Network connection failed');
    return tab == 'new' ? List.from(newRfqs) : List.from(pendingRfqs);
  }

  @override
  Future<ProviderRfqModel> getProviderRfqDetails(String rfqId) async {
    final all = [...newRfqs, ...pendingRfqs];
    return all.firstWhere(
      (r) => r.id == rfqId,
      orElse: () => ProviderRfqModel(
        id: rfqId,
        title: 'Sample RFQ',
      ),
    );
  }

  @override
  Future<void> declineRfq(String rfqId, {String? reason}) async {}

  @override
  Future<ProviderAssignedProjectModel> confirmAvailability(
      ProviderAvailabilitySubmission submission) async {
    return ProviderAssignedProjectModel(
      projectId: 'PROJ-TEST-1',
      projectName: 'Office Cleaning',
      clientName: 'ABC Hotel Group',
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
      'account_type': 'Provider',
    });
  });

  final sampleNewRfqs = [
    const ProviderRfqModel(
      id: 'RFQ-001',
      title: 'Office Cleaning Services',
      location: 'London',
      timeRemaining: '2h left',
      estimatedValue: 1200.0,
      priority: ProviderRfqPriority.high,
      clientCompany: 'ABC Hotel Group',
    ),
    const ProviderRfqModel(
      id: 'RFQ-002',
      title: 'HVAC System Maintenance',
      location: 'Manchester',
      timeRemaining: '1d left',
      estimatedValue: 3500.0,
      priority: ProviderRfqPriority.newRfq,
      clientCompany: 'Global Prop',
    ),
  ];

  final samplePendingRfqs = [
    const ProviderRfqModel(
      id: 'RFQ-003',
      title: 'Electrical Safety Audit',
      location: 'Birmingham',
      timeRemaining: '3d left',
      estimatedValue: 800.0,
      priority: ProviderRfqPriority.normal,
      status: ProviderRfqStatus.pending,
      clientCompany: 'Westfield Properties',
    ),
  ];

  group('Provider RFQs Screen Tests (Screenshot 1)', () {
    testWidgets('1. Header and navigation elements render', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderRfqsScreen(
            repository: FakeProviderRfqRepository(newRfqs: sampleNewRfqs),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RFQs'), findsOneWidget);
      expect(find.byKey(const Key('provider_rfqs_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_rfqs_notification_button')), findsNothing);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
      expect(find.byKey(const Key('provider_rfq_search_input')), findsOneWidget);
    });

    testWidgets('2. New / Pending tabs render and switch correctly', (tester) async {
      final repo = FakeProviderRfqRepository(
        newRfqs: sampleNewRfqs,
        pendingRfqs: samplePendingRfqs,
      );

      await tester.pumpWidget(
        buildTestApp(child: ProviderRfqsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      // Displays New tab items
      expect(find.text('Office Cleaning Services'), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
      expect(find.text('Electrical Safety Audit'), findsNothing);

      // Tap Pending tab
      await tester.tap(find.byKey(const Key('provider_rfq_tab_pending')));
      await tester.pumpAndSettle();

      // Displays Pending tab items
      expect(find.text('Electrical Safety Audit'), findsOneWidget);
      expect(find.text('Office Cleaning Services'), findsNothing);
    });

    testWidgets('3. RFQ search field filters requests live', (tester) async {
      final repo = FakeProviderRfqRepository(newRfqs: sampleNewRfqs);

      await tester.pumpWidget(
        buildTestApp(child: ProviderRfqsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Office Cleaning Services'), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);

      // Search for HVAC
      await tester.enterText(
        find.byKey(const Key('provider_rfq_search_input')),
        'HVAC',
      );
      await tester.pumpAndSettle();

      expect(find.text('Office Cleaning Services'), findsNothing);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
    });

    testWidgets('4. RFQ card elements display priority, location, and value', (tester) async {
      final repo = FakeProviderRfqRepository(newRfqs: sampleNewRfqs);

      await tester.pumpWidget(
        buildTestApp(child: ProviderRfqsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('HIGH PRIORITY'), findsOneWidget);
      expect(find.text('NEW!'), findsOneWidget);
      expect(find.text('London'), findsOneWidget);
      expect(find.text('2h left'), findsOneWidget);
      expect(find.text('£1,200'), findsOneWidget);
      expect(find.text('EST. VALUE'), findsNWidgets(2));
    });

    testWidgets('5. Quote Now button and Card tap navigate to RFQ Details with ID', (tester) async {
      final repo = FakeProviderRfqRepository(newRfqs: sampleNewRfqs);

      await tester.pumpWidget(
        buildTestApp(child: ProviderRfqsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      final quoteBtn = find.byKey(const Key('provider_btn_quote_now_RFQ-001'));
      expect(quoteBtn, findsOneWidget);
      await tester.tap(quoteBtn);
      await tester.pumpAndSettle();

      // Navigated to details
      expect(find.byType(ProviderRfqDetailsScreen), findsOneWidget);
      expect(find.text('Office Cleaning Services'), findsOneWidget);
    });

    testWidgets('6. Empty state displays when no RFQs exist', (tester) async {
      final repo = FakeProviderRfqRepository(newRfqs: []);

      await tester.pumpWidget(
        buildTestApp(child: ProviderRfqsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('No new requests available'), findsOneWidget);
    });

    testWidgets('7. Error state displays retry button on network failure', (tester) async {
      final repo = FakeProviderRfqRepository();
      repo.throwError = true;

      await tester.pumpWidget(
        buildTestApp(child: ProviderRfqsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);
    });
  });
}

