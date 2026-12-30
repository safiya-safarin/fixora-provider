import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/shared/models/login_response.dart';
import 'package:fixora_provider/shared/providers/auth_provider.dart';
import 'package:fixora_provider/shared/providers/notification_provider.dart';
import 'package:fixora_provider/shared/repositories/auth_repository.dart';
import 'package:fixora_provider/shared/repositories/notification_repository.dart';
import 'package:fixora_provider/provider/screens/profile/provider_company_information_screen.dart';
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
    child: MaterialApp(home: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider Company Information Screen Tests', () {
    testWidgets('1. Company Information screen renders all cards and headers', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationScreen()),
      );
      await tester.pumpAndSettle();

      // Header
      expect(find.text('Company Information'), findsOneWidget);
      expect(
        find.byKey(const Key('provider_company_info_back_button')),
        findsOneWidget,
      );

      // Section Headers
      expect(find.text('BASIC INFORMATION'), findsOneWidget);
      expect(find.text('CONTACT INFORMATION'), findsOneWidget);
      expect(find.text('BUSINESS ADDRESS'), findsOneWidget);

      // Action Buttons
      expect(
        find.byKey(const Key('provider_btn_save_changes')),
        findsOneWidget,
      );
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.byKey(const Key('provider_btn_cancel')), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Footer
      expect(
        find.byKey(const Key('provider_company_info_footer')),
        findsOneWidget,
      );
      expect(find.text('Securely managed by Versal Axis'), findsOneWidget);
    });

    testWidgets('2. All required fields are present in the form', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationScreen()),
      );
      await tester.pumpAndSettle();

      // Required fields keys
      expect(
        find.byKey(const Key('provider_input_company_name')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_input_registration_number')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_dropdown_business_type')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_input_contact_name')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_input_business_email')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('provider_input_business_phone')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('provider_input_country')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_address_1')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_city')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_state')), findsOneWidget);
      expect(find.byKey(const Key('provider_input_postcode')), findsOneWidget);
    });

    testWidgets('3. Optional fields are correctly marked with (Optional)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Trading Name (Optional)'), findsOneWidget);
      expect(find.text('Year Established (Optional)'), findsOneWidget);
      expect(find.text('Website (Optional)'), findsOneWidget);
      expect(find.text('Address Line 2 (Optional)'), findsOneWidget);
    });

    testWidgets(
      '4. Business Type dropdown supports required business entity types',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderCompanyInformationScreen()),
        );
        await tester.pumpAndSettle();

        // Current value is Limited Company
        expect(find.text('Limited Company'), findsOneWidget);

        // Tap dropdown to open options
        await tester.tap(
          find.byKey(const Key('provider_dropdown_business_type')),
        );
        await tester.pumpAndSettle();

        // All 4 options are displayed in menu
        expect(find.text('Sole Trader').last, findsOneWidget);
        expect(find.text('Partnership').last, findsOneWidget);
        expect(find.text('Other').last, findsOneWidget);

        // Select Sole Trader
        await tester.tap(find.text('Sole Trader').last);
        await tester.pumpAndSettle();

        expect(find.text('Sole Trader'), findsOneWidget);
      },
    );

    testWidgets(
      '5. Address toggle switch toggles and displays registered address inputs when disabled',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderCompanyInformationScreen()),
        );
        await tester.pumpAndSettle();

        final switchFinder = find.byKey(
          const Key('provider_switch_same_address'),
        );
        expect(switchFinder, findsOneWidget);

        // Initially enabled (registered address is same as trading)
        final switchWidget = tester.widget<Switch>(switchFinder);
        expect(switchWidget.value, isTrue);
        expect(find.text('Registered Address Details'), findsNothing);

        // Toggle switch to off
        await tester.ensureVisible(switchFinder);
        await tester.pumpAndSettle();
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        // Registered Address fields are revealed
        expect(find.text('Registered Address Details'), findsOneWidget);
        expect(
          find.byKey(const Key('provider_input_reg_address_1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_input_reg_city')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_input_reg_postcode')),
          findsOneWidget,
        );

        // Toggle back to on
        await tester.ensureVisible(switchFinder);
        await tester.pumpAndSettle();
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();
        expect(find.text('Registered Address Details'), findsNothing);
      },
    );

    testWidgets(
      '6. Required-field validation fails when required fields are cleared',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderCompanyInformationScreen()),
        );
        await tester.pumpAndSettle();

        // Clear required company name field
        await tester.enterText(
          find.byKey(const Key('provider_input_company_name')),
          '',
        );
        await tester.enterText(
          find.byKey(const Key('provider_input_contact_name')),
          '',
        );

        // Tap Save Changes
        await tester.ensureVisible(
          find.byKey(const Key('provider_btn_save_changes')),
        );
        await tester.tap(find.byKey(const Key('provider_btn_save_changes')));
        await tester.pumpAndSettle();

        // Field error messages are displayed
        expect(
          find.text('Registered company name is required'),
          findsOneWidget,
        );
        expect(find.text('Primary contact name is required'), findsOneWidget);
        expect(
          find.text('Please fill in all required fields correctly.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('7. Invalid email validation displays error message', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(child: const ProviderCompanyInformationScreen()),
      );
      await tester.pumpAndSettle();

      // Enter invalid email
      await tester.enterText(
        find.byKey(const Key('provider_input_business_email')),
        'invalid-email-format',
      );

      // Tap Save Changes
      await tester.ensureVisible(
        find.byKey(const Key('provider_btn_save_changes')),
      );
      await tester.tap(find.byKey(const Key('provider_btn_save_changes')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address'), findsOneWidget);
    });

    testWidgets(
      '8. Save button behaviour saves form data into provider storage and navigates back',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderCompanyInformationScreen()),
        );
        await tester.pumpAndSettle();

        // Edit fields
        await tester.enterText(
          find.byKey(const Key('provider_input_company_name')),
          'Apex Facility Pro Solutions',
        );
        await tester.enterText(
          find.byKey(const Key('provider_input_contact_name')),
          'Marcus Vance',
        );
        await tester.enterText(
          find.byKey(const Key('provider_input_business_email')),
          'marcus@apexpro.co.uk',
        );
        await tester.enterText(
          find.byKey(const Key('provider_input_business_phone')),
          '+44 7890 000111',
        );

        // Tap Save Changes
        await tester.ensureVisible(
          find.byKey(const Key('provider_btn_save_changes')),
        );
        await tester.tap(find.byKey(const Key('provider_btn_save_changes')));
        await tester.pumpAndSettle();

        // Feedback snackbar shown
        expect(
          find.text('Company information saved successfully.'),
          findsOneWidget,
        );

        // Verify persisted in Provider storage
        final savedInfo =
            await SharedPreferencesHelper.getProviderCompanyInfo();
        expect(savedInfo, isNotNull);
        expect(savedInfo!['companyName'], 'Apex Facility Pro Solutions');
        expect(savedInfo['contactName'], 'Marcus Vance');
        expect(savedInfo['businessEmail'], 'marcus@apexpro.co.uk');
        expect(savedInfo['businessPhone'], '+44 7890 000111');

        // Verify session helpers updated
        final userName = await SharedPreferencesHelper.getUserName();
        final contactPerson =
            await SharedPreferencesHelper.getProviderContactPerson();
        expect(userName, 'Apex Facility Pro Solutions');
        expect(contactPerson, 'Marcus Vance');
      },
    );

    testWidgets(
      '9. Cancel button returns to Provider Profile and asks confirmation if dirty',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => const ProviderCompanyInformationScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Modify a field to make form dirty
        await tester.enterText(
          find.byKey(const Key('provider_input_trading_name')),
          'Modified Trading Name',
        );
        await tester.pumpAndSettle();

        // Tap Cancel
        await tester.ensureVisible(
          find.byKey(const Key('provider_btn_cancel')),
        );
        await tester.tap(find.byKey(const Key('provider_btn_cancel')));
        await tester.pumpAndSettle();

        // Discard confirmation dialog is displayed
        expect(find.text('Discard Changes?'), findsOneWidget);
        expect(find.text('Keep Editing'), findsOneWidget);

        // Tap Discard
        await tester.tap(
          find.byKey(const Key('provider_company_info_confirm_discard_button')),
        );
        await tester.pumpAndSettle();

        // Returned from screen
        expect(find.byType(ProviderCompanyInformationScreen), findsNothing);
      },
    );

    testWidgets('10. Back arrow returns to Provider Profile', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        buildTestApp(
          child: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => const ProviderCompanyInformationScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Back Arrow without modification (not dirty)
      await tester.tap(
        find.byKey(const Key('provider_company_info_back_button')),
      );
      await tester.pumpAndSettle();

      // Screen is popped immediately
      expect(find.byType(ProviderCompanyInformationScreen), findsNothing);
    });

    testWidgets(
      '11. Provider bottom navigation renders five tabs with Profile active',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildTestApp(child: const ProviderCompanyInformationScreen()),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_bottom_nav_home')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_bottom_nav_jobs')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_bottom_nav_projects')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_bottom_nav_earnings')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('provider_bottom_nav_profile')),
          findsOneWidget,
        );
        expect(find.text('Jobs'), findsOneWidget);
        expect(find.text('Projects'), findsOneWidget);
        expect(find.text('earnings'), findsOneWidget);
        expect(find.text('Messages'), findsNothing);
      },
    );

    testWidgets(
      '12. Domestic and Commercial flows remain completely unaffected by Provider Company Information changes',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        // Save domestic and commercial data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('landlord_email', 'landlord@fixora-domestic.com');
        await prefs.setString('account_type', 'Domestic');

        await tester.pumpWidget(
          buildTestApp(child: const ProviderCompanyInformationScreen()),
        );
        await tester.pumpAndSettle();

        // Save provider changes
        await tester.ensureVisible(
          find.byKey(const Key('provider_btn_save_changes')),
        );
        await tester.tap(find.byKey(const Key('provider_btn_save_changes')));
        await tester.pumpAndSettle();

        // Verify Domestic landlord email is untouched
        final landlordEmail = await SharedPreferencesHelper.getLandlordEmail();
        expect(landlordEmail, 'landlord@fixora-domestic.com');
      },
    );
  });
}
