import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_payment_history_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/screens/payments/provider_payment_status_screen.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockHistoryRepository implements IProviderEarningsRepository {
  final List<ProviderEarningTransaction> transactions;

  MockHistoryRepository({required this.transactions});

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
      transactions;

  @override
  Future<List<ProviderEarningTransaction>> getPaymentHistory({
    String? query,
    String? filter,
    DateTimeRange? dateRange,
  }) async {
    List<ProviderEarningTransaction> res = List.from(transactions);
    if (filter != null && filter != 'All') {
      res = res
          .where((t) => t.status.toLowerCase() == filter.toLowerCase())
          .toList();
    }
    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      res = res.where((t) {
        return t.projectName.toLowerCase().contains(q) ||
            (t.paymentReference ?? '').toLowerCase().contains(q);
      }).toList();
    }
    return res;
  }

  @override
  Future<ProviderEarningTransaction?> getTransactionDetails(
          String transactionId) async =>
      transactions.firstWhere((t) => t.id == transactionId);

  @override
  Future<List<ProviderBankAccount>> getBankAccounts() async => [];

  @override
  Future<ProviderBankAccount> addBankAccount(
          Map<String, dynamic> accountData) async =>
      throw UnimplementedError();

  @override
  Future<ProviderBankAccount> updateBankAccount(
          String accountId, Map<String, dynamic> accountData) async =>
      throw UnimplementedError();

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

  final testTransactions = [
    ProviderEarningTransaction(
      id: 'TXN-8902',
      projectId: 'PRJ-101',
      projectName: 'AC Unit Maintenance - Block B',
      date: DateTime(2023, 10, 30, 10, 45),
      amount: 1250.00,
      status: 'paid',
      category: 'hvac',
      invoiceNumber: 'INV-2023-8902',
      paymentReference: '#TXN-8902',
    ),
    ProviderEarningTransaction(
      id: 'TXN-8845',
      projectId: 'PRJ-102',
      projectName: 'Emergency Pipe Repair',
      date: DateTime(2023, 10, 28, 11, 30),
      amount: 450.00,
      status: 'processing',
      category: 'plumbing',
      invoiceNumber: 'INV-2023-8845',
      paymentReference: '#TXN-8845',
    ),
    ProviderEarningTransaction(
      id: 'TXN-8810',
      projectId: 'PRJ-103',
      projectName: 'Quarterly HVAC Inspection',
      date: DateTime(2023, 10, 25, 9, 15),
      amount: 900.00,
      status: 'pending',
      category: 'hvac',
      invoiceNumber: 'INV-2023-8810',
      paymentReference: '#TXN-8810',
    ),
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 2 – ProviderPaymentHistoryScreen Tests', () {
    testWidgets('1. Header renders back arrow, title, and more icon',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockHistoryRepository(transactions: testTransactions);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentHistoryScreen(
            repository: repo,
            initialRecords: testTransactions,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_history_btn_back')), findsOneWidget);
      expect(find.text('Payment History'), findsOneWidget);
      expect(find.byKey(const Key('provider_history_btn_more')), findsOneWidget);
    });

    testWidgets('2. Summary cards display Total Paid, Pending, and Total Transactions count',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockHistoryRepository(transactions: testTransactions);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentHistoryScreen(
            repository: repo,
            initialRecords: testTransactions,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_total_paid')), findsOneWidget);
      expect(find.text('Total Paid'), findsOneWidget);
      expect(find.byKey(const Key('provider_card_pending_history')),
          findsOneWidget);
      expect(find.text('Pending'), findsWidgets);
      expect(find.byKey(const Key('provider_text_total_transactions')),
          findsOneWidget);
      expect(find.text('Total Transactions'), findsOneWidget);
    });

    testWidgets('3. Filter tabs (All, Paid, Processing, Pending) toggle filtering',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockHistoryRepository(transactions: testTransactions);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentHistoryScreen(
            repository: repo,
            initialRecords: testTransactions,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially All displays 3 items
      expect(find.text('AC Unit Maintenance - Block B'), findsOneWidget);
      expect(find.text('Emergency Pipe Repair'), findsOneWidget);
      expect(find.text('Quarterly HVAC Inspection'), findsOneWidget);

      // Tap Paid filter
      await tester.tap(find.byKey(const Key('provider_tab_paid')));
      await tester.pumpAndSettle();

      expect(find.text('AC Unit Maintenance - Block B'), findsOneWidget);
      expect(find.text('Emergency Pipe Repair'), findsNothing);
      expect(find.text('Quarterly HVAC Inspection'), findsNothing);

      // Tap Processing filter
      await tester.tap(find.byKey(const Key('provider_tab_processing')));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Pipe Repair'), findsOneWidget);
      expect(find.text('AC Unit Maintenance - Block B'), findsNothing);

      // Tap Pending filter
      await tester.tap(find.byKey(const Key('provider_tab_pending')));
      await tester.pumpAndSettle();

      expect(find.text('Quarterly HVAC Inspection'), findsOneWidget);
      expect(find.text('Emergency Pipe Repair'), findsNothing);
    });

    testWidgets('4. Search input filters transactions by project name and reference ID',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockHistoryRepository(transactions: testTransactions);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentHistoryScreen(
            repository: repo,
            initialRecords: testTransactions,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byKey(const Key('provider_input_search_history'));
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'Pipe');
      await tester.pumpAndSettle();

      expect(find.text('Emergency Pipe Repair'), findsOneWidget);
      expect(find.text('AC Unit Maintenance - Block B'), findsNothing);
      expect(find.text('Quarterly HVAC Inspection'), findsNothing);

      // Search by reference #TXN-8810
      await tester.enterText(searchField, '8810');
      await tester.pumpAndSettle();

      expect(find.text('Quarterly HVAC Inspection'), findsOneWidget);
      expect(find.text('Emergency Pipe Repair'), findsNothing);
    });

    testWidgets('5. Date range reset button clears active range',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockHistoryRepository(transactions: testTransactions);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentHistoryScreen(
            repository: repo,
            initialRecords: testTransactions,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_date_range_picker')), findsOneWidget);
      final resetBtn = find.byKey(const Key('provider_btn_reset_date'));
      expect(resetBtn, findsOneWidget);

      await tester.tap(resetBtn);
      await tester.pumpAndSettle();
      expect(find.text('Reset'), findsOneWidget);
    });

    testWidgets('6. Tapping a transaction card navigates to ProviderPaymentStatusScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockHistoryRepository(transactions: testTransactions);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentHistoryScreen(
            repository: repo,
            initialRecords: testTransactions,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final card = find.byKey(const Key('provider_history_card_TXN-8902'));
      expect(card, findsOneWidget);

      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPaymentStatusScreen), findsOneWidget);
    });

    testWidgets('7. Preserves existing Provider bottom navigation on Earnings tab (index 1)',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockHistoryRepository(transactions: testTransactions);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderPaymentHistoryScreen(
            repository: repo,
            initialRecords: testTransactions,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final nav = tester.widget<ProviderBottomNavWidget>(
          find.byType(ProviderBottomNavWidget));
      expect(nav.currentIndex, equals(1));
    });
  });
}
