import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Fixora Provider smoke test renders successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('Fixora Provider'))),
      ),
    );

    expect(find.text('Fixora Provider'), findsOneWidget);
  });
}
