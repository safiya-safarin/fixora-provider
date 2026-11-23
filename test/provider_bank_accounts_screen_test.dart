import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_add_bank_account_screen.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_bank_accounts_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/widgets/provider_bottom_nav_widget.dart';

class MockBankAccountsRepository implements IProviderEarningsRepository {
  List<ProviderBankAccount> accounts;
  bool setPreferredCalled = false;
  String? preferredAccountId;
  bool uploadDocCalled = false;

  MockBankAccountsRepository({required this.accounts});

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
  Future<bool> setPreferredBankAccount(String accountId) async {
    setPreferredCalled = true;
    preferredAccountId = accountId;
    return true;
  }

  @override
  Future<bool> uploadVerificationDocument(
      String accountId, String filePath) async {
    uploadDocCalled = true;
    return true;
  }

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

  final testAccounts = [
    ProviderBankAccount.primaryAccount,
    const ProviderBankAccount(
      id: 'BNK-BARCLAYS-03',
      bankName: 'Barclays UK',
      accountHolderName: 'Global Services LLC',
      maskedAccountNumber: '**** 1122',
      ifscOrRouting: '**** Barclays',
      sortCode: '20-30-40',
      country: 'United Kingdom',
      accountType: 'Current',
      isVerified: true,
      isPreferred: false,
      verificationStatus: 'verified',
    ),
    ProviderBankAccount.actionRequiredAccount,
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Provider',
      'auth_token': 'provider-jwt',
    });
  });

  group('Screen 4 – ProviderBankAccountsScreen Tests', () {
    testWidgets('1. Header renders back arrow, title, and more icon',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankAccountsRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankAccountsScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_accounts_btn_back')), findsOneWidget);
      expect(find.text('Bank Accounts'), findsOneWidget);
      expect(find.byKey(const Key('provider_accounts_btn_more')), findsOneWidget);
    });

    testWidgets('2. Add Bank Account button navigates to ProviderAddBankAccountScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankAccountsRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankAccountsScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addBtn = find.byKey(const Key('provider_btn_accounts_add_bank'));
      expect(addBtn, findsOneWidget);

      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderAddBankAccountScreen), findsOneWidget);
    });

    testWidgets('3. Accounts list renders verified and action-required bank cards',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankAccountsRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankAccountsScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Standard Chartered Bank'), findsOneWidget);
      expect(find.text('Barclays UK'), findsOneWidget);
      expect(find.text('HDFC Bank'), findsOneWidget);
      expect(find.text('ACTION REQUIRED'), findsOneWidget);
      expect(find.text('Verification failed - please re-upload ID'),
          findsOneWidget);
    });

    testWidgets('4. Make Preferred button on non-preferred account triggers repository update',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankAccountsRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankAccountsScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final makePrefBtn =
          find.byKey(const Key('provider_accounts_btn_set_preferred_BNK-BARCLAYS-03'));
      expect(makePrefBtn, findsOneWidget);

      await tester.tap(makePrefBtn);
      await tester.pumpAndSettle();

      expect(repo.setPreferredCalled, isTrue);
      expect(repo.preferredAccountId, equals('BNK-BARCLAYS-03'));
    });

    testWidgets('5. Upload Documents button triggers file upload on rejected account',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankAccountsRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankAccountsScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
            filePickerOverride: () async => FilePickerResult([
              PlatformFile(
                name: 'passport_doc.pdf',
                size: 1024,
                path: '/tmp/passport_doc.pdf',
              ),
            ]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final uploadBtn =
          find.byKey(const Key('provider_accounts_btn_upload_BNK-HDFC-02'));
      expect(uploadBtn, findsOneWidget);

      await tester.tap(uploadBtn);
      await tester.pumpAndSettle();

      expect(repo.uploadDocCalled, isTrue);
    });

    testWidgets('6. Edit Details button navigates to ProviderAddBankAccountScreen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankAccountsRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankAccountsScreen(
            repository: repo,
            preloadedAccounts: testAccounts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final editBtn =
          find.byKey(const Key('provider_accounts_btn_edit_BNK-SC-01'));
      expect(editBtn, findsOneWidget);

      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProviderAddBankAccountScreen), findsOneWidget);
    });

    testWidgets('7. Preserves existing Provider bottom navigation on Earnings tab (index 1)',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockBankAccountsRepository(accounts: testAccounts);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderBankAccountsScreen(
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

