import 'package:binone/features/more/account_deletion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_account_deleter.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/widget_actions.dart';

Future<void> _startDelete(WidgetTester tester) async {
  await openTab(tester, 'More');
  await tapOn(tester, find.text('Delete my account and data'));
}

Finder get _deleteButton => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.widgetWithText(FilledButton, 'Delete forever'),
);

void main() {
  testWidgets('the privacy policy opens from More', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'More');
    await tapOn(tester, find.text('Privacy policy'));
    await scrollTo(tester, find.text('What we never do'));
    expect(find.text('What we never do'), findsOneWidget);
  });

  testWidgets('deleting needs DELETE typed, then signs out', (tester) async {
    final deleter = FakeAccountDeleter();
    final auth = FakeAuthRepository();
    await pumpApp(tester, deleter: deleter, auth: auth);
    await _startDelete(tester);

    expect(tester.widget<FilledButton>(_deleteButton).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'delete');
    await tester.pumpAndSettle();
    await tapOn(tester, _deleteButton);

    expect(deleter.deleted, isTrue);
    expect(auth.session, isNull);
    expect(find.text('Send code'), findsOneWidget);
  });

  testWidgets('an old sign-in asks to sign in again, deleting nothing', (
    tester,
  ) async {
    final deleter = FakeAccountDeleter()..fails = DeletionProblem.signInAgain;
    await pumpApp(tester, deleter: deleter);
    await _startDelete(tester);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await tapOn(tester, _deleteButton);

    expect(find.text('Please sign in again first'), findsOneWidget);
    expect(deleter.deleted, isFalse);
  });
}
