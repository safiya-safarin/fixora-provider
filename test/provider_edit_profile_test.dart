import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/repositories/provider_profile_repository.dart';
import 'package:fixora_provider/provider/screens/profile/provider_company_information_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';

class _FakeProfileRepo implements IProviderProfileRepository {
  bool getProfileCalled = false;
  bool updateProfileCalled = false;
  bool updateCompanyCalled = false;
  Map<String, dynamic>? lastProfilePayload;

  @override
  Future<Map<String, dynamic>> getProfile() async {
    getProfileCalled = true;
    return {
      'companyName': 'MasonBees Live Ltd',
      'contactPerson': 'Jamie Patel',
      'email': 'jamie@masonbees.co.uk',
      'phone': '+44 20 7946 0001',
      'isVerified': true,
    };
  }

  @override
  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> payload,
  ) async {
    updateProfileCalled = true;
    lastProfilePayload = payload;
    return {'success': true, ...payload};
  }

  @override
  Future<Map<String, dynamic>> getCompany() async => {};

  @override
  Future<Map<String, dynamic>> updateCompanyInfo(
    Map<String, dynamic> payload,
  ) async {
    updateCompanyCalled = true;
    return {'success': true, ...payload};
  }

  @override
  Future<String?> uploadAvatar(String filePath) async => null;

  @override
  Future<void> deleteAvatar() async {}
}

void main() {
  testWidgets(
    'ProviderProfileScreen hides 0% chip and opens image picker sheet when camera button is tapped at 392x850',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      ImageSource? pickedSource;

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderProfileScreen(
            imagePickerOverride: (source) async {
              pickedSource = source;
              return '/tmp/mock_avatar.png';
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 0% chip should not be rendered
      expect(find.byKey(const Key('provider_profile_progress_badge')), findsNothing);
      expect(find.text('0%'), findsNothing);

      // Tapping camera button opens image picker bottom sheet
      final cameraBtn = find.byKey(const Key('provider_profile_camera_button'));
      expect(cameraBtn, findsOneWidget);
      await tester.tap(cameraBtn);
      await tester.pumpAndSettle();

      expect(find.text('Update Profile Photo'), findsOneWidget);
      await tester.tap(find.byKey(const Key('provider_profile_pick_gallery')));
      await tester.pumpAndSettle();

      expect(pickedSource, ImageSource.gallery);
    },
  );

  testWidgets(
    'Tapping Edit Profile navigates to ProviderCompanyInformationScreen with initialEditMode: true and allows editing at 392x850',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: ProviderProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final editBtn = find.byKey(const Key('provider_profile_edit_button'));
      expect(editBtn, findsOneWidget);

      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      final companyScreen = tester.widget<ProviderCompanyInformationScreen>(
        find.byType(ProviderCompanyInformationScreen),
      );
      expect(companyScreen.initialEditMode, isTrue);

      // Verify editable TextFormField is present and can be edited
      final firstField = find.byType(TextFormField).first;
      await tester.enterText(firstField, 'Fixora Pro Services Ltd');
      await tester.pump();
      expect(find.text('Fixora Pro Services Ltd'), findsOneWidget);
    },
  );

  testWidgets(
    'ProviderProfileScreen fetches GET /profile and ProviderCompanyInformationScreen syncs PUT /profile',
    (tester) async {
      SharedPreferences.setMockInitialValues({'auth_token': 'live-jwt'});
      tester.view.physicalSize = const Size(392, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = _FakeProfileRepo();

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderProfileScreen(profileRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.getProfileCalled, isTrue);
      expect(find.text('MasonBees Live Ltd'), findsOneWidget);
      expect(find.text('jamie@masonbees.co.uk'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: ProviderCompanyInformationScreen(
            initialEditMode: true,
            profileRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final saveBtn = find.byKey(const Key('provider_btn_save_changes'));
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.updateCompanyCalled, isTrue);
      expect(repo.updateProfileCalled, isTrue);
      expect(repo.lastProfilePayload?['companyName'], isNotEmpty);
    },
  );
}
