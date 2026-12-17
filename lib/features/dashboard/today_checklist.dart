import '../clients/domain/client.dart';
import '../followups/follow_up.dart';
import '../occasions/occasions.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart';
import '../policies/domain/policy_status.dart';

// Home's "Today" checklist: only things that happen today, most urgent
// first. The longer lists (in grace, lapsed, expired, due in 30 days,
// follow-ups) each have their own page.

enum TodayKind {
  /// Unpaid tonight = lapses (life) or expires (motor / health renewal).
  lastDay,

  /// A premium falls due today (not its last day).
  dueToday,
  maturity,

  /// A money-back (survival benefit) payout is due today.
  survivalBenefit,

  /// Planned for today, or planned earlier and still not done.
  followUp,
  birthday,
  wedding,
}

class TodayItem {
  const TodayItem({
    required this.kind,
    this.client,
    this.policy,
    this.state,
    this.amountPaise,
    this.followUp,
    this.occasion,
  });

  final TodayKind kind;
  final Client? client;
  final Policy? policy;
  final PolicyState? state;

  /// Maturity or survival benefit amount, if known.
  final int? amountPaise;
  final FollowUp? followUp;
  final Occasion? occasion;
}

List<TodayItem> todayChecklist({
  required List<Policy> policies,
  required List<Client> clients,
  required List<FollowUp> followUps,
  required DateTime today,
}) {
  final byId = {for (final c in clients) c.id: c};
  final items = <TodayItem>[];

  for (final policy in policies) {
    final client = byId[policy.clientId];
    final state = policyState(policy, today);
    final due = state.nextDue;

    // Motor has no grace: its expiry day is its last day.
    final lastDay =
        (state.status == LiveStatus.inGrace && state.graceEnd == today) ||
        (state.status == LiveStatus.inForce &&
            due == today &&
            policy.type == PolicyType.motor);
    if (lastDay) {
      items.add(
        TodayItem(
          kind: TodayKind.lastDay,
          client: client,
          policy: policy,
          state: state,
        ),
      );
    } else if (state.status == LiveStatus.inForce && due == today) {
      items.add(
        TodayItem(
          kind: TodayKind.dueToday,
          client: client,
          policy: policy,
          state: state,
        ),
      );
    }

    final closed = switch (state.status) {
      LiveStatus.surrendered || LiveStatus.claimed => true,
      _ => false,
    };
    if (!closed && maturityDate(policy) == today) {
      items.add(
        TodayItem(
          kind: TodayKind.maturity,
          client: client,
          policy: policy,
          amountPaise: policy.maturityType == MaturityType.guaranteed
              ? policy.maturityGuaranteedPaise
              : null,
        ),
      );
    }
    if (!closed) {
      for (final benefit in policy.survivalBenefits) {
        if (benefit.date == today) {
          items.add(
            TodayItem(
              kind: TodayKind.survivalBenefit,
              client: client,
              policy: policy,
              amountPaise: benefit.amountPaise,
            ),
          );
        }
      }
    }
  }

  for (final followUp in followUps) {
    if (followUp.done || followUp.date.isAfter(today)) continue;
    items.add(
      TodayItem(
        kind: TodayKind.followUp,
        client: byId[followUp.clientId],
        followUp: followUp,
      ),
    );
  }

  for (final occasion in upcomingOccasions(clients, policies, today, days: 0)) {
    items.add(
      TodayItem(
        kind: occasion.kind == OccasionKind.wedding
            ? TodayKind.wedding
            : TodayKind.birthday,
        client: occasion.client,
        occasion: occasion,
      ),
    );
  }

  // Stable sort: by kind, keeping each kind's own order.
  final ordered = [for (final (i, item) in items.indexed) (i, item)]
    ..sort((a, b) {
      final byKind = a.$2.kind.index.compareTo(b.$2.kind.index);
      return byKind != 0 ? byKind : a.$1.compareTo(b.$1);
    });
  return [for (final (_, item) in ordered) item];
}
