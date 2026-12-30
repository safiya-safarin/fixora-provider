import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/provider/screens/profile/provider_company_information_screen.dart';
import 'package:fixora_provider/provider/screens/profile/provider_profile_screen.dart';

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
}
