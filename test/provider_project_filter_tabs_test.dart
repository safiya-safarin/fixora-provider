import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/widgets/provider_project_filter_tabs.dart';

void main() {
  testWidgets('ProviderProjectFilterTabs renders all 4 tabs and invokes callback', (tester) async {
    ProviderProjectTab currentTab = ProviderProjectTab.all;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return ProviderProjectFilterTabs(
                selectedTab: currentTab,
                onTabSelected: (tab) {
                  setState(() => currentTab = tab);
                },
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    // Tap Active tab
    await tester.tap(find.byKey(const Key('provider_tab_active')));
    await tester.pumpAndSettle();
    expect(currentTab, ProviderProjectTab.active);

    // Tap Upcoming tab
    await tester.tap(find.byKey(const Key('provider_tab_upcoming')));
    await tester.pumpAndSettle();
    expect(currentTab, ProviderProjectTab.upcoming);

    // Tap Completed tab
    await tester.tap(find.byKey(const Key('provider_tab_completed')));
    await tester.pumpAndSettle();
    expect(currentTab, ProviderProjectTab.completed);

    // Tap All tab
    await tester.tap(find.byKey(const Key('provider_tab_all')));
    await tester.pumpAndSettle();
    expect(currentTab, ProviderProjectTab.all);
  });
}

