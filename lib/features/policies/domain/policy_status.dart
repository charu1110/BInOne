import 'grace_periods.dart';
import 'motor_rules.dart';
import 'policy.dart';
import 'policy_rules.dart';
import 'renewal_rules.dart';

/// What the agent sees: worked out from the due dates and payments, unless
/// the agent has set paid-up / surrendered / claimed.
enum LiveStatus {
  inForce,
  inGrace,

  /// Life-type premium unpaid after grace (can usually be revived).
  lapsed,

  /// Motor or yearly health cover not renewed in time. Motor has no grace,
  /// so it expires the day after its expiry date.
  expired,
  matured,
  paidUp,
  surrendered,
  claimed,
}

class PolicyState {
  const PolicyState(this.status, {this.nextDue, this.graceEnd});

  final LiveStatus status;

  /// The earliest unpaid premium / renewal date, if any.
  final DateTime? nextDue;

  /// Last day the [nextDue] premium can be paid before the policy lapses.
  final DateTime? graceEnd;

  /// Days from today until [graceEnd] (0 = last day).
  int? graceDaysLeft(DateTime today) => graceEnd?.difference(today).inDays;
}

/// The [index]th due date (0 = the start date), or null when premiums have
/// stopped by then (end of the premium-paying term, or single pay).
DateTime? dueDateAt(Policy policy, int index) {
  final mode = policy.paymentMode;
  if (mode == null || index < 0) return null;
  // Motor renews on the earliest expiry of its parts, then every year.
  final motorRenewal = policy.motor == null
      ? null
      : firstMotorRenewal(policy.motor!);
  if (motorRenewal != null) {
    return index == 0 ? policy.startDate : addYears(motorRenewal, index - 1);
  }
  final due = addMonths(policy.startDate, index * monthsBetweenDues(policy));
  final payingYears = premiumPayingYears(policy);
  if (payingYears != null &&
      !due.isBefore(addYears(policy.startDate, payingYears))) {
    return null;
  }
  return due;
}

/// Index of the first due date after [date] (0 if [date] is null or before
/// the start).
int _firstIndexAfter(Policy policy, DateTime? date) {
  if (date == null) return 0;
  var index = 0;
  while (true) {
    final due = dueDateAt(policy, index);
    if (due == null || due.isAfter(date)) return index;
    index++;
  }
}

/// The earliest premium not yet paid (after [Policy.paidUpTo]), or null.
DateTime? nextUnpaidDue(Policy policy) =>
    dueDateAt(policy, _firstIndexAfter(policy, policy.paidUpTo));

/// The due date paid just before [due], to step back when a payment is
/// removed. Null when [due] is the first one.
DateTime? dueBefore(Policy policy, DateTime due) {
  final index = _firstIndexAfter(policy, due) - 1;
  return index <= 0 ? null : dueDateAt(policy, index - 1);
}

/// The latest due date on or before [today] — the default for "premiums paid
/// up to" when adding a policy (assumes the client is up to date).
DateTime? latestDueOnOrBefore(Policy policy, DateTime today) {
  final index = _firstIndexAfter(policy, today) - 1;
  return index < 0 ? null : dueDateAt(policy, index);
}

PolicyState policyState(Policy policy, DateTime today) {
  switch (policy.status) {
    case PolicyStatus.paidUp:
      return const PolicyState(LiveStatus.paidUp);
    case PolicyStatus.surrendered:
      return const PolicyState(LiveStatus.surrendered);
    case PolicyStatus.claimed:
      return const PolicyState(LiveStatus.claimed);
    case PolicyStatus.inForce || PolicyStatus.lapsed || PolicyStatus.matured:
      break;
  }

  final maturity = maturityDate(policy);
  if (maturity != null && !today.isBefore(maturity)) {
    return const PolicyState(LiveStatus.matured);
  }

  final due = nextUnpaidDue(policy);
  if (due == null || !today.isAfter(due)) {
    return PolicyState(LiveStatus.inForce, nextDue: due);
  }
  final graceEnd = due.add(Duration(days: graceDays(policy)));
  final status = !today.isAfter(graceEnd)
      ? LiveStatus.inGrace
      : usesRenewal(policy)
      ? LiveStatus.expired
      : LiveStatus.lapsed;
  return PolicyState(status, nextDue: due, graceEnd: graceEnd);
}

/// The lists on Home and the Dues tab; each opens on its own page.
enum DueBucket {
  /// Due date passed, still within grace.
  inGrace,

  /// Due today or within the next [dueSoonDays] days.
  dueSoon,
  lapsed,
  expired,
}

/// How far ahead "Due in 30 days" looks.
const dueSoonDays = 30;

class DueItem {
  const DueItem(this.policy, this.state, this.bucket);

  final Policy policy;
  final PolicyState state;
  final DueBucket bucket;
}

/// The most urgent premium of a client, for the badge in the clients list.
enum ClientDue { inGrace, dueSoon }

/// Each client with a policy in grace (most urgent) or due soon.
Map<String, ClientDue> clientDueFlags(List<Policy> policies, DateTime today) {
  final flags = <String, ClientDue>{};
  for (final item in collectDues(policies, today)) {
    final id = item.policy.clientId;
    if (item.bucket == DueBucket.inGrace) {
      flags[id] = ClientDue.inGrace;
    } else if (item.bucket == DueBucket.dueSoon) {
      flags.putIfAbsent(id, () => ClientDue.dueSoon);
    }
  }
  return flags;
}

/// Policies needing attention: in grace, due within [dueSoonDays] days,
/// lapsed or expired. Lists you act on (in grace, due soon) are soonest
/// first; lapsed and expired are most recent first.
List<DueItem> collectDues(List<Policy> policies, DateTime today) {
  DueBucket? bucketOf(PolicyState state) {
    final due = state.nextDue;
    if (due == null) return null;
    return switch (state.status) {
      LiveStatus.lapsed => DueBucket.lapsed,
      LiveStatus.expired => DueBucket.expired,
      LiveStatus.inGrace => DueBucket.inGrace,
      LiveStatus.inForce
          when !due.isAfter(today.add(const Duration(days: dueSoonDays))) =>
        DueBucket.dueSoon,
      _ => null,
    };
  }

  final items = <DueItem>[
    for (final policy in policies)
      if (policyState(policy, today) case final state
          when bucketOf(state) != null)
        DueItem(policy, state, bucketOf(state)!),
  ];
  return items..sort((a, b) {
    final byBucket = a.bucket.index.compareTo(b.bucket.index);
    if (byBucket != 0) return byBucket;
    final byDate = a.state.nextDue!.compareTo(b.state.nextDue!);
    return a.bucket == DueBucket.lapsed || a.bucket == DueBucket.expired
        ? -byDate
        : byDate;
  });
}

/// The items of one list, in that list's order.
List<DueItem> duesIn(List<DueItem> items, DueBucket bucket) =>
    items.where((item) => item.bucket == bucket).toList();
