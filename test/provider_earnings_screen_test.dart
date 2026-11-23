import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_bank_payout_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_earnings_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_payment_history_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockEarningsRepository implements IProviderEarningsRepository {
  final ProviderEarningsSummary summary;
  final List<ProviderEarningsChartPoint> chartPoints;
  final List<ProviderEarningTransaction> recentTransactions;
  bool requestPayoutCalled = false;
  double? lastPayoutAmount;

  MockEarningsRepository({
    required this.summary,
    required this.chartPoints,
    required this.recentTransactions,
  });

  @override
  Future<ProviderEarningsSummary> getEarningsSummary() async => summary;

  @override
  Future<List<ProviderEarningsChartPoint>> getEarningsChart(
          {String period = '6months'}) async =>
      chartPoints;

  @override
  Future<List<ProviderEarningTransaction>> getRecentEarnings(
          {int limit = 5}) async =>
      recentTransactions;

  @override
  Future<List<ProviderEarningTransaction>> getPaymentHistory({
    String? query,
    String? filter,
    DateTimeRange? dateRange,
  }) async =>
      recentTransactions;

  @override
  Future<ProviderEarningTransaction?> getTransactionDetails(
          String transactionId) async =>
      recentTransactions.firstWhere((t) => t.id == transactionId);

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
  Future<bool> requestPayout({required double amount}) async {
    requestPayoutCalled = true;
    lastPayoutAmount = amount;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testSummary = ProviderEarningsSummary(
    totalEarnings: 4250.00,
    periodLabel: 'Oct',
    changePercentage: 12.0,
    availableForPayout: 1120.00,
    pendingPayout: 850.00,
    totalEarned: 24500.00,
    thisMonthEarned: 4250.00,
    totalPaidOut: 22530.00,
    currencySymbol: '\$',
  );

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

  group('Screen 1 – ProviderEarningsScreen Tests', () {
    testWidgets('1. Header renders back arrow, title, and more menu',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_earnings_btn_back')), findsOneWidget);
      expect(find.text('Earnings'), findsWidgets);
      expect(find.byKey(const Key('provider_earnings_btn_more')), findsOneWidget);
    });

    testWidgets('2. Teal summary card displays Total Earnings and Available Payout',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_earnings_summary_card')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_text_total_earnings_label')),
          findsOneWidget);
      expect(find.text('Total Earnings (Oct)'), findsOneWidget);
      expect(find.text('\$4,250.00'), findsWidgets);
      expect(find.text('+12% from last month'), findsOneWidget);
      expect(find.text('Available for Payout'), findsOneWidget);
      expect(find.text('\$1,120.00'), findsWidgets);
      expect(find.byKey(const Key('provider_btn_payout_now')), findsOneWidget);
    });

    testWidgets('3. Financial summary 2x2 grid displays actual metric amounts',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_total_earned')), findsOneWidget);
      expect(find.text('Total Earned'), findsOneWidget);
      expect(find.text('\$24,500'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_pending')), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('\$850'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_available')), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('\$1,120'), findsOneWidget);

      expect(find.byKey(const Key('provider_card_total_paid_out')),
          findsOneWidget);
      expect(find.text('Total Paid Out'), findsOneWidget);
      expect(find.text('\$22,530'), findsOneWidget);
    });

    testWidgets('4. Earnings Over Time chart renders title, period dropdown, and canvas',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_earnings_chart_title')),
          findsOneWidget);
      expect(find.text('Earnings Over Time'), findsOneWidget);
      expect(find.byKey(const Key('provider_dropdown_chart_filter')),
          findsOneWidget);
      expect(find.text('Last 6 Months'), findsOneWidget);
      expect(find.byKey(const Key('provider_earnings_chart')), findsOneWidget);
    });

    testWidgets('5. Recent Earnings section displays items and View All button navigates to Payment History',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recent Earnings'), findsOneWidget);
      expect(find.text('AC Unit Maintenance - Block B'), findsOneWidget);
      expect(find.text('PAID'), findsOneWidget);
      expect(find.text('Emergency Pipe Repair'), findsOneWidget);
      expect(find.text('PROCESSING'), findsOneWidget);
      expect(find.text('Quarterly HVAC Inspection'), findsOneWidget);
      expect(find.text('PENDING'), findsOneWidget);

      final viewAllBtn = find.byKey(const Key('provider_btn_view_all_earnings'));
      expect(viewAllBtn, findsOneWidget);

      await tester.tap(viewAllBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderPaymentHistoryScreen), findsOneWidget);
    });

    testWidgets('6. Payout Now button triggers confirmation dialog and submits payout',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final payoutBtn = find.byKey(const Key('provider_btn_payout_now'));
      await tester.tap(payoutBtn);
      await tester.pumpAndSettle();

      expect(find.text('Request Payout'), findsOneWidget);
      expect(find.byKey(const Key('provider_dialog_btn_confirm_payout')),
          findsOneWidget);

      await tester.tap(find.byKey(const Key('provider_dialog_btn_confirm_payout')));
      await tester.pumpAndSettle();

      expect(repo.requestPayoutCalled, isTrue);
      expect(repo.lastPayoutAmount, equals(1120.00));
    });

    testWidgets('7. Bank & Payout Settings footer row navigates to ProviderBankPayoutScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final settingsBtn =
          find.byKey(const Key('provider_btn_bank_payout_settings'));
      expect(settingsBtn, findsOneWidget);

      await tester.tap(settingsBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBankPayoutScreen), findsOneWidget);
    });

    testWidgets('8. Preserves existing Provider bottom navigation on Earnings tab (index 1)',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final nav = tester.widget<ProviderBottomNavWidget>(
          find.byType(ProviderBottomNavWidget));
      expect(nav.currentIndex, equals(1));
    });

    testWidgets('9. Non-Provider account type shows unauthorized warning',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      SharedPreferences.setMockInitialValues({
        'account_type': 'Domestic',
        'auth_token': 'domestic-jwt',
      });

      final repo = MockEarningsRepository(
        summary: testSummary,
        chartPoints: ProviderEarningsChartPoint.referenceSeries,
        recentTransactions: testTransactions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderEarningsScreen(
            repository: repo,
            preloadedSummary: testSummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
          find.text(
              'Unauthorized: Only Providers can access the Earnings module.'),
          findsOneWidget);
    });
  });
}
