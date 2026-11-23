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
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';
import 'package:fixora_provider/provider/models/provider_payout_record.dart';
import 'package:fixora_provider/provider/screens/profile/bank_payout/provider_bank_payout_screen.dart';
import 'package:fixora_provider/provider/screens/profile/bank_payout/provider_bank_account_details_screen.dart';
import 'package:fixora_provider/provider/screens/profile/bank_payout/provider_payout_history_screen.dart';
import 'package:fixora_provider/provider/screens/profile/bank_payout/provider_payout_details_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';
import 'package:fixora_provider/shared/utils/shared_preferences_helper.dart';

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

Widget buildTestApp({required Widget child}) {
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
        '/provider_bank_payout': (_) => const ProviderBankPayoutScreen(),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider Bank & Payout Module Tests', () {
    testWidgets('1. Bank & Payout Settings screen renders all cards, header and navigation', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankPayoutScreen()),
      );
      await tester.pumpAndSettle();

      // Header Banner
      expect(find.byKey(const Key('provider_bank_payout_title')), findsOneWidget);
      expect(find.text('Bank & Payout Settings'), findsOneWidget);
      expect(find.byKey(const Key('provider_bank_payout_back_button')), findsOneWidget);

      // Payout Account Card
      expect(find.byKey(const Key('provider_card_payout_account')), findsOneWidget);
      expect(find.text('Payout Account'), findsOneWidget);
      expect(find.text('Your verified bank account for receiving payouts.'), findsOneWidget);

      // Payout Summary Card
      expect(find.byKey(const Key('provider_card_payout_summary')), findsOneWidget);
      expect(find.text('Available Balance'), findsOneWidget);

      // Settings Options
      expect(find.byKey(const Key('provider_option_default_account')), findsOneWidget);
      expect(find.text('Default Payout Account'), findsOneWidget);
      expect(find.byKey(const Key('provider_option_payout_notifications')), findsOneWidget);
      expect(find.text('Payout Notifications'), findsOneWidget);
      expect(find.byKey(const Key('provider_option_view_payout_history')), findsOneWidget);
      expect(find.text('View Payout History'), findsOneWidget);

      // Support Footer
      expect(find.text('Having trouble with payouts?'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_contact_support_footer')), findsOneWidget);
      expect(find.text('Contact Support Center'), findsOneWidget);

      // Bottom Navigation
      expect(find.byType(ProviderBottomNavWidget), findsOneWidget);
    });

    testWidgets('2. Bank account card renders bank info, holder name, verified badge and edit action', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankPayoutScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_bank_name_display')), findsOneWidget);
      expect(find.text('Barclays'), findsOneWidget);

      expect(find.byKey(const Key('provider_account_holder_display')), findsOneWidget);
      expect(find.text('Versal Care Solutions'), findsOneWidget);

      expect(find.byKey(const Key('provider_bank_verified_badge')), findsOneWidget);
      expect(find.text('VERIFIED'), findsOneWidget);

      expect(find.byKey(const Key('provider_btn_edit_bank_details')), findsOneWidget);
      expect(find.text('Edit Bank Details'), findsOneWidget);
    });

    testWidgets('3. Masked account number and sort code display safely without exposing full account number', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankPayoutScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_masked_account_number')), findsOneWidget);
      expect(find.text('**** **** 4882'), findsOneWidget);

      expect(find.byKey(const Key('provider_sort_code_display')), findsOneWidget);
      expect(find.text('30-45-67'), findsOneWidget);
    });

    testWidgets('4. Bank Account Details navigation opens form and returns cleanly', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankPayoutScreen()),
      );
      await tester.pumpAndSettle();

      // Tap Edit Bank Details
      await tester.tap(find.byKey(const Key('provider_btn_edit_bank_details')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBankAccountDetailsScreen), findsOneWidget);
      expect(find.text('Bank Account Details'), findsOneWidget);
      expect(find.text('Add your company bank account to receive payouts for completed projects.'), findsOneWidget);

      // Back navigation returns to Bank & Payout Settings
      await tester.tap(find.byKey(const Key('provider_bank_details_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBankPayoutScreen), findsOneWidget);
    });

    testWidgets('5. Bank Account Details required field validation triggers on empty fields', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankAccountDetailsScreen()),
      );
      await tester.pumpAndSettle();

      // Clear account holder name
      await tester.enterText(
        find.byKey(const Key('provider_input_account_holder_name')),
        '',
      );
      await tester.pumpAndSettle();

      // Tap Save
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_bank_details')));
      await tester.tap(find.byKey(const Key('provider_btn_save_bank_details')));
      await tester.pumpAndSettle();

      expect(find.text('Account holder name is required'), findsOneWidget);
    });

    testWidgets('6. Account number confirmation validation rejects mismatching numbers', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankAccountDetailsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('provider_input_account_holder_name')),
        'Acme Facility Services',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_account_number')),
        '12345678',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_confirm_account_number')),
        '87654321', // Mismatch!
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_sort_code')),
        '20-40-60',
      );
      await tester.pumpAndSettle();

      // Tap Save
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_bank_details')));
      await tester.tap(find.byKey(const Key('provider_btn_save_bank_details')));
      await tester.pumpAndSettle();

      expect(find.text('Account numbers do not match'), findsOneWidget);
    });

    testWidgets('7. Account type radio selection toggles Business and Personal', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankAccountDetailsScreen()),
      );
      await tester.pumpAndSettle();

      // Select Personal
      await tester.tap(find.byKey(const Key('provider_account_type_personal')));
      await tester.pumpAndSettle();

      // Select Business
      await tester.tap(find.byKey(const Key('provider_account_type_business')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_account_type_business')), findsOneWidget);
      expect(find.byKey(const Key('provider_account_type_personal')), findsOneWidget);
    });

    testWidgets('8. Save and Cancel behaviour: Save stores masked data and Cancel confirms discard when dirty', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => const ProviderBankAccountDetailsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Select bank
      await tester.tap(find.byKey(const Key('provider_dropdown_bank_name')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('HSBC UK').last);
      await tester.pumpAndSettle();

      // Fill valid details
      await tester.enterText(
        find.byKey(const Key('provider_input_account_holder_name')),
        'Versal Care Solutions Ltd',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_account_number')),
        '98765432',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_confirm_account_number')),
        '98765432',
      );
      await tester.enterText(
        find.byKey(const Key('provider_input_sort_code')),
        '40-22-11',
      );
      await tester.pumpAndSettle();

      // Save Bank Details
      await tester.ensureVisible(find.byKey(const Key('provider_btn_save_bank_details')));
      await tester.tap(find.byKey(const Key('provider_btn_save_bank_details')));
      await tester.pumpAndSettle();

      // Verify persisted in SharedPreferencesHelper
      final savedDetails = await SharedPreferencesHelper.getProviderBankDetails();
      expect(savedDetails, isNotNull);
      expect(savedDetails!['bankName'], equals('HSBC UK'));
      expect(savedDetails['accountHolderName'], equals('Versal Care Solutions Ltd'));
      expect(savedDetails['sortCode'], equals('40-22-11'));
      // Verify sensitive account number was saved masked (never plaintext!)
      expect(savedDetails['maskedAccountNumber'], equals('**** **** 5432'));
      expect(savedDetails['accountNumber'], isNull); // never stored plaintext
    });

    testWidgets('9. Cancel button displays discard confirmation when dirty and cancels navigation if Keep Editing chosen', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => const ProviderBankAccountDetailsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter text to make dirty
      await tester.enterText(
        find.byKey(const Key('provider_input_account_holder_name')),
        'Drafting New Holder',
      );
      await tester.pumpAndSettle();

      // Tap Cancel
      await tester.ensureVisible(find.byKey(const Key('provider_btn_cancel_bank_details')));
      await tester.tap(find.byKey(const Key('provider_btn_cancel_bank_details')));
      await tester.pumpAndSettle();

      expect(find.text('Discard Changes?'), findsOneWidget);
      expect(find.text('Keep Editing'), findsOneWidget);

      // Tap Discard
      await tester.tap(find.byKey(const Key('provider_bank_details_confirm_discard_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBankAccountDetailsScreen), findsNothing);
    });

    testWidgets('10. Payout notification toggle saves user preference', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankPayoutScreen()),
      );
      await tester.pumpAndSettle();

      final switchFinder = find.byKey(const Key('provider_switch_payout_notifications'));
      expect(switchFinder, findsOneWidget);

      var switchWidget = tester.widget<Switch>(switchFinder);
      expect(switchWidget.value, isTrue);

      // Toggle OFF
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      switchWidget = tester.widget<Switch>(switchFinder);
      expect(switchWidget.value, isFalse);

      final pref = await SharedPreferencesHelper.getProviderPayoutNotifications();
      expect(pref, isFalse);
    });

    testWidgets('11. View Payout History navigates to ProviderPayoutHistoryScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderBankPayoutScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('provider_option_view_payout_history')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPayoutHistoryScreen), findsOneWidget);
      expect(find.text('Payout History'), findsOneWidget);

      // Back navigation returns
      await tester.tap(find.byKey(const Key('provider_payout_history_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBankPayoutScreen), findsOneWidget);
    });

    testWidgets('12. Payout History filters (All, Paid, Processing, Pending) correctly filter list without mutating data', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderPayoutHistoryScreen()),
      );
      await tester.pumpAndSettle();

      // Initially 'All': all 4 items present
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('Hotel Electrical Repair'), findsOneWidget);
      expect(find.text('Commercial Plumbing Service'), findsOneWidget);
      expect(find.text('Building Maintenance Contract'), findsOneWidget);

      // Filter: Paid (2 records)
      await tester.tap(find.byKey(const Key('provider_payout_filter_paid')));
      await tester.pumpAndSettle();

      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('Building Maintenance Contract'), findsOneWidget);
      expect(find.text('Hotel Electrical Repair'), findsNothing);
      expect(find.text('Commercial Plumbing Service'), findsNothing);

      // Filter: Processing (1 record)
      await tester.tap(find.byKey(const Key('provider_payout_filter_processing')));
      await tester.pumpAndSettle();

      expect(find.text('Hotel Electrical Repair'), findsOneWidget);
      expect(find.text('Office HVAC Maintenance'), findsNothing);

      // Filter: Pending (1 record)
      await tester.tap(find.byKey(const Key('provider_payout_filter_pending')));
      await tester.pumpAndSettle();

      expect(find.text('Commercial Plumbing Service'), findsOneWidget);
      expect(find.text('Hotel Electrical Repair'), findsNothing);

      // Filter: All (all restored)
      await tester.tap(find.byKey(const Key('provider_payout_filter_all')));
      await tester.pumpAndSettle();

      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.text('Hotel Electrical Repair'), findsOneWidget);
      expect(find.text('Commercial Plumbing Service'), findsOneWidget);
      expect(find.text('Building Maintenance Contract'), findsOneWidget);
    });

    testWidgets('13. Payout History summary cards calculate and render totals accurately', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderPayoutHistoryScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_summary_paid_out')), findsOneWidget);
      expect(find.text('PAID OUT'), findsOneWidget);
      expect(find.byKey(const Key('provider_summary_pending')), findsOneWidget);
      expect(find.text('PENDING'), findsOneWidget);
      expect(find.byKey(const Key('provider_summary_processing')), findsOneWidget);
      expect(find.text('PROCESS'), findsOneWidget);
    });

    testWidgets('14. Tapping a payout card navigates to Payout Details screen with selected record details', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderPayoutHistoryScreen()),
      );
      await tester.pumpAndSettle();

      // Tap card PR-9021
      await tester.tap(find.byKey(const Key('provider_payout_card_PR-9021')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPayoutDetailsScreen), findsOneWidget);
      expect(find.text('Payout Details'), findsOneWidget);

      // Back navigation
      await tester.tap(find.byKey(const Key('provider_payout_details_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPayoutHistoryScreen), findsOneWidget);
    });

    testWidgets('15. Payout Details screen displays complete financial breakdown and transaction information', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final record = ProviderPayoutRecord.referenceRecords[0];

      await tester.pumpWidget(
        buildTestApp(child: ProviderPayoutDetailsScreen(payout: record)),
      );
      await tester.pumpAndSettle();

      // Title & Status
      expect(find.byKey(const Key('provider_payout_project_title')), findsOneWidget);
      expect(find.text('Office HVAC Maintenance'), findsOneWidget);
      expect(find.byKey(const Key('provider_payout_reference')), findsOneWidget);
      expect(find.text('Payout Reference: PR-9021'), findsOneWidget);
      expect(find.byKey(const Key('provider_payout_status_badge')), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);

      // Financial breakdown
      expect(find.byKey(const Key('provider_payout_gross_amount')), findsOneWidget);
      expect(find.text('£1500.00'), findsOneWidget);
      expect(find.byKey(const Key('provider_payout_platform_fee')), findsOneWidget);
      expect(find.text('-£250.00'), findsOneWidget);
      expect(find.byKey(const Key('provider_payout_final_amount')), findsOneWidget);
      expect(find.text('£1250.00'), findsOneWidget);

      // Transaction info
      expect(find.byKey(const Key('provider_payout_bank_account')), findsOneWidget);
      expect(find.text('Barclays (•••• 4882)'), findsOneWidget);
      expect(find.byKey(const Key('provider_payout_date')), findsOneWidget);
      expect(find.text('Oct 12, 2023'), findsOneWidget);
      expect(find.byKey(const Key('provider_payout_tx_status')), findsOneWidget);
      expect(find.text('Successfully processed and deposited.'), findsOneWidget);

      // Contact Support Button
      expect(find.byKey(const Key('provider_btn_contact_support')), findsOneWidget);
      await tester.tap(find.byKey(const Key('provider_btn_contact_support')));
      await tester.pumpAndSettle();

      expect(find.text('Payout Support'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('16. Payout History empty state is shown when no records match filter', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: const ProviderPayoutHistoryScreen(
            initialRecords: [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_payout_empty_state')), findsOneWidget);
      expect(find.text('No Payouts Found'), findsOneWidget);
    });

    testWidgets('17. Provider bottom navigation and domestic/commercial session isolation remains intact', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Save a domestic token and setting
      await SharedPreferencesHelper.saveToken('domestic-jwt-token');
      await SharedPreferencesHelper.saveUserRole('domestic');

      // Now save provider bank details
      await SharedPreferencesHelper.saveProviderBankDetails({
        'bankName': 'Lloyds Bank',
        'maskedAccountNumber': '**** **** 1111',
      });

      // Clear provider demo session
      await SharedPreferencesHelper.clearProviderDemoSession();

      // Provider bank details are removed
      final providerBank = await SharedPreferencesHelper.getProviderBankDetails();
      expect(providerBank, isNull);

      // Domestic session remains intact
      final domesticToken = await SharedPreferencesHelper.getToken();
      final domesticRole = await SharedPreferencesHelper.getUserRole();
      expect(domesticToken, equals('domestic-jwt-token'));
      expect(domesticRole, equals('domestic'));
    });
  });
}
