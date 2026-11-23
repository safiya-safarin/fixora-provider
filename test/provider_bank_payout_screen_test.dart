import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_add_bank_account_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_bank_payout_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockBankPayoutRepository implements IProviderEarningsRepository {
  final List<ProviderBankAccount> accounts;
  ProviderPayoutPreferences preferences;
  bool uploadDocCalled = false;
  String? lastUploadedFile;
  bool updatePrefsCalled = false;

  MockBankPayoutRepository({
    required this.accounts,
    this.preferences = const ProviderPayoutPreferences(),
  });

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
      [];

  @override
  Future<List<ProviderEarningTransaction>> getPaymentHistory({
    String? query,
    String? filter,
    DateTimeRange? dateRange,
  }) async =>
      [];

  @override
  Future<ProviderEarningTransaction?> getTransactionDetails(
          String transactionId) async =>
      null;

  @override
  Future<List<ProviderBankAccount>> getBankAccounts() async => accounts;

  @override
  Future<ProviderBankAccount> addBankAccount(
          Map<String, dynamic> accountData) async =>
      ProviderBankAccount.primaryAccount;

  @override
  Future<ProviderBankAccount> updateBankAccount(
          String accountId, Map<String, dynamic> accountData) async =>
      ProviderBankAccount.primaryAccount;

  @override
  Future<bool> setPreferredBankAccount(String accountId) async => true;

  @override
  Future<bool> uploadVerificationDocument(
      String accountId, String filePath) async {
    uploadDocCalled = true;
    lastUploadedFile = filePath;
    return true;
  }

  @override
  Future<ProviderPayoutPreferences> getPayoutPreferences() async => preferences;

  @override
  Future<bool> updatePayoutPreferences(
      ProviderPayoutPreferences newPrefs) async {
    updatePrefsCalled = true;
    preferences = newPrefs;
    return true;
  }

  @override
  Future<bool> requestPayout({required double amount}) async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testAccounts = [
    ProviderBankAccount.primaryAccount,
    ProviderBankAccount.actionRequiredAccount,
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 3 – ProviderBankPayoutScreen Tests', () {
    testWidgets('1. Header renders back arrow, title, and more icon',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_bank_payout_btn_back')),
          findsOneWidget);
      expect(find.text('Bank & Payout Settings'), findsOneWidget);
      expect(find.byKey(const Key('provider_bank_payout_btn_more')),
          findsOneWidget);
    });

    testWidgets('2. Payout overview card renders preferred method, schedule status, and next payout',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_card_payout_overview')),
          findsOneWidget);
      expect(find.text('Preferred payout method'), findsOneWidget);
      expect(find.text('Bank Transfer'), findsOneWidget);
      expect(find.text('Payout schedule status'), findsOneWidget);
      expect(find.text('ACTIVE'), findsOneWidget);
      expect(find.byKey(const Key('provider_text_next_payout_date')),
          findsOneWidget);
      expect(find.text('Scheduled for Nov 15, 2023'), findsOneWidget);
    });

    testWidgets('3. Verified bank account card displays bank name, CURRENT, VERIFIED, and masked number',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Standard Chartered Bank'), findsOneWidget);
      expect(find.text('CURRENT'), findsOneWidget);
      expect(find.text('VERIFIED'), findsOneWidget);
      expect(find.text('Global Services LLC'), findsWidgets);
      expect(find.text('**** 5878'), findsOneWidget);
      expect(find.text('****0012'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_edit_bank_BNK-SC-01')),
          findsOneWidget);
    });

    testWidgets('4. Action Required card renders rejection reason and Upload Documents button',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('HDFC Bank'), findsOneWidget);
      expect(find.text('Primary Salary Account'), findsOneWidget);
      expect(find.text('ACTION REQUIRED'), findsOneWidget);
      expect(find.text('Verification failed - please re-upload ID'),
          findsOneWidget);
      expect(find.text('**** 9012'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_upload_docs_BNK-HDFC-02')),
          findsOneWidget);
    });

    testWidgets('5. Upload Documents button triggers file picker and calls repository',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
            filePickerOverride: () async => FilePickerResult([
              PlatformFile(
                name: 'bank_id_proof.pdf',
                size: 2048,
                path: '/tmp/bank_id_proof.pdf',
              ),
            ]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final uploadBtn =
          find.byKey(const Key('provider_btn_upload_docs_BNK-HDFC-02'));
      await tester.tap(uploadBtn);
      await tester.pumpAndSettle();

      expect(repo.uploadDocCalled, isTrue);
      expect(repo.lastUploadedFile, contains('bank_id_proof.pdf'));
    });

    testWidgets('6. Payout Preferences toggle switches update state',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final payoutSwitch =
          find.byKey(const Key('provider_switch_payout_notifs'));
      final receiptSwitch =
          find.byKey(const Key('provider_switch_receipt_notifs'));

      expect(payoutSwitch, findsOneWidget);
      expect(receiptSwitch, findsOneWidget);

      await tester.tap(payoutSwitch);
      await tester.pumpAndSettle();
      expect(repo.updatePrefsCalled, isTrue);

      await tester.tap(receiptSwitch);
      await tester.pumpAndSettle();
      expect(repo.preferences.paymentReceiptNotifications, isTrue);
    });

    testWidgets('7. Add Bank Account button navigates to ProviderAddBankAccountScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addBtn = find.byKey(const Key('provider_btn_add_bank_account'));
      expect(addBtn, findsOneWidget);

      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderAddBankAccountScreen), findsOneWidget);
    });

    testWidgets('8. Edit Bank Details button navigates to ProviderAddBankAccountScreen with account data',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final editBtn = find.byKey(const Key('provider_btn_edit_bank_BNK-SC-01'));
      expect(editBtn, findsOneWidget);

      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderAddBankAccountScreen), findsOneWidget);
      expect(find.text('Edit Bank Details'), findsOneWidget);
    });

    testWidgets('9. Preserves existing Provider bottom navigation on Earnings tab (index 1)',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankPayoutRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankPayoutScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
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

