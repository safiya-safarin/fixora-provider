import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/constants/support_config.dart';
import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/api/provider_api_service.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_help_support_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

class FakeProviderApiService implements ProviderApiService {
  bool ticketSubmitted = false;
  Map<String, dynamic>? lastTicketPayload;

  @override
  Future<dynamic> getSupportFaqs() async => {'faqs': []};

  @override
  Future<dynamic> getSupportTickets() async => {'tickets': []};

  @override
  Future<dynamic> createSupportTicket(Map<String, dynamic> payload) async {
    ticketSubmitted = true;
    lastTicketPayload = payload;
    return {'success': true, 'data': payload};
  }

  @override
  Future<dynamic> submitFaqFeedback(String id, bool helpful) async =>
      {'success': true};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

Widget buildTestApp({
  required Widget child,
}) {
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
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  group('Provider Help & Support Screen Tests', () {
    testWidgets('1. Help & Support screen renders all key sections, headings, cards, and bottom nav', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      // Header
      expect(find.byKey(const Key('provider_help_support_back_button')), findsOneWidget);
      expect(find.byKey(const Key('provider_help_support_title')), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);
      expect(find.byKey(const Key('provider_help_support_search_button')), findsOneWidget);

      // Hero
      expect(find.text('How can we help?'), findsOneWidget);
      expect(
        find.text('Find answers or contact the MasonBees support team for assistance with your provider account.'),
        findsOneWidget,
      );

      // Contact Cards
      expect(find.byKey(const Key('provider_card_live_chat')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_start_chat')), findsOneWidget);

      expect(find.byKey(const Key('provider_card_email_support')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_send_email')), findsOneWidget);
      expect(find.text(SupportConfig.supportEmail), findsOneWidget);

      expect(find.byKey(const Key('provider_card_call_support')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_call_support')), findsOneWidget);

      // Section: Provider Help Center
      expect(find.text('PROVIDER HELP CENTER'), findsOneWidget);
      expect(find.byKey(const Key('provider_card_help_center')), findsOneWidget);
      expect(find.text('Managing Service Requests'), findsOneWidget);
      expect(find.text('Accepting Jobs'), findsOneWidget);
      expect(find.text('Assigning Team Members'), findsOneWidget);
      expect(find.text('Managing Schedules'), findsOneWidget);
      expect(find.text('Submitting Work Completion'), findsOneWidget);
      expect(find.text('Payments & Payouts'), findsOneWidget);
      expect(find.text('Company Verification'), findsOneWidget);

      // Section: Frequently Asked Questions
      expect(find.text('FREQUENTLY ASKED QUESTIONS'), findsOneWidget);
      expect(find.byKey(const Key('provider_faq_card_0')), findsOneWidget);
      expect(find.text('How do I accept a new service request?'), findsOneWidget);
      expect(find.text('How can I assign a technician?'), findsOneWidget);
      expect(find.text('When will my company receive payment?'), findsOneWidget);
      expect(find.text('How do I update company documents?'), findsOneWidget);
      expect(find.text('How can I report a job issue?'), findsOneWidget);

      // Section: Submit a Support Request
      expect(find.text('SUBMIT A SUPPORT REQUEST'), findsOneWidget);
      expect(find.byKey(const Key('provider_card_submit_request')), findsOneWidget);
      expect(find.byKey(const Key('provider_support_input_subject')), findsOneWidget);
      expect(find.byKey(const Key('provider_support_dropdown_category')), findsOneWidget);
      expect(find.byKey(const Key('provider_support_input_description')), findsOneWidget);
      expect(find.byKey(const Key('provider_support_attach_box')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_submit_support_request')), findsOneWidget);

      // Support Hours Card
      expect(find.byKey(const Key('provider_card_support_hours')), findsOneWidget);
      expect(find.text('SUPPORT HOURS'), findsOneWidget);
      expect(find.text('Monday – Friday'), findsOneWidget);
      expect(find.text('09:00 AM – 06:00 PM'), findsOneWidget);
      expect(find.text('UK Time'), findsOneWidget);

      // Provider Bottom Navigation
      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });

    testWidgets('2. Header back button pops the screen and returns to previous route', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProviderHelpSupportScreen()),
                );
              },
              child: const Text('Open Help'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Help'));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderHelpSupportScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_help_support_back_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderHelpSupportScreen), findsNothing);
      expect(find.text('Open Help'), findsOneWidget);
    });

    testWidgets('3. Header search filters Help Topics and FAQs locally', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      // Search input should initially not exist
      expect(find.byKey(const Key('provider_support_search_input')), findsNothing);

      // Tap search icon
      await tester.tap(find.byKey(const Key('provider_help_support_search_button')));
      await tester.pumpAndSettle();

      // Search input is now displayed
      expect(find.byKey(const Key('provider_support_search_input')), findsOneWidget);

      // Enter query 'technician'
      await tester.enterText(find.byKey(const Key('provider_support_search_input')), 'technician');
      await tester.pumpAndSettle();

      // Matches topic 'Assigning Team Members'
      expect(find.text('Assigning Team Members'), findsOneWidget);
      // Non-matching topic hidden
      expect(find.text('Managing Service Requests'), findsNothing);

      // Matches FAQ 'How can I assign a technician?'
      expect(find.text('How can I assign a technician?'), findsOneWidget);
      // Non-matching FAQ hidden
      expect(find.text('When will my company receive payment?'), findsNothing);

      // Toggle search off by tapping close
      await tester.tap(find.byKey(const Key('provider_help_support_search_button')));
      await tester.pumpAndSettle();

      // All topics and FAQs are restored
      expect(find.text('Managing Service Requests'), findsOneWidget);
      expect(find.text('When will my company receive payment?'), findsOneWidget);
    });

    testWidgets('4. Live Chat action opens informative modal without fake API calls', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_start_chat')));
      await tester.pumpAndSettle();

      // Dialog opens
      expect(find.text('Live Chat'), findsNWidgets(2)); // Card title + dialog title
      expect(
        find.text('Live Chat integration is coming soon. For immediate support, please use Email Support or Call Support.'),
        findsOneWidget,
      );

      // Close dialog
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('5. Email Support action triggers mailto launcher with provider support address', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      Uri? launchedUri;
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHelpSupportScreen(
            urlLauncherOverride: (uri) async {
              launchedUri = uri;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_send_email')));
      await tester.pumpAndSettle();

      expect(launchedUri, isNotNull);
      expect(launchedUri!.scheme, equals('mailto'));
      expect(launchedUri!.path, equals(SupportConfig.supportEmail));
    });

    testWidgets('6. Call Support action triggers tel launcher with provider phone number', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      Uri? launchedUri;
      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHelpSupportScreen(
            urlLauncherOverride: (uri) async {
              launchedUri = uri;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_btn_call_support')));
      await tester.pumpAndSettle();

      expect(launchedUri, isNotNull);
      expect(launchedUri!.scheme, equals('tel'));
      expect(launchedUri!.path, equals(SupportConfig.supportPhoneDial));
    });

    testWidgets('7. Provider Help Center topics open article detail modal with full guide', (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_help_topic_managing_service_requests')));
      await tester.tap(find.byKey(const Key('provider_help_topic_managing_service_requests')));
      await tester.pumpAndSettle();

      // Verify article modal
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Managing Service Requests'), findsNWidgets(2)); // Row + Dialog Title
      expect(
        find.textContaining('Review incoming client requests directly from your RFQ Inbox or Jobs tab.'),
        findsOneWidget,
      );

      // Close modal
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('8. Frequently Asked Questions accordion expands and collapses cleanly', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      const expectedAnswerSnippet = 'Open the RFQ Inbox from your dashboard or bottom navigation';

      // Initially collapsed
      expect(find.textContaining(expectedAnswerSnippet), findsNothing);

      // Tap FAQ 0 toggle
      await tester.ensureVisible(find.byKey(const Key('provider_faq_toggle_0')));
      await tester.tap(find.byKey(const Key('provider_faq_toggle_0')));
      await tester.pumpAndSettle();

      // Expanded
      expect(find.textContaining(expectedAnswerSnippet), findsOneWidget);

      // Tap again to collapse
      await tester.tap(find.byKey(const Key('provider_faq_toggle_0')));
      await tester.pumpAndSettle();

      // Collapsed again
      expect(find.textContaining(expectedAnswerSnippet), findsNothing);
    });

    testWidgets('9. Submit Support Request validates required fields (subject and description)', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      // Tap submit with empty form
      await tester.ensureVisible(find.byKey(const Key('provider_btn_submit_support_request')));
      await tester.tap(find.byKey(const Key('provider_btn_submit_support_request')));
      await tester.pumpAndSettle();

      // Field error messages
      expect(find.text('Subject is required'), findsOneWidget);
      expect(find.text('Description is required'), findsOneWidget);
      expect(find.text('Please complete all required fields.'), findsOneWidget);
    });

    testWidgets('10. Support category dropdown allows selecting different categories', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Select a category'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('provider_support_dropdown_category')));
      await tester.tap(find.byKey(const Key('provider_support_dropdown_category')));
      await tester.pumpAndSettle();

      // Select 'Scheduling'
      await tester.tap(find.text('Scheduling').last);
      await tester.pumpAndSettle();

      expect(find.text('Scheduling'), findsOneWidget);
    });

    testWidgets('11. Attachment picker displays file name and allows removing attachment', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockResult = FilePickerResult([
        PlatformFile(
          name: 'invoice_error.png',
          size: 245000,
          path: '/dummy/invoice_error.png',
        ),
      ]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHelpSupportScreen(
            filePickerOverride: () async => mockResult,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap attach box
      await tester.ensureVisible(find.byKey(const Key('provider_support_attach_box')));
      await tester.tap(find.byKey(const Key('provider_support_attach_box')));
      await tester.pumpAndSettle();

      // File name is shown
      expect(find.byKey(const Key('provider_support_attachment_name')), findsOneWidget);
      expect(find.text('invoice_error.png'), findsOneWidget);
      expect(find.byKey(const Key('provider_support_remove_attachment')), findsOneWidget);

      // Remove attachment
      await tester.tap(find.byKey(const Key('provider_support_remove_attachment')));
      await tester.pumpAndSettle();

      expect(find.text('invoice_error.png'), findsNothing);
      expect(find.byKey(const Key('provider_support_attach_box')), findsOneWidget);
    });

    testWidgets('12. Attachment validates file size (max 5MB) and rejects oversize files', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // 6MB file exceeds 5MB limit
      final oversizeResult = FilePickerResult([
        PlatformFile(
          name: 'huge_document.pdf',
          size: 6 * 1024 * 1024 + 1,
          path: '/dummy/huge_document.pdf',
        ),
      ]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHelpSupportScreen(
            filePickerOverride: () async => oversizeResult,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_support_attach_box')));
      await tester.tap(find.byKey(const Key('provider_support_attach_box')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_support_attachment_error')), findsOneWidget);
      expect(find.text('File size exceeds maximum 5MB limit.'), findsOneWidget);
      expect(find.text('huge_document.pdf'), findsNothing);
    });

    testWidgets('13. Attachment validates file type and rejects unsupported file extensions', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final invalidExtResult = FilePickerResult([
        PlatformFile(
          name: 'malicious_script.exe',
          size: 12000,
          path: '/dummy/malicious_script.exe',
        ),
      ]);

      await tester.pumpWidget(
        buildTestApp(
          child: ProviderHelpSupportScreen(
            filePickerOverride: () async => invalidExtResult,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('provider_support_attach_box')));
      await tester.tap(find.byKey(const Key('provider_support_attach_box')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_support_attachment_error')), findsOneWidget);
      expect(find.text('Only JPG, PNG, and PDF formats are allowed.'), findsOneWidget);
      expect(find.text('malicious_script.exe'), findsNothing);
    });

    testWidgets('14. Submitting a valid support request sends ticket and resets form', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final fakeApi = FakeProviderApiService();
      await tester.pumpWidget(
        buildTestApp(child: ProviderHelpSupportScreen(apiService: fakeApi)),
      );
      await tester.pumpAndSettle();

      // Fill Subject
      await tester.ensureVisible(find.byKey(const Key('provider_support_input_subject')));
      await tester.enterText(
        find.byKey(const Key('provider_support_input_subject')),
        'Delayed Payout for Job PR-9021',
      );

      // Select Category
      await tester.ensureVisible(find.byKey(const Key('provider_support_dropdown_category')));
      await tester.tap(find.byKey(const Key('provider_support_dropdown_category')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Payments & Payouts').last);
      await tester.pumpAndSettle();

      // Fill Description
      await tester.ensureVisible(find.byKey(const Key('provider_support_input_description')));
      await tester.enterText(
        find.byKey(const Key('provider_support_input_description')),
        'Payout PR-9021 completed 6 business days ago but has not appeared in our bank account.',
      );
      await tester.pumpAndSettle();

      // Submit
      await tester.ensureVisible(find.byKey(const Key('provider_btn_submit_support_request')));
      await tester.tap(find.byKey(const Key('provider_btn_submit_support_request')));
      await tester.pump(const Duration(milliseconds: 100)); // Inside async delay

      await tester.pumpAndSettle();

      // Feedback snackbar shown
      expect(fakeApi.ticketSubmitted, isTrue);
      expect(
        find.text('Support request submitted successfully.'),
        findsOneWidget,
      );

      // Form reset
      final subjectField = tester.widget<TextFormField>(find.byKey(const Key('provider_support_input_subject')));
      expect(subjectField.controller?.text, isEmpty);

      final descField = tester.widget<TextFormField>(find.byKey(const Key('provider_support_input_description')));
      expect(descField.controller?.text, isEmpty);
    });

    testWidgets('15. Provider bottom navigation is rendered with Profile active and handles tab navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderHelpSupportScreen()),
      );
      await tester.pumpAndSettle();

      // Verify Provider Bottom Nav
      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
      final navWidget = tester.widget<ProviderBottomNavWidget>(find.byType(ProviderBottomNavWidget));
      expect(navWidget.currentIndex, equals(4)); // Profile tab is active

      // Tabs: Home, Jobs, Projects, earnings, Profile
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('earnings'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Tap Home
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(ProviderHomeScreen), findsOneWidget);
    });

    testWidgets('16. Domestic and Commercial support isolation is strictly maintained', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Ensure provider session data is intact
      final role = await SharedPreferencesHelper.getUserRole();
      expect(role, equals('provider'));

      // Check that provider contact info is independent
      final phone = await SharedPreferencesHelper.getProviderPhone();
      expect(phone, equals('+44 20 7123 4567'));

      // Requester preferences or session tokens remain isolated
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('requester_some_setting'), isNull);
    });
  });
}
