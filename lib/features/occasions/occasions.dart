import '../clients/domain/client.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart';
import '../policies/domain/policy_status.dart';

// Birthdays and policy anniversaries coming up — the small touches that
// keep an agent remembered (and bring referrals).

enum OccasionKind { birthday, policyAnniversary }

class Occasion {
  const Occasion({
    required this.kind,
    required this.date,
    required this.client,
    required this.years,
    this.policy,
  });

  final OccasionKind kind;

  /// This year's date of the occasion.
  final DateTime date;
  final Client client;

  /// Age turning (birthday) or policy years completed (anniversary).
  final int years;

  /// For anniversaries.
  final Policy? policy;
}

/// The next date on or after [today] that falls on [original]'s day and
/// month (29 Feb becomes 28 Feb in other years).
DateTime nextAnniversary(DateTime original, DateTime today) {
  final thisYear = addYears(original, today.year - original.year);
  return thisYear.isBefore(today)
      ? addYears(original, today.year + 1 - original.year)
      : thisYear;
}

/// Birthdays and anniversaries of running policies within [days] from
/// [today] (today included), soonest first.
List<Occasion> upcomingOccasions(
  List<Client> clients,
  List<Policy> policies,
  DateTime today, {
  int days = 7,
}) {
  final until = today.add(Duration(days: days));
  final byId = {for (final c in clients) c.id: c};
  final occasions = <Occasion>[
    for (final client in clients)
      if (nextAnniversary(client.dateOfBirth, today) case final date
          when !date.isAfter(until))
        Occasion(
          kind: OccasionKind.birthday,
          date: date,
          client: client,
          years: date.year - client.dateOfBirth.year,
        ),
    for (final policy in policies)
      if (byId[policy.clientId] case final client?)
        if (nextAnniversary(policy.startDate, today) case final date
            when !date.isAfter(until) &&
                date.year > policy.startDate.year &&
                _running(policy, today))
          Occasion(
            kind: OccasionKind.policyAnniversary,
            date: date,
            client: client,
            years: date.year - policy.startDate.year,
            policy: policy,
          ),
  ];
  return occasions..sort((a, b) => a.date.compareTo(b.date));
}

/// Anniversaries are worth a message only for policies still running.
bool _running(Policy policy, DateTime today) =>
    switch (policyState(policy, today).status) {
      LiveStatus.inForce || LiveStatus.inGrace || LiveStatus.paidUp => true,
      _ => false,
    };
