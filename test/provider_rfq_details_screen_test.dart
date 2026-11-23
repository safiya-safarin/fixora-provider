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
import 'package:fixora_provider/provider/screens/rfqs/provider_rfq_details_screen.dart';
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

class FakeDetailsProviderRfqRepository implements IProviderRfqRepository {
  bool declined = false;
  String? declineReason;
  bool throwDeclineError = false;

  @override
  Future<List<ProviderRfqModel>> getProviderRfqs({String tab = 'new'}) async => [];

  @override
  Future<ProviderRfqModel> getProviderRfqDetails(String rfqId) async {
    return const ProviderRfqModel(
      id: 'RFQ-001',
      title: 'Office Cleaning',
      estimatedValue: 540.0,
      duration: '5 Days',
      location: 'London',
      clientCompany: 'ABC Hotel Group',
      description: 'Deep cleaning of a 5-floor commercial office...',
      requirements: [
        'Commercial Equipment',
        'Safety Certified Staff',
        'Insurance Required',
      ],
      attachments: [
        ProviderRfqAttachment(name: 'FloorPlan.pdf', fileSize: '2.8 MB'),
        ProviderRfqAttachment(name: 'Scope.pdf', fileSize: '1.2 MB'),
        ProviderRfqAttachment(name: 'Contract.pdf', fileSize: '2.5 MB'),
      ],
    );
  }

  @override
  Future<void> declineRfq(String rfqId, {String? reason}) async {
    if (throwDeclineError) throw Exception('Server rejection failed');
    declined = true;
    declineReason = reason;
  }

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

  const sampleRfq = ProviderRfqModel(
    id: 'RFQ-123',
    title: 'Office Cleaning',
    estimatedValue: 540.0,
    duration: '5 Days',
    location: 'London',
    clientCompany: 'ABC Hotel Group',
    description: 'Deep cleaning of a 5-floor commercial office including lobby, meeting rooms...',
    requirements: [
      'Commercial Equipment',
      'Safety Certified Staff',
      'Insurance Required',
    ],
    attachments: [
      ProviderRfqAttachment(name: 'FloorPlan.pdf', fileSize: '2.8 MB'),
      ProviderRfqAttachment(name: 'Scope.pdf', fileSize: '1.2 MB'),
    ],
  );

  group('Provider RFQ Details Screen Tests (Screenshot 2)', () {
    testWidgets('1. Project Information card renders with value, duration, location, and client', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PROJECT INFORMATION'), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('£540'), findsOneWidget);
      expect(find.text('5 Days'), findsOneWidget);
      expect(find.text('London'), findsOneWidget);
      expect(find.text('ABC Hotel Group'), findsOneWidget);
    });

    testWidgets('2. Project Description card renders actual description', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PROJECT DESCRIPTION'), findsOneWidget);
      expect(
        find.text('Deep cleaning of a 5-floor commercial office including lobby, meeting rooms...'),
        findsOneWidget,
      );
    });

    testWidgets('3. Requirements checklist renders actual checklist items', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('REQUIREMENTS CHECKLIST'), findsOneWidget);
      expect(find.text('Commercial Equipment'), findsOneWidget);
      expect(find.text('Safety Certified Staff'), findsOneWidget);
      expect(find.text('Insurance Required'), findsOneWidget);
    });

    testWidgets('4. Attached documents render with document preview', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ATTACHED DOCUMENTS'), findsOneWidget);
      expect(find.text('FloorPlan.pdf'), findsOneWidget);
      expect(find.text('2.8 MB'), findsOneWidget);
      expect(find.text('Scope.pdf'), findsOneWidget);
      expect(find.text('1.2 MB'), findsOneWidget);
    });

    testWidgets('5. Decline button opens confirmation dialog and processes decline', (tester) async {
      final repo = FakeDetailsProviderRfqRepository();

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final declineBtn = find.byKey(const Key('provider_btn_rfq_decline'));
      await tester.tap(declineBtn);
      await tester.pumpAndSettle();

      expect(find.text('Decline RFQ'), findsOneWidget);
      expect(find.byKey(const Key('provider_decline_reason_input')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('provider_decline_reason_input')),
        'Fully booked for this week',
      );

      final confirmBtn = find.byKey(const Key('provider_btn_dialog_confirm_decline'));
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(repo.declined, isTrue);
      expect(repo.declineReason, 'Fully booked for this week');
    });

    testWidgets('6. Accept RFQ button navigates to Confirm Availability screen', (tester) async {
      final repo = FakeDetailsProviderRfqRepository();

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final acceptBtn = find.byKey(const Key('provider_btn_rfq_accept'));
      await tester.tap(acceptBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderConfirmAvailabilityScreen), findsOneWidget);
      expect(find.text('Confirm Availability'), findsOneWidget);
    });

    testWidgets('7. Header displays "Rqt Details" title and circular back button', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rqt Details'), findsOneWidget);
      expect(find.byKey(const Key('provider_rfq_details_back_button')), findsOneWidget);
    });

    testWidgets('8. Hero image renders commercial cleaning photograph', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderRfqDetailsScreen(
            rfqId: 'RFQ-123',
            rfqModel: sampleRfq,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsWidgets);
    });

    testWidgets('9. Responsive layout renders cleanly across 360dp, 390dp, and 428dp widths', (tester) async {
      for (final width in [360.0, 390.0, 428.0]) {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;

        await tester.pumpWidget(
          buildTestApp(
            child: const ProviderRfqDetailsScreen(
              rfqId: 'RFQ-123',
              rfqModel: sampleRfq,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: 'No layout overflow on width $width');
        expect(find.text('PROJECT INFORMATION'), findsOneWidget);
        expect(find.text('Office Cleaning'), findsOneWidget);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}

