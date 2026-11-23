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
import 'package:fixora_provider/provider/screens/rfqs/provider_confirm_availability_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_project_assigned_screen.dart';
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

class FakeConfirmProviderRfqRepository implements IProviderRfqRepository {
  bool throwError = false;
  ProviderAvailabilitySubmission? lastSubmission;

  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async => [];

  @override
  Future<ProviderRfqModel> getProviderRfqDetails(String rfqId) async {
    return const ProviderRfqModel(
      id: 'RFQ-001',
      title: 'Office Cleaning',
    );
  }

  @override
  Future<void> declineRfq(String rfqId, {String? reason}) async {}

  @override
  Future<ProviderAssignedProjectModel> confirmAvailability(
      ProviderAvailabilitySubmission submission) async {
    lastSubmission = submission;
    if (throwError) {
      throw Exception('Server rejected availability window');
    }
    return const ProviderAssignedProjectModel(
      projectId: 'PROJ-101',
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

  const sampleRfq = ProviderRfqModel(
    id: 'RFQ-001',
    title: 'Office Cleaning',
    clientCompany: 'ABC Hotel Group',
    estimatedValue: 540.0,
    duration: '5 Days',
    location: 'London',
  );

  group('Provider Confirm Availability Screen Tests (Screenshot 3 Left Side)', () {
    testWidgets('1. Project details card renders with RFQ Accepted badge', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderConfirmAvailabilityScreen(
            rfqId: 'RFQ-001',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Confirm Availability'), findsOneWidget);
      expect(find.text('PROJECT DETAILS'), findsOneWidget);
      expect(find.text('RFQ Accepted'), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);
      expect(find.text('£ 540.00'), findsOneWidget);
    });

    testWidgets('2. Date picker and duration selector render and function', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderConfirmAvailabilityScreen(
            rfqId: 'RFQ-001',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_confirm_start_date_picker')), findsOneWidget);
      expect(find.byKey(const Key('provider_confirm_duration_dropdown')), findsOneWidget);
      expect(find.text('5 Days'), findsOneWidget);
    });

    testWidgets('3. Additional notes input accepts text', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderConfirmAvailabilityScreen(
            rfqId: 'RFQ-001',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final notesInput = find.byKey(const Key('provider_confirm_notes_input'));
      await tester.enterText(notesInput, 'Need parking access on arrival.');
      await tester.pumpAndSettle();

      expect(find.text('Need parking access on arrival.'), findsOneWidget);
    });

    testWidgets('4. Availability confirmation checkbox toggles state and validates', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderConfirmAvailabilityScreen(
            rfqId: 'RFQ-001',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checkbox = find.byKey(const Key('provider_confirm_availability_checkbox'));
      await tester.ensureVisible(checkbox);
      await tester.pumpAndSettle();

      // Initially checked
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Untoggle
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNothing);

      // Tapping send confirmation without checkbox shows validation error
      final sendBtn = find.byKey(const Key('provider_btn_send_confirmation'));
      await tester.ensureVisible(sendBtn);
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      expect(find.text('Please confirm company availability'), findsOneWidget);
    });

    testWidgets('5. Date selection required validation triggers if missing', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderConfirmAvailabilityScreen(
            rfqId: 'RFQ-001',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Submit without picking date
      final sendBtn = find.byKey(const Key('provider_btn_send_confirmation'));
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      expect(find.text('Please select a project start date'), findsOneWidget);
    });

    testWidgets('6. Successful confirmation navigates to Project Assigned screen', (tester) async {
      final repo = FakeConfirmProviderRfqRepository();

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderConfirmAvailabilityScreen(
            rfqId: 'RFQ-001',
            rfqModel: sampleRfq,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pick date
      await tester.tap(find.byKey(const Key('provider_confirm_start_date_picker')));
      await tester.pumpAndSettle();
      // Tap OK on date picker dialog
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Tap Send Confirmation
      final sendBtn = find.byKey(const Key('provider_btn_send_confirmation'));
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectAssignedScreen), findsOneWidget);
      expect(find.text('Project Assigned'), findsOneWidget);
      expect(repo.lastSubmission, isNotNull);
    });

    testWidgets('7. Server failure shows error message without losing user input', (tester) async {
      final repo = FakeConfirmProviderRfqRepository();
      repo.throwError = true;

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderConfirmAvailabilityScreen(
            rfqId: 'RFQ-001',
            rfqModel: sampleRfq,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter notes
      await tester.enterText(
        find.byKey(const Key('provider_confirm_notes_input')),
        'Custom team equipment note.',
      );

      // Pick date
      await tester.tap(find.byKey(const Key('provider_confirm_start_date_picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.byKey(const Key('provider_btn_send_confirmation')));
      await tester.pumpAndSettle();

      // Stays on screen and displays error
      expect(find.byType(ProviderConfirmAvailabilityScreen), findsOneWidget);
      expect(find.text('Custom team equipment note.'), findsOneWidget);
      expect(find.textContaining('Confirmation failed:'), findsOneWidget);
    });
  });
}
