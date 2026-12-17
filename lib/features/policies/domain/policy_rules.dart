import '../../../core/utils/dates.dart';
import '../../codes/domain/code_rules.dart';
import 'policy.dart';

/// Age below which a nominee needs an appointee.
const adultAge = 18;

/// [date] moved by [months], keeping the day of the month where possible.
/// A day that doesn't exist in the target month becomes its last day
/// (31 Jan + 1 month → 28/29 Feb), instead of rolling into the next month.
DateTime addMonths(DateTime date, int months) {
  final totalMonths = date.year * 12 + (date.month - 1) + months;
  final year = totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;
  final lastDay = DateTime.utc(year, month + 1, 0).day;
  return DateTime.utc(year, month, date.day > lastDay ? lastDay : date.day);
}

DateTime addYears(DateTime date, int years) => addMonths(date, years * 12);

int monthsBetweenPremiums(PaymentMode mode) => switch (mode) {
  PaymentMode.yearly => 12,
  PaymentMode.halfYearly => 6,
  PaymentMode.quarterly => 3,
  PaymentMode.monthly => 1,
};

/// Months from one due date to the next. A yearly-paid multi-year health
/// plan (2 or 3 years) is paid once per period.
int monthsBetweenDues(Policy policy) {
  final mode = policy.paymentMode!;
  final years = policy.health?.periodYears ?? 1;
  return mode == PaymentMode.yearly ? 12 * years : monthsBetweenPremiums(mode);
}

/// Years over which premiums are paid: the whole term for regular pay, the
/// premium-paying term for limited pay, none for single pay. Null if unknown.
int? premiumPayingYears(Policy policy) => switch (policy.payType) {
  PremiumPayType.regular => policy.policyTermYears,
  PremiumPayType.limited => policy.premiumPayingTermYears,
  PremiumPayType.single => 0,
};

DateTime? maturityDate(Policy policy) {
  final term = policy.policyTermYears;
  return term == null ? null : addYears(policy.startDate, term);
}

/// Money-back payouts that follow a pattern, e.g. "after 5 years, then every
/// 5 years, 15% of sum assured". Only payouts before maturity are made — the
/// maturity amount is entered separately.
List<SurvivalBenefit> survivalBenefitsByPattern({
  required DateTime startDate,
  required int termYears,
  required int firstAfterYears,
  required int everyYears,
  required int percentOfSumAssured,
  required int sumAssuredPaise,
}) {
  if (firstAfterYears < 1 || everyYears < 1) return const [];
  // Whole paise, rounded to the nearest paisa (no floating point).
  final amount = (sumAssuredPaise * percentOfSumAssured + 50) ~/ 100;
  return [
    for (var years = firstAfterYears; years < termYears; years += everyYears)
      SurvivalBenefit(date: addYears(startDate, years), amountPaise: amount),
  ];
}

/// What's wrong with a limited-pay paying term, if anything.
enum PayTermProblem { longerThanTerm, sameAsTerm }

/// Limited pay means paying for fewer years than the policy runs; paying
/// for every year of the term is regular pay. Null while the term is unknown.
PayTermProblem? limitedPayTermProblem({
  required int payingYears,
  required int? policyTermYears,
}) {
  if (policyTermYears == null) return null;
  if (payingYears > policyTermYears) return PayTermProblem.longerThanTerm;
  if (payingYears == policyTermYears) return PayTermProblem.sameAsTerm;
  return null;
}

int totalSharePercent(List<Nominee> nominees) =>
    nominees.fold(0, (sum, nominee) => sum + nominee.sharePercent);

/// Shares must add up to exactly 100% (nothing to check with no nominees).
bool nomineeSharesAreValid(List<Nominee> nominees) =>
    nominees.isEmpty || totalSharePercent(nominees) == 100;

bool isMinor(DateTime? dateOfBirth, DateTime today) =>
    dateOfBirth != null && ageOn(dateOfBirth, today) < adultAge;

