import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/models/provider_earnings_models.dart';
import 'package:fixora_provider/provider/screens/earnings/provider_add_bank_account_screen.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';

class MockAddBankRepository implements IProviderEarningsRepository {
  bool addAccountCalled = false;
  Map<String, dynamic>? lastAddData;
  bool updateAccountCalled = false;
  Map<String, dynamic>? lastUpdateData;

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
  Future<List<ProviderBankAccount>> getBankAccounts() async => [];

  @override
  Future<ProviderBankAccount> addBankAccount(
      Map<String, dynamic> accountData) async {
    addAccountCalled = true;
    lastAddData = accountData;
    return ProviderBankAccount.primaryAccount;
  }

  @override
  Future<ProviderBankAccount> updateBankAccount(
      String accountId, Map<String, dynamic> accountData) async {
    updateAccountCalled = true;
    lastUpdateData = accountData;
    return ProviderBankAccount.primaryAccount;
  }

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

  group('Screen 5 – ProviderAddBankAccountScreen Tests', () {
    testWidgets('1. Header and form fields render cleanly', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('provider_add_bank_btn_back')), findsOneWidget);
      expect(find.text('Add Bank Account'), findsOneWidget);
      expect(find.byKey(const Key('provider_input_account_holder')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_dropdown_country')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_bank_name')), findsOneWidget);
      expect(find.byKey(const Key('provider_pill_savings')), findsOneWidget);
      expect(find.byKey(const Key('provider_pill_current')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_account_number')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_input_confirm_account_number')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_input_ifsc_code')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_sort_code')), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_save_bank_account')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_btn_cancel_bank_account')),
          findsOneWidget);
    });

    testWidgets('2. Account Number visibility toggles between obscured and plain',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final toggleBtn =
          find.byKey(const Key('provider_btn_toggle_acc_visibility'));
      expect(toggleBtn, findsOneWidget);

      await tester.tap(toggleBtn);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(toggleBtn);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.visibility_off_outlined), findsWidgets);
    });

    testWidgets('3. Form validation triggers error when bank name or account number is missing',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Save without filling bank name and account number
      final saveBtn = find.byKey(const Key('provider_btn_save_bank_account'));
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.addAccountCalled, isFalse);
      expect(find.text('Please enter the bank name.'), findsOneWidget);
      expect(find.text('Please enter the bank account number.'), findsOneWidget);
    });

    testWidgets('4. Account Number match validation surfaces when confirmation differs',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('provider_input_bank_name')), 'Standard Chartered');
      await tester.enterText(
          find.byKey(const Key('provider_input_account_number')), '1234567890');
      await tester.enterText(
          find.byKey(const Key('provider_input_confirm_account_number')),
          '9876543210');
      await tester.enterText(
          find.byKey(const Key('provider_input_ifsc_code')), 'SCBL0001234');

      final saveBtn = find.byKey(const Key('provider_btn_save_bank_account'));
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.addAccountCalled, isFalse);
      expect(find.text('Account numbers do not match.'), findsOneWidget);
    });

    testWidgets('5. Country-specific IFSC validation enforces 11 characters for India',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('provider_input_bank_name')), 'Standard Chartered');
      await tester.enterText(
          find.byKey(const Key('provider_input_account_number')), '1234567890');
      await tester.enterText(
          find.byKey(const Key('provider_input_confirm_account_number')),
          '1234567890');
      // Enter only 5 chars for IFSC
      await tester.enterText(
          find.byKey(const Key('provider_input_ifsc_code')), 'SCBL0');

      final saveBtn = find.byKey(const Key('provider_btn_save_bank_account'));
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.addAccountCalled, isFalse);
      expect(find.text('IFSC code must be exactly 11 characters.'),
          findsOneWidget);
    });

    testWidgets('6. Valid form submission calls addBankAccount with masked security standards',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('provider_input_account_holder')),
          'Global Services LLC');
      await tester.enterText(
          find.byKey(const Key('provider_input_bank_name')), 'Standard Chartered');
      await tester.enterText(
          find.byKey(const Key('provider_input_account_number')), '123456785878');
      await tester.enterText(
          find.byKey(const Key('provider_input_confirm_account_number')),
          '123456785878');
      await tester.enterText(
          find.byKey(const Key('provider_input_ifsc_code')), 'SCBL0001234');

      final saveBtn = find.byKey(const Key('provider_btn_save_bank_account'));
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.addAccountCalled, isTrue);
      expect(repo.lastAddData?['bankName'], equals('Standard Chartered'));
      expect(repo.lastAddData?['accountNumber'], equals('123456785878'));
    });

    testWidgets('7. Edit mode pre-populates fields and calls updateBankAccount on save',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
            existingAccount: ProviderBankAccount.primaryAccount,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit Bank Details'), findsOneWidget);
      expect(find.text('Standard Chartered Bank'), findsOneWidget);
      expect(find.text('Global Services LLC'), findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('provider_input_account_number')), '9876543210');
      await tester.enterText(
          find.byKey(const Key('provider_input_confirm_account_number')),
          '9876543210');
      await tester.enterText(
          find.byKey(const Key('provider_input_ifsc_code')), 'SCBL0001234');

      final saveBtn = find.byKey(const Key('provider_btn_save_bank_account'));
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.updateAccountCalled, isTrue);
    });

    testWidgets(
        '8. Single white rounded container wraps all 8 form fields on light grey background',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Scaffold has light grey / off-white background
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, const Color(0xFFF4F5F6));

      // Verify single white rounded form container exists
      final formContainerFinder =
          find.byKey(const Key('provider_bank_form_container'));
      expect(formContainerFinder, findsOneWidget);

      final containerWidget =
          tester.widget<Container>(formContainerFinder);
      final decoration = containerWidget.decoration as BoxDecoration;
      expect(decoration.color, Colors.white);
      expect(decoration.borderRadius, BorderRadius.circular(16));

      // Verify all 8 fields are descendants of the white form container:
      // 1. Account Holder / Company Name
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_input_account_holder')),
        ),
        findsOneWidget,
      );

      // 2. Country
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_dropdown_country')),
        ),
        findsOneWidget,
      );

      // 3. Bank Name
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_input_bank_name')),
        ),
        findsOneWidget,
      );

      // 4. Account Type (Savings & Current)
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_pill_savings')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_pill_current')),
        ),
        findsOneWidget,
      );

      // 5. Account Number
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_input_account_number')),
        ),
        findsOneWidget,
      );

      // 6. Confirm Account Number
      expect(
        find.descendant(
          of: formContainerFinder,
          matching:
              find.byKey(const Key('provider_input_confirm_account_number')),
        ),
        findsOneWidget,
      );

      // 7. IFSC Code
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_input_ifsc_code')),
        ),
        findsOneWidget,
      );

      // 8. Sort Code
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_input_sort_code')),
        ),
        findsOneWidget,
      );

      // Verify Save and Cancel buttons are OUTSIDE the form container
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_btn_save_bank_account')),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: formContainerFinder,
          matching: find.byKey(const Key('provider_btn_cancel_bank_account')),
        ),
        findsNothing,
      );
      expect(find.byKey(const Key('provider_btn_save_bank_account')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_btn_cancel_bank_account')),
          findsOneWidget);
    });

    testWidgets('9. Small screen scrolling renders without layout overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAddBankRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderAddBankAccountScreen(
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to bottom
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();

      // Bottom actions remain accessible without overflow
      expect(find.byKey(const Key('provider_btn_save_bank_account')),
          findsOneWidget);
      expect(find.byKey(const Key('provider_btn_cancel_bank_account')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

