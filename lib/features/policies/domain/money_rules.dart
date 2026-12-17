import 'policy.dart';
import 'policy_rules.dart';
import 'policy_status.dart';

// What customers care about most: what they have paid, what is left to pay,
// and the money coming back (money-backs / survival benefits and maturity).
// Premium totals come from the premium schedule ("paid up to"), so they are
// "about" figures if the premium amount changed over the years.

/// Premium instalments due from the start up to "paid up to".
int premiumsPaidCount(Policy policy) {
  final paidUpTo = policy.paidUpTo;
  if (paidUpTo == null || policy.paymentMode == null) return 0;
  var paid = 0;
  while (true) {
    final due = dueDateAt(policy, paid);
    if (due == null || due.isAfter(paidUpTo)) return paid;
    paid++;
  }
}

/// All instalments over the premium-paying term; null when unknown.
int? premiumsPayableCount(Policy policy) {
  final years = premiumPayingYears(policy);
  if (policy.paymentMode == null || years == null || years == 0) return null;
  return years * 12 ~/ monthsBetweenDues(policy);
}

class PremiumProgress {
  const PremiumProgress({
    required this.paidCount,
    required this.paidPaise,
    this.payableCount,
  });

  final int paidCount;
  final int paidPaise;
  final int? payableCount;

  int? get remainingCount =>
      payableCount == null ? null : (payableCount! - paidCount).clamp(0, 999);

  int? remainingPaise(int premiumPaise) =>
      remainingCount == null ? null : remainingCount! * premiumPaise;
}

/// Premiums paid so far and still to pay; null for single premium.
PremiumProgress? premiumProgress(Policy policy) {
  if (policy.paymentMode == null) return null;
  final paid = premiumsPaidCount(policy);
  return PremiumProgress(
    paidCount: paid,
    paidPaise: paid * policy.premiumPaise,
    payableCount: premiumsPayableCount(policy),
  );
}

enum PayoutKind { moneyBack, maturity }

/// Where a payout stands on [today].
enum PayoutState { received, next, upcoming }

class Payout {
  const Payout({
    required this.policy,
    required this.kind,
    required this.date,
    this.amountPaise,
    this.lowPaise,
    this.highPaise,
  });

  final Policy policy;
  final PayoutKind kind;
  final DateTime date;

  /// A fixed amount (money-back, guaranteed maturity).
  final int? amountPaise;

  /// Non-guaranteed maturity: the 4% and 8% illustration figures.
  final int? lowPaise;
  final int? highPaise;

  /// For totals: the fixed amount, else the lower (4%) figure.
  int get countedPaise => amountPaise ?? lowPaise ?? highPaise ?? 0;
}

/// Money-backs and maturity of a running life policy, by date. Surrendered
/// or claimed policies pay nothing more.
List<Payout> payoutsOf(Policy policy) {
  if (policy.status == PolicyStatus.surrendered ||
      policy.status == PolicyStatus.claimed) {
    return const [];
  }
  final maturity = maturityDate(policy);
  final hasMaturityAmount =
      policy.maturityGuaranteedPaise != null ||
      policy.maturityAt4Paise != null ||
      policy.maturityAt8Paise != null;
  return [
    for (final benefit in policy.survivalBenefits)
      Payout(
        policy: policy,
        kind: PayoutKind.moneyBack,
        date: benefit.date,
        amountPaise: benefit.amountPaise,
      ),
    if (maturity != null && hasMaturityAmount)
      Payout(
        policy: policy,
        kind: PayoutKind.maturity,
        date: maturity,
        amountPaise: policy.maturityType == MaturityType.nonGuaranteed
            ? null
            : policy.maturityGuaranteedPaise,
        lowPaise: policy.maturityAt4Paise,
        highPaise: policy.maturityAt8Paise,
      ),
  ]..sort((a, b) => a.date.compareTo(b.date));
}

/// Received (before today), the next one (today or the first after), or
/// later.
PayoutState payoutState(Payout payout, List<Payout> ofPolicy, DateTime today) {
  if (payout.date.isBefore(today)) return PayoutState.received;
  final next = ofPolicy.where((p) => !p.date.isBefore(today)).firstOrNull;
  return identical(next, payout) ? PayoutState.next : PayoutState.upcoming;
}

/// Payouts of [policies] from [today] on (up to [until] if given), soonest
/// first — for a client, a family or the whole book.
List<Payout> upcomingPayouts(
  List<Policy> policies,
  DateTime today, {
  DateTime? until,
}) {
  return [
    for (final policy in policies)
      for (final payout in payoutsOf(policy))
        if (!payout.date.isBefore(today) &&
            (until == null || !payout.date.isAfter(until)))
          payout,
  ]..sort((a, b) => a.date.compareTo(b.date));
}

/// How far ahead Home's "Money-backs & maturities" list looks.
const payoutsSoonDays = 30;
