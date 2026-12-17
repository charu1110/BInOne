import 'package:binone/core/auth/auth_providers.dart';
import 'package:binone/features/access/access_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_access_repository.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/widget_actions.dart';

const _googleAgent = AuthSession(
  uid: 'new-agent',
  isAnonymous: false,
  email: 'New.Agent@Example.com',
  emailVerified: true,
);

void main() {
  test('people are approved by verified email (lower case) or phone', () {
    expect(_googleAgent.inviteId, 'new.agent@example.com');
    expect(
      const AuthSession(
        uid: 'x',
        isAnonymous: false,
        email: 'a@example.com',
      ).inviteId,
      isNull,
    );
    expect(
      const AuthSession(
        uid: 'x',
        isAnonymous: false,
        phoneNumber: '+919812345678',
      ).inviteId,
      '+919812345678',
    );
  });

  test('typed emails and mobiles become invite ids', () {
    expect(normalizeInviteId(' Ravi@Gmail.com '), 'ravi@gmail.com');
    expect(normalizeInviteId('98123 45678'), '+919812345678');
    expect(normalizeInviteId('+91-98123-45678'), '+919812345678');
    expect(normalizeInviteId('12345'), isNull);
    expect(normalizeInviteId('not an email'), isNull);
  });

  testWidgets('a new person waits, asks to join, and gets in once approved', (
    tester,
  ) async {
    final access = FakeAccessRepository(approved: false);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(session: _googleAgent),
      access: access,
    );

    expect(find.text('Almost there'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.enterText(find.byType(TextField), 'New Agent');
    await tapOn(tester, find.text('Ask to join'));
    expect(find.text('Request sent'), findsOneWidget);
    expect(access.requests.single.inviteId, 'new.agent@example.com');
    expect(access.requests.single.name, 'New Agent');

    access.approveNow('new.agent@example.com');
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('the owner approves a request from More → Approve agents', (
    tester,
  ) async {
    final access = FakeAccessRepository(isAdmin: true);
    await access.requestAccess(_googleAgent, name: 'New Agent');
    await pumpApp(tester, access: access);

    await openTab(tester, 'More');
    await tapOn(tester, find.text('Approve agents'));
    expect(find.text('New Agent'), findsOneWidget);

    await tapOn(tester, find.widgetWithText(FilledButton, 'Approve').first);

    expect(access.invites, {'new.agent@example.com'});
    expect(access.requests, isEmpty);
    expect(find.text('Nobody is waiting.'), findsOneWidget);
  });

  testWidgets('the owner adds someone by mobile number', (tester) async {
    final access = FakeAccessRepository(isAdmin: true);
    await pumpApp(tester, access: access);
    await openTab(tester, 'More');
    await tapOn(tester, find.text('Approve agents'));

    await tester.enterText(
      find.widgetWithText(TextField, 'Gmail address or mobile number'),
      '98123 45678',
    );
    await tapOn(tester, find.widgetWithText(FilledButton, 'Approve'));

    expect(access.invites, {'+919812345678'});
    expect(find.text('+91 98123 45678'), findsOneWidget);
  });

  testWidgets('agents who are not admins never see Approve agents', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'More');
    expect(find.text('Approve agents'), findsNothing);
  });
}
