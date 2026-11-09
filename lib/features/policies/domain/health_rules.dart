import 'policy.dart';
import 'policy_rules.dart';

// Health insurance rules from IRDAI's Master Circular on Health Insurance
// Business (29 May 2024). Waiting periods differ by product, so the form
// only pre-fills these; the agent copies the real ones from the policy.

/// Usual waiting before any illness is covered (accidents are covered from
/// day one).
const usualInitialWaitingDays = 30;

/// IRDAI's maximum for pre-existing illnesses (was 48 before April 2024).
const usualPreExistingWaitingMonths = 36;

/// Common waiting for named diseases (cataract, hernia, joints…); IRDAI's
/// maximum is also 36.
const usualSpecificWaitingMonths = 24;

/// IRDAI's cap for any waiting period.
const maxWaitingMonths = 36;

/// After this many months of continuous cover a claim can't be rejected for
/// non-disclosure, except for proven fraud (was 96 before April 2024).
const moratoriumMonths = 60;

/// Multi-year health plans run for at most this many years per renewal.
const healthPeriodYearsOptions = [1, 2, 3];

enum WaitingKind { initial, preExisting, specificDiseases, moratorium }

/// The date one kind of waiting ends.
class WaitingMilestone {
  const WaitingMilestone(this.kind, this.date);

  final WaitingKind kind;
  final DateTime date;

  bool isReached(DateTime today) => !today.isBefore(date);
}

/// When each waiting period ends, counted from "covered since" (or the
/// start date for a first policy). Only the ones the policy has.
List<WaitingMilestone> waitingMilestones(Policy policy) {
  final health = policy.health;
  if (health == null) return const [];
  final from = health.coveredSince ?? policy.startDate;
  return [
    if (health.initialWaitingDays case final days?)
      WaitingMilestone(WaitingKind.initial, from.add(Duration(days: days))),
    if (health.preExistingWaitingMonths case final months?)
      WaitingMilestone(WaitingKind.preExisting, addMonths(from, months)),
    if (health.specificWaitingMonths case final months?)
      WaitingMilestone(WaitingKind.specificDiseases, addMonths(from, months)),
    WaitingMilestone(WaitingKind.moratorium, addMonths(from, moratoriumMonths)),
  ];
}

/// Sum insured (the policy's, or each member's added up) plus the bonus
/// earned. Null when no cover amount is known.
int? totalHealthCoverPaise(Policy policy) {
  final health = policy.health;
  final memberCover = health?.members
      .map((m) => m.sumInsuredPaise ?? 0)
      .fold(0, (a, b) => a + b);
  final base =
      policy.sumAssuredPaise ??
      (memberCover == null || memberCover == 0 ? null : memberCover);
  if (base == null) return null;
  return base + (health?.bonusPaise ?? 0);
}
