import '../clients/domain/client.dart';
import '../policies/domain/health_details.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart';

// Birthdays and wedding anniversaries — the personal touches that keep an
// agent remembered (and bring referrals). Policy anniversaries were removed
// at the owner's request (2026-11-11): only personal dates.

enum OccasionKind { birthday, wedding }

class Occasion {
  const Occasion({
    required this.kind,
    required this.date,
    required this.client,
    required this.years,
    this.personName,
  });

  final OccasionKind kind;

  /// This year's date of the occasion.
  final DateTime date;

  /// Whose phone the greeting goes to: the person themself, or — for a
  /// family member typed on a policy ([personName]) — the policyholder.
  final Client client;

  /// Age turning (birthday) or years married (wedding).
  final int years;

  /// A family member who isn't a client, e.g. a child insured on the
  /// parent's policy. Null when the occasion is [client]'s own.
  final String? personName;

  /// Who is celebrating.
  String get name => personName ?? client.name;
}

/// The next date on or after [today] that falls on [original]'s day and
/// month (29 Feb becomes 28 Feb in other years).
DateTime nextAnniversary(DateTime original, DateTime today) {
  final thisYear = addYears(original, today.year - original.year);
  return thisYear.isBefore(today)
      ? addYears(original, today.year + 1 - original.year)
      : thisYear;
}

/// Birthdays (clients, and family members named on their policies) and
/// wedding anniversaries within [days] from [today] (today included),
/// soonest first.
List<Occasion> upcomingOccasions(
  List<Client> clients,
  List<Policy> policies,
  DateTime today, {
  int days = 7,
}) {
  final until = today.add(Duration(days: days));
  bool soon(DateTime date) => !date.isAfter(until);
  final byId = {for (final c in clients) c.id: c};
  final occasions = <Occasion>[];

  for (final client in clients) {
    final birthday = nextAnniversary(client.dateOfBirth, today);
    if (soon(birthday)) {
      occasions.add(
        Occasion(
          kind: OccasionKind.birthday,
          date: birthday,
          client: client,
          years: birthday.year - client.dateOfBirth.year,
        ),
      );
    }
    final married = client.weddingAnniversary;
    if (married != null) {
      final date = nextAnniversary(married, today);
      if (soon(date) && date.year > married.year) {
        occasions.add(
          Occasion(
            kind: OccasionKind.wedding,
            date: date,
            client: client,
            years: date.year - married.year,
          ),
        );
      }
    }
  }

  // Family members typed on policies (insured person, health members) who
  // aren't clients themselves; each person once.
  final seen = {for (final c in clients) _personKey(c.name, c.dateOfBirth)};
  for (final policy in policies) {
    final holder = byId[policy.clientId];
    if (holder == null) continue;
    for (final person in [
      ?policy.insured,
      for (final member in policy.health?.members ?? const <HealthMember>[])
        member.person,
    ]) {
      final name = person.name;
      final born = person.dateOfBirth;
      if (person.clientId != null || name == null || born == null) continue;
      if (!seen.add(_personKey(name, born))) continue;
      final birthday = nextAnniversary(born, today);
      if (soon(birthday)) {
        occasions.add(
          Occasion(
            kind: OccasionKind.birthday,
            date: birthday,
            client: holder,
            years: birthday.year - born.year,
            personName: name,
          ),
        );
      }
    }
  }
  return occasions..sort((a, b) => a.date.compareTo(b.date));
}

String _personKey(String name, DateTime born) =>
    '${name.trim().toLowerCase()}|${born.year}-${born.month}-${born.day}';
