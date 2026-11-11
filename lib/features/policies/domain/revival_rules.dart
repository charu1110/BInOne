import 'policy.dart';
import 'policy_rules.dart';
import 'policy_status.dart';

// A lapsed life policy can usually be revived (restarted) by paying the
// missed premiums with interest, within a window counted from the first
// unpaid premium. LIC: 5 years (LIC press release, Jan 2026). Unit-linked
// plans usually allow 3. Insurers' policy wording decides — the app says
// "usually".

const revivalYearsUsual = 5;
const revivalYearsUnitLinked = 3;

/// Last day a lapsed life policy can usually still be revived, or null when
/// it isn't a lapsed life policy.
DateTime? usualRevivalDeadline(Policy policy, DateTime today) {
  if (policy.type != PolicyType.life) return null;
  final state = policyState(policy, today);
  final firstUnpaid = state.nextDue;
  if (state.status != LiveStatus.lapsed || firstUnpaid == null) return null;
  final years = policy.kindId == 'ulip'
      ? revivalYearsUnitLinked
      : revivalYearsUsual;
  return addYears(firstUnpaid, years);
}
