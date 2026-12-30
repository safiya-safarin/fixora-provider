import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/provider/api/provider_api_service.dart';
import 'package:fixora_provider/provider/screens/profile/provider_reviews_screen.dart';
import 'package:fixora_provider/shared/api/api_exception.dart';

class FakeReviewsApiService implements ProviderApiService {
  List<Map<String, dynamic>> reviews;
  bool throwOnGet;
  String? lastReplyReviewId;
  String? lastReplyText;

  FakeReviewsApiService({
    List<Map<String, dynamic>>? reviews,
    this.throwOnGet = false,
  }) : reviews = reviews ?? [];

  @override
  Future<dynamic> getReviews() async {
    if (throwOnGet) throw ApiException('Failed to fetch reviews', 500);
    return {'reviews': reviews};
  }

  @override
  Future<dynamic> replyToReview(String id, String reply) async {
    lastReplyReviewId = id;
    lastReplyText = reply;
    for (final r in reviews) {
      if ((r['id'] ?? '').toString() == id) {
        r['reply'] = reply;
      }
    }
    return {'success': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Renders empty state and summary cleanly at 392x850', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(392, 850);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final api = FakeReviewsApiService(reviews: []);
    await tester.pumpWidget(
      MaterialApp(home: ProviderReviewsScreen(apiService: api)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Client Reviews'), findsOneWidget);
    expect(find.text('No client reviews yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Loads reviews and posts reply via API at 392x850', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(392, 850);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final api = FakeReviewsApiService(
      reviews: [
        {
          'id': 'rev-1',
          'clientName': 'ABC Hotel Group',
          'projectTitle': 'Deep Cleaning Contract',
          'rating': 5,
          'comment': 'Prompt, thorough, and spotless execution.',
        },
      ],
    );

    await tester.pumpWidget(
      MaterialApp(home: ProviderReviewsScreen(apiService: api)),
    );
    await tester.pumpAndSettle();

    expect(find.text('ABC Hotel Group'), findsOneWidget);
    expect(find.text('5.0'), findsNWidgets(2));
    expect(find.text('Prompt, thorough, and spotless execution.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('provider_review_reply_btn_rev-1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('provider_review_reply_input')),
      'Thank you for trusting Fixora Pro!',
    );
    await tester.tap(find.byKey(const Key('provider_review_reply_submit')));
    await tester.pumpAndSettle();

    expect(api.lastReplyReviewId, 'rev-1');
    expect(api.lastReplyText, 'Thank you for trusting Fixora Pro!');
    expect(find.text('Your Reply'), findsOneWidget);
    expect(find.text('Thank you for trusting Fixora Pro!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Displays error state and retries on tap', (tester) async {
    tester.view.physicalSize = const Size(392, 850);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final api = FakeReviewsApiService(throwOnGet: true);
    await tester.pumpWidget(
      MaterialApp(home: ProviderReviewsScreen(apiService: api)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Failed to fetch reviews'), findsOneWidget);
    api.throwOnGet = false;
    await tester.tap(find.byKey(const Key('provider_reviews_retry_button')));
    await tester.pumpAndSettle();

    expect(find.text('No client reviews yet'), findsOneWidget);
  });
}
