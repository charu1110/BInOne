import 'package:binone/core/utils/dates.dart';
import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/occasions/occasions.dart';
import 'package:binone/features/occasions/occasions_card.dart';
import 'package:binone/features/policies/domain/policy_rules.dart';
import 'package:binone/features/policies/presentation/premium_actions.dart';
import 'package:binone/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

Client _born(String id, String name, DateTime dob) => Client(
  id: id,
  name: name,
  mobile: '+919876500001',
  dateOfBirth: dob,
  consentAt: DateTime.utc(2026, 1, 1),
  gender: Gender.female,
);

void main() {
  final today = DateTime.utc(2026, 11, 11);

  test('next anniversary: later this year, or next year once passed', () {
    expect(
      nextAnniversary(DateTime.utc(1980, 11, 15), today),
      DateTime.utc(2026, 11, 15),
    );
    expect(nextAnniversary(DateTime.utc(1980, 11, 11), today), today);
    expect(
      nextAnniversary(DateTime.utc(1980, 11, 10), today),
      DateTime.utc(2027, 11, 10),
    );
    // Born on 29 Feb: celebrated on 28 Feb in other years.
    expect(
      nextAnniversary(DateTime.utc(1996, 2, 29), DateTime.utc(2027, 1, 1)),
      DateTime.utc(2027, 2, 28),
    );
  });

  test('lists this week\'s birthdays and running policies\' anniversaries', () {
    final asha = _born('c1', 'Asha Verma', DateTime.utc(1980, 11, 13));
    final ravi = _born('c2', 'Ravi Kumar', DateTime.utc(1975, 12, 30));
    final occasions = upcomingOccasions(
      [asha, ravi],
      [
        // 6 years on 14 Nov.
        samplePolicy(
          id: 'p1',
          clientId: 'c1',
          startDate: DateTime.utc(2020, 11, 14),
          paidUpTo: DateTime.utc(2025, 11, 14),
        ),
        // Lapsed long ago: no anniversary message.
        samplePolicy(
          id: 'p2',
          clientId: 'c1',
          startDate: DateTime.utc(2015, 11, 12),
          paidUpTo: DateTime.utc(2017, 11, 12),
        ),
        // Started this week: not an anniversary yet.
        samplePolicy(id: 'p3', clientId: 'c2', startDate: today),
      ],
      today,
    );

    expect(occasions.map((o) => (o.kind, o.client.id, o.years)), [
      (OccasionKind.birthday, 'c1', 46),
      (OccasionKind.policyAnniversary, 'c1', 6),
    ]);
  });

  test('greetings use the first name and the chosen language', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final occasion = Occasion(
      kind: OccasionKind.policyAnniversary,
      date: today,
      client: _born('c1', 'Asha Verma', DateTime.utc(1980, 1, 1)),
      years: 6,
      policy: samplePolicy(policyNumber: '919000101'),
    );
    final english = greetingMessage(l10n, ReminderLanguage.english, occasion);
    expect(english, contains('Asha ji'));
    expect(english, contains('919000101'));
    expect(english, contains('6 years'));
    final hindi = greetingMessage(l10n, ReminderLanguage.hindi, occasion);
    expect(hindi, contains('Asha जी'));
  });

  testWidgets('Home shows a birthday this week with a greeting button', (
    tester,
  ) async {
    final dob = addYears(todayInIndia().add(const Duration(days: 2)), -40);
    await pumpApp(
      tester,
      clients: FakeClientsRepository([_born('c1', 'Asha Verma', dob)]),
      policies: FakePoliciesRepository(),
    );
    // Home is a long list: scroll down to the card.
    await scrollTo(tester, find.text('Asha Verma turns 40'));
    expect(find.text('This week: birthdays & anniversaries'), findsOneWidget);
    expect(find.text('Asha Verma turns 40'), findsOneWidget);
  });
}
