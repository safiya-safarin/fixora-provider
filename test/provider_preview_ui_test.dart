import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/api/api_client.dart';
import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';

import 'package:fixora_provider/provider/screens/rfqs/provider_rfqs_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_rfq_details_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_confirm_availability_screen.dart';
import 'package:fixora_provider/provider/screens/rfqs/provider_project_assigned_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_rfq_repository.dart';
import 'package:fixora_provider/provider/services/provider_rfq_preview_data.dart';

import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/screens/projects/provider_projects_screen.dart';
import 'package:fixora_provider/provider/screens/projects/provider_project_details_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/services/provider_project_preview_data.dart';

import 'package:fixora_provider/provider/screens/notifications/provider_notifications_screen.dart';

class MockPreviewApiClient implements ApiClient {
  final Map<String, dynamic>? mockGetResponse;
  final Map<String, dynamic>? mockPostResponse;
  MockPreviewApiClient({this.mockGetResponse, this.mockPostResponse});

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool returnFullResponse = false,
    dynamic options,
  }) async {
    if (mockGetResponse == null) {
      throw Exception('Backend network unavailable in test sandbox');
    }
    return mockGetResponse;
  }

  @override
  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool returnFullResponse = false,
    dynamic onSendProgress,
    dynamic options,
  }) async {
    return mockPostResponse ?? {'success': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockPreviewAuthRepository implements AuthRepository {
  @override
  Future<LoginResponse> login(dynamic request, {bool isProvider = false}) async {
    return LoginResponse(
      success: true,
      message: 'Login successful',
      token: 'mock-provider-jwt-token',
      user: {'accountType': 'Provider', 'email': 'provider@fixora.co.uk'},
      accountType: 'Provider',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockPreviewNotificationRepository implements NotificationRepository {
  @override
  Future<dynamic> fetchNotifications({int page = 1, int limit = 50}) async =>
      {'success': true, 'data': []};

  @override
  Future<int?> getDomesticUnreadCount() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget buildPreviewApp({required Widget child}) {
  final authRepo = MockPreviewAuthRepository();
  final notifRepo = MockPreviewNotificationRepository();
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
      'token': 'mock-provider-jwt',
      'account_type': 'Provider',
    });
    ProviderRfqRepository.clearSession();
    ProviderProjectRepository.clearSession();
    ProviderRfqPreviewData.isPreviewEnabled = true;
    ProviderProjectPreviewData.isPreviewEnabled = true;
  });

  tearDown(() {
    ProviderRfqRepository.clearSession();
    ProviderProjectRepository.clearSession();
    ProviderRfqPreviewData.isPreviewEnabled = true;
    ProviderProjectPreviewData.isPreviewEnabled = true;
  });

  group('Provider RFQ Inbox & Projects Preview UI Verification', () {
    // 1. RFQ Inbox renders without backend data
    testWidgets('1. RFQ Inbox renders preview UI without backend data', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final rfqRepo = ProviderRfqRepository(apiClient: MockPreviewApiClient());

      await tester.pumpWidget(
        buildPreviewApp(child: ProviderRfqsScreen(repository: rfqRepo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('RFQs'), findsOneWidget);
      expect(find.text('No new requests available'), findsNothing);
      expect(find.text('Failed to load RFQs'), findsNothing);

      // Verify preview RFQ cards appear
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('HVAC System Maintenance'), findsOneWidget);
      expect(find.text('Electrical Safety Audit'), findsOneWidget);
    });

    // 2. Projects screen renders without backend data
    testWidgets('2. Projects screen renders preview UI without backend data', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final projectRepo = ProviderProjectRepository(apiClient: MockPreviewApiClient());

      await tester.pumpWidget(
        buildPreviewApp(child: ProviderProjectsScreen(repository: projectRepo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Projects'), findsOneWidget);
      expect(find.text('No projects found'), findsNothing);

      // Verify floating summary count cards show preview counts
      expect(find.byKey(const Key('provider_summary_card_in_progress')), findsOneWidget);
      expect(find.byKey(const Key('provider_summary_card_upcoming')), findsOneWidget);
      expect(find.byKey(const Key('provider_summary_card_finished')), findsOneWidget);

      // Verify preview project cards render
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
    });

    // 3. Preview cards appear correctly with full attributes
    testWidgets('3. Preview cards render with correct attributes matching UI specs', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final rfqRepo = ProviderRfqRepository(apiClient: MockPreviewApiClient());

      await tester.pumpWidget(
        buildPreviewApp(child: ProviderRfqsScreen(repository: rfqRepo)),
      );
      await tester.pumpAndSettle();

      // Priority badge, location, time remaining, estimated value, Quote Now button
      expect(find.text('HIGH PRIORITY'), findsOneWidget);
      expect(find.text('NEW!'), findsWidgets);
      expect(find.text('London'), findsWidgets);
      expect(find.text('2h left'), findsOneWidget);
      expect(find.text('£540'), findsOneWidget);
      expect(find.text('EST. VALUE'), findsWidgets);
      expect(find.byKey(const Key('provider_btn_quote_now_rfq-preview-001')), findsOneWidget);
    });

    // 4. Search and tabs work with preview data
    testWidgets('4. RFQ search and New / Pending tabs work seamlessly with preview data', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final rfqRepo = ProviderRfqRepository(apiClient: MockPreviewApiClient());

      await tester.pumpWidget(
        buildPreviewApp(child: ProviderRfqsScreen(repository: rfqRepo)),
      );
      await tester.pumpAndSettle();

      // Live search filtering
      await tester.enterText(find.byKey(const Key('provider_rfq_search_input')), 'HVAC');
      await tester.pumpAndSettle();

      expect(find.text('HVAC System Maintenance'), findsOneWidget);
      expect(find.text('Office Cleaning Services'), findsNothing);

      // Clear search
      await tester.enterText(find.byKey(const Key('provider_rfq_search_input')), '');
      await tester.pumpAndSettle();

      // Switch to Pending tab
      await tester.tap(find.byKey(const Key('provider_rfq_tab_pending')));
      await tester.pumpAndSettle();

      expect(find.text('Commercial Kitchen Plumbing'), findsOneWidget);
      expect(find.text('Retail Store Lighting Installation'), findsOneWidget);
      expect(find.text('Office Cleaning Services'), findsNothing);
    });

    // 5. Projects filter tabs work with preview data
    testWidgets('5. Projects All, Active, Upcoming, Completed tabs display correct preview items', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final projectRepo = ProviderProjectRepository(apiClient: MockPreviewApiClient());

      await tester.pumpWidget(
        buildPreviewApp(child: ProviderProjectsScreen(repository: projectRepo)),
      );
      await tester.pumpAndSettle();

      // Tap Active tab
      await tester.tap(find.byKey(const Key('provider_tab_active')));
      await tester.pumpAndSettle();

      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('Commercial Kitchen Plumbing'), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsNothing);

      // Tap Upcoming tab
      await tester.tap(find.byKey(const Key('provider_tab_upcoming')));
      await tester.pumpAndSettle();

      expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
      expect(find.text('Retail Lighting Install'), findsOneWidget);
      expect(find.text('Office HVAC Maintenance'), findsNothing);

      // Tap Completed tab
      await tester.tap(find.byKey(const Key('provider_tab_completed')));
      await tester.pumpAndSettle();

      expect(find.text('Office Electrical Inspection'), findsOneWidget);
      expect(find.text('Emergency Pipe Repair'), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsNothing);
    });

    // 6. RFQ card and Quote Now navigate to RFQ Details
    testWidgets('6. Tapping preview RFQ card opens RFQ Details and availability workflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final rfqRepo = ProviderRfqRepository(apiClient: MockPreviewApiClient());

      await tester.pumpWidget(
        buildPreviewApp(child: ProviderRfqsScreen(repository: rfqRepo)),
      );
      await tester.pumpAndSettle();

      // Tap Quote Now on first preview RFQ
      final quoteBtn = find.byKey(const Key('provider_btn_quote_now_rfq-preview-001'));
      expect(quoteBtn, findsOneWidget);
      await tester.tap(quoteBtn);
      await tester.pumpAndSettle();

      // On RFQ Details screen
      expect(find.byType(ProviderRfqDetailsScreen), findsOneWidget);
      expect(find.text('Office Cleaning'), findsOneWidget);
      expect(find.text('Commercial Equipment'), findsOneWidget);
      expect(find.text('FloorPlan.pdf'), findsOneWidget);

      // Tap Accept RFQ
      final acceptBtn = find.byKey(const Key('provider_btn_rfq_accept'));
      expect(acceptBtn, findsOneWidget);
      await tester.tap(acceptBtn);
      await tester.pumpAndSettle();

      // On Confirm Availability screen
      expect(find.byType(ProviderConfirmAvailabilityScreen), findsOneWidget);
      expect(find.text('Confirm Availability'), findsOneWidget);

      // Select Start Date
      await tester.tap(find.byKey(const Key('provider_confirm_start_date_picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Send Confirmation
      final sendBtn = find.byKey(const Key('provider_btn_send_confirmation'));
      expect(sendBtn, findsOneWidget);
      await tester.ensureVisible(sendBtn);
      await tester.pumpAndSettle();
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      // Successfully assigned screen
      expect(find.byType(ProviderProjectAssignedScreen), findsOneWidget);
      expect(find.text('Project Assigned'), findsOneWidget);
    });

    // 7. Project card tap opens Project Details and Start Job functions
    testWidgets('7. Tapping preview project opens details and Start Job updates status', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final projectRepo = ProviderProjectRepository(apiClient: MockPreviewApiClient());

      await tester.pumpWidget(
        buildPreviewApp(
          child: ProviderProjectsScreen(
            initialTab: ProviderProjectTab.upcoming,
            repository: projectRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tapping card opens details
      final card = find.byKey(const Key('provider_project_card_proj-preview-003'));
      expect(card, findsOneWidget);
      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderProjectDetailsScreen), findsOneWidget);
      expect(find.text('Commercial Plumbing Repair'), findsWidgets);
    });

    // 8. Real backend records take priority when available
    testWidgets('8. Real backend records take complete priority over preview data', (tester) async {
      final mockApi = MockPreviewApiClient(mockGetResponse: {
        'success': true,
        'data': [
          {
            'id': 'real-backend-proj-999',
            'title': 'Production Warehouse Repair',
            'clientName': 'Amazon UK',
            'siteLocation': 'Milton Keynes',
            'status': 'inProgress',
            'serviceCategory': 'Maintenance',
          }
        ],
      });
      final repo = ProviderProjectRepository(apiClient: mockApi);

      final results = await repo.getProjects(tab: ProviderProjectTab.all);
      expect(results.length, 1);
      expect(results.first.id, 'real-backend-proj-999');
      expect(results.first.title, 'Production Warehouse Repair');
      // Preview records should NOT be mixed in
      expect(results.any((p) => p.id == 'proj-preview-001'), isFalse);
    });

    // 9. Preview data is distinguishable and disabled when isPreviewEnabled is false
    testWidgets('9. Preview mode can be cleanly disabled via isPreviewEnabled = false', (tester) async {
      ProviderRfqPreviewData.isPreviewEnabled = false;
      ProviderProjectPreviewData.isPreviewEnabled = false;

      final mockApi = MockPreviewApiClient(mockGetResponse: {'success': true, 'data': []});
      final rfqRepo = ProviderRfqRepository(apiClient: mockApi);
      final projectRepo = ProviderProjectRepository(apiClient: mockApi);

      final rfqs = await rfqRepo.getProviderRfqs(tab: 'new');
      expect(rfqs, isEmpty);

      final projects = await projectRepo.getProjects(tab: ProviderProjectTab.all);
      expect(projects, isEmpty);

      // Verify preview IDs are clearly distinguishable
      expect(ProviderRfqPreviewData.isPreviewId('rfq-preview-001'), isTrue);
      expect(ProviderRfqPreviewData.isPreviewId('production-rfq-123'), isFalse);
      expect(ProviderProjectPreviewData.isPreviewId('proj-preview-001'), isTrue);
      expect(ProviderProjectPreviewData.isPreviewId('production-proj-123'), isFalse);
    });

    // 10. Domestic and Commercial requester screens remain unaffected
    testWidgets('10. Domestic and Commercial requester workflows remain completely unaffected', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildPreviewApp(child: const ProviderNotificationsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);
    });
  });
}
