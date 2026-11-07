import 'package:binone/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: BinOneApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the dashboard', (tester) async {
    await pumpApp(tester);

    expect(find.text('Welcome to BInOne'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('bottom navigation switches between tabs', (tester) async {
    await pumpApp(tester);

    final tabs = {
      'Clients': 'No clients yet',
      'Policies': 'No policies yet',
      'Dues': 'Nothing due',
      'More': 'More is on the way',
      'Home': 'Welcome to BInOne',
    };

    for (final MapEntry(key: tab, value: emptyTitle) in tabs.entries) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.text(emptyTitle), findsOneWidget, reason: 'on $tab tab');
    }
  });
}