/// The share left to give the next nominee, so it can be pre-filled.
int remainingSharePercent(List<Nominee> nominees) {
  final remaining = 100 - totalSharePercent(nominees);
  return remaining < 0 ? 0 : remaining;
}

/// Policies matching [query] (policy number, plan, company or the
/// proposer's name from [clientNames]) and, if given, of [type] — sorted by
/// proposer name, then policy number.
List<Policy> searchPolicies(
  List<Policy> policies, {
  required Map<String, String> clientNames,
  String query = '',
  PolicyType? type,
}) {
  final text = query.trim().toLowerCase();
  // Plates are stored without spaces, so "PB 10 AB" is searched as "pb10ab".
  final plateText = text.replaceAll(RegExp(r'[^a-z0-9]'), '');
  String nameOf(Policy p) => (clientNames[p.clientId] ?? '').toLowerCase();

  bool matchesPlate(Policy policy) {
    final plate = policy.motor?.registrationNumber?.toLowerCase();
    return plate != null && plateText.isNotEmpty && plate.contains(plateText);
  }

  bool matches(Policy policy) {
    if (text.isEmpty) return true;
    return matchesPlate(policy) ||
        [
          policy.policyNumber,
          policy.planName ?? '',
          policy.insurerName,
          nameOf(policy),
        ].any((value) => value.toLowerCase().contains(text));
  }

  return [
    for (final policy in policies)
      if ((type == null || policy.type == type) && matches(policy)) policy,
  ]..sort((a, b) {
    final byName = nameOf(a).compareTo(nameOf(b));
    return byName != 0 ? byName : a.policyNumber.compareTo(b.policyNumber);
  });
}

/// Ids of clients (proposer or insured) with at least one policy sold under
/// [codeId] or, if [codeId] is null, with a source of [kind].
Set<String> clientIdsWithSource(
  List<Policy> policies, {
  String? codeId,
  SourceKind? kind,
}) {
  bool matches(PolicySource source) =>
      codeId != null ? source.codeId == codeId : source.kind == kind;

  return {
    for (final policy in policies)
      if (matches(policy.source)) ...[
        policy.clientId,
        ?policy.insured?.clientId,
      ],
  };
}

/// How many policies were sold under the code with [codeId].
int countPoliciesUsingCode(List<Policy> policies, String codeId) =>
    policies.where((policy) => policy.source.codeId == codeId).length;

/// The distinct sources of [policies], in first-seen order — e.g. to show
/// which codes a client's policies are under.
List<PolicySource> distinctSources(List<Policy> policies) {
  final seen = <String>{};
  return [
    for (final policy in policies)
      if (seen.add(_sourceKey(policy.source))) policy.source,
  ];
}

String _sourceKey(PolicySource source) => switch (source.kind) {
  SourceKind.myCode => 'code:${source.codeId}',
  SourceKind.online => 'online:${source.platform ?? ''}',
  SourceKind.otherAgent => 'agent:${source.agentName}',
};

/// Policy numbers are unique within a company. Numbers are compared without
/// spaces and case; [editingId] is skipped so re-saving isn't a duplicate.
bool isDuplicatePolicyNumber({
  required List<Policy> existing,
  required String insurerName,
  required String policyNumber,
  String? editingId,
}) {
  final company = insurerName.trim().toLowerCase();
  final number = normalizeCodeNumber(policyNumber);
  return existing.any(
    (policy) =>
        policy.id != editingId &&
        policy.insurerName.trim().toLowerCase() == company &&
        normalizeCodeNumber(policy.policyNumber) == number,
  );
}

/// Policies where [clientId] is the proposer or the insured person.
List<Policy> policiesOfClient(List<Policy> policies, String clientId) => [
  for (final policy in policies)
    if (policy.clientId == clientId || policy.insured?.clientId == clientId)
      policy,
];
