import 'money_rules.dart';
import 'policy.dart';
import 'policy_rules.dart';
import 'policy_status.dart';
import 'revival_rules.dart';

// A life policy whose premiums stop after it has "acquired paid-up value"
// stays alive with a reduced ("paid-up") sum assured instead of lapsing.
// Researched 2026-11-12 (IRDAI Insurance Products Regulations 2024 and its
// June 2024 master circular; LIC guides on PolicyBazaar / Ditto):
// - It usually needs 2–3 full years of premiums first; each plan decides.
//   Below that the policy just lapses with no value.
// - Paid-up sum assured ≈ sum assured × premiums paid ÷ premiums payable,
//   plus bonus already earned. Only an estimate: the insurer's statement
//   decides.
// - It can still be revived (back to full cover) within the revival period
//   counted from the first unpaid premium (FUP): usually 5 years, ULIP 3.

/// Full years of premiums usually needed before a paid-up value exists.
/// Plans differ (2 or 3), so the app only warns below this.
const paidUpMinYearsUsual = 2;

/// What the app can say about a paid-up life policy.
class PaidUpFacts {
  const PaidUpFacts({
    required this.firstUnpaid,
    required this.premiumsPaid,
    required this.fullYearsPaid,
    required this.revivableUntil,
    this.premiumsPayable,
    this.paidUpSumAssuredPaise,
  });

  /// First unpaid premium (FUP): typed by the agent, or the due date after
  /// "premiums paid up to".
  final DateTime firstUnpaid;
  final int premiumsPaid;

  /// Null when the term isn't known.
  final int? premiumsPayable;
  final int fullYearsPaid;

  /// Estimate; null without sum assured or term.
  final int? paidUpSumAssuredPaise;

  /// Usually revivable until (FUP + 5 years; ULIP + 3).
  final DateTime revivableUntil;

  /// Fewer full years paid than plans usually need for a paid-up value.
  bool get mayHaveNoValue => fullYearsPaid < paidUpMinYearsUsual;
}

/// Facts for a life policy with regular or limited premiums; null for other
/// types and single-premium plans (nothing left to stop paying).
PaidUpFacts? paidUpFacts(Policy policy) {
  if (policy.type != PolicyType.life || policy.paymentMode == null) {
    return null;
  }
  final paid = premiumsPaidCount(policy);
  final firstUnpaid =
      policy.firstUnpaidPremium ??
      dueDateAt(policy, paid) ??
      policy.paidUpTo ??
      policy.startDate;

  final dueMonths = monthsBetweenDues(policy);
  final payable = premiumsPayableCount(policy);
  final sumAssured = policy.sumAssuredPaise;

  return PaidUpFacts(
    firstUnpaid: firstUnpaid,
    premiumsPaid: paid,
    premiumsPayable: payable,
    fullYearsPaid: paid * dueMonths ~/ 12,
    paidUpSumAssuredPaise: sumAssured == null || payable == null
        ? null
        : sumAssured * (paid > payable ? payable : paid) ~/ payable,
    revivableUntil: addYears(
      firstUnpaid,
      policy.kindId == 'ulip' ? revivalYearsUnitLinked : revivalYearsUsual,
    ),
  );
}
