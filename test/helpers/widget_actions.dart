import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scrolls until [finder] is on screen. Long lists only build what's
/// visible, so a widget further down doesn't exist until scrolled to.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  // A focused text field pulls the list back to itself, so close the
  // keyboard first, like a person would before scrolling.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Types [text] into the form field labelled [label].
Future<void> enterField(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextFormField, label);
  await scrollTo(tester, field);
  await tester.enterText(field, text);
}

/// Taps [tab] in the bottom bar (the same word may also be on the screen).
Future<void> openTab(WidgetTester tester, String tab) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
  );
  await tester.pumpAndSettle();
}

/// Picks [name] in the searchable company list.
Future<void> chooseCompany(
  WidgetTester tester,
  String name, {
  String label = 'Company',
}) async {
  await tapOn(tester, find.widgetWithText(InputDecorator, label));
  await tester.enterText(find.byType(TextField).last, name);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, name).first);
  await tester.pumpAndSettle();
}
