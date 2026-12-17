import 'package:binone/core/auth/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/widget_actions.dart';

Future<void> _signIn(WidgetTester tester, {String code = '123456'}) async {
  await enterField(tester, 'Your mobile number', '98123 45678');
  await tapOn(tester, find.text('Send code'));
  await enterField(tester, '6-digit code', code);
  await tapOn(tester, find.text('Verify and continue'));
}

void main() {
  testWidgets('a signed-out agent sees login, then the app', (tester) async {
    final auth = FakeAuthRepository.signedOut();
    await pumpApp(tester, auth: auth);

    expect(find.text('Send code'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await _signIn(tester);

    expect(auth.sentTo, '+919812345678');
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a wrong code is explained and the agent stays on login', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository.signedOut());
    await _signIn(tester, code: FakeAuthRepository.wrongCode);

    expect(find.textContaining("didn't match"), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a temporary account keeps its data when signing in', (
    tester,
  ) async {
    final auth = FakeAuthRepository(
      session: const AuthSession(uid: 'old-anon', isAnonymous: true),
    );
    await pumpApp(tester, auth: auth);

    expect(find.textContaining('without signing in'), findsOneWidget);
    await _signIn(tester);

    expect(auth.session!.uid, 'old-anon');
    expect(auth.session!.isAnonymous, isFalse);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('More shows the number and signs out', (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);
    await openTab(tester, 'More');

    expect(find.text('+91 98123 45678'), findsOneWidget);
    await tapOn(tester, find.widgetWithText(TextButton, 'Sign out'));
    await tapOn(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Sign out'),
      ),
    );

    expect(auth.session, isNull);
    expect(find.text('Send code'), findsOneWidget);
  });

  testWidgets('Continue with Google signs in', (tester) async {
    final auth = FakeAuthRepository.signedOut();
    await pumpApp(tester, auth: auth);

    await tapOn(tester, find.text('Continue with Google'));

    expect(auth.session!.email, 'agent@example.com');
    expect(find.byType(NavigationBar), findsOneWidget);
    // More shows the Google account instead of a phone number.
    await openTab(tester, 'More');
    expect(find.text('agent@example.com'), findsOneWidget);
  });

  testWidgets('closing the Google chooser stays on login quietly', (
    tester,
  ) async {
    final auth = FakeAuthRepository.signedOut()..googleCancels = true;
    await pumpApp(tester, auth: auth);

    await tapOn(tester, find.text('Continue with Google'));

    expect(auth.session, isNull);
    expect(find.text('Send code'), findsOneWidget);
    expect(find.textContaining('try'), findsNothing);
  });
}
