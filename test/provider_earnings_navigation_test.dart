import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_add_bank_account_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_bank_accounts_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_bank_payout_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_earnings_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_payment_history_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/screens/home/provider_home_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class FlowEarningsRepository implements IProviderEarningsRepository {
  final List<ProviderBankAccount> accounts = [
    ProviderBankAccount.primaryAccount,
    ProviderBankAccount.actionRequiredAccount,
  ];

  @override
  Future<ProviderEarningsSummary> getEarningsSummary() async =>
      ProviderEarningsSummary.reference;

  @override
  Future<List<ProviderEarningsChartPoint>> getEarningsChart(
          {String period = '6months'}) async =>
      ProviderEarningsChartPoint.referenceSeries;

  @override
  Future<List<ProviderEarningTransaction>> getRecentEarnings(
          {int limit = 5}) async =>
      ProviderEarningTransaction.referenceTransactions;

  @override
  Future<List<ProviderEarningTransaction>> getPaymentHistory({
    String? query,
    String? filter,
    DateTimeRange? dateRange,
  }) async =>
      ProviderEarningTransaction.referenceTransactions;

  @override
  Future<ProviderEarningTransaction?> getTransactionDetails(
          String transactionId) async =>
      ProviderEarningTransaction.referenceTransactions.first;

  @override
  Future<List<ProviderBankAccount>> getBankAccounts() async => accounts;

  @override
  Future<ProviderBankAccount> addBankAccount(
      Map<String, dynamic> accountData) async {
    final acc = ProviderBankAccount(
      id: 'BNK-NEW',
      bankName: accountData['bankName'] ?? 'New Bank',
      accountHolderName: accountData['accountHolderName'] ?? 'Holder',
      maskedAccountNumber: '**** 9999',
      ifscOrRouting: '****0000',
    );
    accounts.add(acc);
    return acc;
  }

  @override
  Future<ProviderBankAccount> updateBankAccount(
          String accountId, Map<String, dynamic> accountData) async =>
      ProviderBankAccount.primaryAccount;

  @override
  Future<bool> setPreferredBankAccount(String accountId) async => true;

  @override
  Future<bool> uploadVerificationDocument(
          String accountId, String filePath) async =>
      true;

  @override
  Future<ProviderPayoutPreferences> getPayoutPreferences() async =>
      const ProviderPayoutPreferences();

  @override
  Future<bool> updatePayoutPreferences(
          ProviderPayoutPreferences preferences) async =>
      true;

  @override
  Future<bool> requestPayout({required double amount}) async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
      'user_name': 'Global Services LLC',
    });
  });

  group('Provider Earnings Complete Navigation & Integration Tests', () {
    testWidgets(
        '1. Flow: ProviderHomeScreen -> Earnings Tile -> ProviderEarningsScreen -> View All -> ProviderPaymentHistoryScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: ProviderHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Find and tap Earnings Quick Action button on Home Screen
      final earningsTile = find.byKey(const Key('provider_action_earnings'));
      expect(earningsTile, findsOneWidget);

      await tester.tap(earningsTile);
      await tester.pumpAndSettle();

      // Navigated to ProviderEarningsScreen
      expect(find.byType(ProviderEarningsScreen), findsOneWidget);
      expect(find.text('Earnings'), findsWidgets);

      // Tap View All
      final viewAllBtn = find.byKey(const Key('provider_btn_view_all_earnings'));
      expect(viewAllBtn, findsOneWidget);

      await tester.tap(viewAllBtn);
      await tester.pumpAndSettle();

      // Navigated to ProviderPaymentHistoryScreen
      expect(find.byType(ProviderPaymentHistoryScreen), findsOneWidget);
      expect(find.text('Payment History'), findsOneWidget);
    });

    testWidgets(
        '2. Flow: ProviderEarningsScreen -> Bank & Payout Settings -> Add Bank Account -> Save -> Pop back',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = FlowEarningsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Bank & Payout Settings
      final settingsBtn =
          find.byKey(const Key('provider_btn_bank_payout_settings'));
      expect(settingsBtn, findsOneWidget);

      await tester.tap(settingsBtn);
      await tester.pumpAndSettle();

      // On ProviderBankPayoutScreen
      expect(find.byType(ProviderBankPayoutScreen), findsOneWidget);
      expect(find.text('Bank & Payout Settings'), findsOneWidget);

      // Tap Add Bank Account
      final addBtn = find.byKey(const Key('provider_btn_add_bank_account'));
      expect(addBtn, findsOneWidget);

      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      // On ProviderAddBankAccountScreen
      expect(find.byType(ProviderAddBankAccountScreen), findsOneWidget);
      expect(find.text('Add Bank Account'), findsOneWidget);

      // Fill in valid details
      await tester.enterText(
          find.byKey(const Key('provider_input_bank_name')), 'Standard Chartered');
      await tester.enterText(
          find.byKey(const Key('provider_input_account_number')), '1122334455');
      await tester.enterText(
          find.byKey(const Key('provider_input_confirm_account_number')),
          '1122334455');
      await tester.enterText(
          find.byKey(const Key('provider_input_ifsc_code')), 'SCBL0001234');

      // Tap Save Account
      await tester.tap(find.byKey(const Key('provider_btn_save_bank_account')));
      await tester.pumpAndSettle();

      // Popped back to ProviderBankPayoutScreen
      expect(find.byType(ProviderBankPayoutScreen), findsOneWidget);
    });

    testWidgets(
        '3. Flow: ProviderBankPayoutScreen -> Manage -> ProviderBankAccountsScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = FlowEarningsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      final manageBtn = find.byKey(const Key('provider_btn_manage_payout_method'));
      expect(manageBtn, findsOneWidget);

      await tester.tap(manageBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBankAccountsScreen), findsOneWidget);
      expect(find.text('Bank Accounts'), findsOneWidget);
    });

    testWidgets(
        '4. Bottom navigation: Tapping Earnings tab navigates to ProviderEarningsScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: ProviderHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final navEarnings =
          find.byKey(const Key('provider_bottom_nav_earnings'));
      expect(navEarnings, findsOneWidget);

      await tester.tap(navEarnings);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderEarningsScreen), findsOneWidget);
      final nav = tester.widget<ProviderBottomNavWidget>(
          find.byType(ProviderBottomNavWidget));
      expect(nav.currentIndex, equals(1));
    });
  });
}
