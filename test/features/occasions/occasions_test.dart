import 'package:binone/core/utils/dates.dart';
import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/occasions/occasions.dart';
import 'package:binone/features/occasions/occasions_card.dart';
import 'package:binone/features/policies/domain/policy.dart';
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

  test('lists birthdays, family members on policies and weddings', () {
    final asha = Client(
      id: 'c1',
      name: 'Asha Verma',
      mobile: '+919876500001',
      dateOfBirth: DateTime.utc(1980, 11, 13),
      consentAt: DateTime.utc(2026),
      weddingAnniversary: DateTime.utc(2005, 11, 15),
    );
    final ravi = _born('c2', 'Ravi Kumar', DateTime.utc(1975, 12, 30));
    final occasions = upcomingOccasions(
      [asha, ravi],
      [
        // Asha's son is insured on her policy but isn't a client.
        samplePolicy(
          id: 'p1',
          clientId: 'c1',
          startDate: DateTime.utc(2020, 11, 14),
          insured: InsuredPerson.other(
            name: 'Kabir Verma',
            dateOfBirth: DateTime.utc(2010, 11, 12),
            relation: FamilyRelation.son,
          ),
        ),
      ],
      today,
    );

    expect(occasions.map((o) => (o.kind, o.name, o.years)), [
      (OccasionKind.birthday, 'Kabir Verma', 16),
      (OccasionKind.birthday, 'Asha Verma', 46),
      (OccasionKind.wedding, 'Asha Verma', 21),
    ]);
    // A family member's greeting goes to the policyholder's phone.
    expect(occasions.first.client.id, 'c1');
  });

  test('no policy anniversaries any more', () {
    final occasions = upcomingOccasions(
      [_born('c1', 'Asha Verma', DateTime.utc(1980, 1, 1))],
      [samplePolicy(clientId: 'c1', startDate: DateTime.utc(2020, 11, 12))],
      today,
    );
    expect(occasions, isEmpty);
  });

  test('greetings use the first name and the chosen language', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final asha = _born('c1', 'Asha Verma', DateTime.utc(1980, 1, 1));
    final wedding = Occasion(
      kind: OccasionKind.wedding,
      date: today,
      client: asha,
      years: 21,
    );
    expect(
      greetingMessage(l10n, ReminderLanguage.english, wedding),
      contains('Happy wedding anniversary, Asha ji'),
    );
    expect(
      greetingMessage(l10n, ReminderLanguage.hindi, wedding),
      contains('Asha जी'),
    );
    final child = Occasion(
      kind: OccasionKind.birthday,
      date: today,
      client: asha,
      years: 16,
      personName: 'Kabir Verma',
    );
    final english = greetingMessage(l10n, ReminderLanguage.english, child);
    expect(english, contains('Dear Asha ji'));
    expect(english, contains('wishing Kabir'));
  });

  testWidgets("Home shows today's birthday with a greeting button", (
    tester,
  ) async {
    final dob = addYears(todayInIndia(), -40);
    await pumpApp(
      tester,
      clients: FakeClientsRepository([_born('c1', 'Asha Verma', dob)]),
      policies: FakePoliciesRepository(),
    );
    // On Home's Today checklist, with a greeting button.
    await scrollTo(tester, find.textContaining('Birthday · turns 40'));
    expect(find.text('Asha Verma'), findsOneWidget);
    expect(find.byTooltip('Send greeting on WhatsApp'), findsOneWidget);
  });
}
