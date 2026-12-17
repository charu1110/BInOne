import '../policies/domain/policy.dart';

// Updating an existing policy from a scanned document (e.g. adding the
// money-back schedule and maturity from a benefit illustration). The agent
// sees each change — what's saved now and what the document says — and
// ticks the ones to apply. Nothing changes without a tick.

enum ScanUpdateField {
  survivalBenefits,
  maturity,
  sumAssured,
  premium,
  policyTerm,
  premiumPayingTerm,
  planName,
  planUin,
}

/// One proposed change. [current] is null when nothing is saved yet.
class ScanUpdate {
  const ScanUpdate({
    required this.field,
    required this.current,
    required this.proposed,
  });

  final ScanUpdateField field;
  final Object? current;
  final Object proposed;

  /// Filling an empty field is ticked by default; replacing a saved value
  /// is left for the agent to decide.
  bool get fillsEmpty => current == null;
}

typedef MaturityValues = ({
  MaturityType type,
  int? guaranteed,
  int? at4,
  int? at8,
});

MaturityValues? _maturityOf(Policy p) => p.maturityType == null
    ? null
    : (
        type: p.maturityType!,
        guaranteed: p.maturityGuaranteedPaise,
        at4: p.maturityAt4Paise,
        at8: p.maturityAt8Paise,
      );

bool _sameBenefits(List<SurvivalBenefit> a, List<SurvivalBenefit> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].date != b[i].date || a[i].amountPaise != b[i].amountPaise) {
      return false;
    }
  }
  return true;
}

/// What the document ([scanned], a draft built from it) would change on
/// [current]. Only values the document actually gives are proposed.
List<ScanUpdate> proposeUpdates(
  Policy current,
  Policy scanned, {
  required bool premiumFound,
}) {
  ScanUpdate? change(ScanUpdateField field, Object? now, Object? found) =>
      found == null || found == now
      ? null
      : ScanUpdate(field: field, current: now, proposed: found);

  final scannedMaturity = _maturityOf(scanned);
  return [
    if (scanned.survivalBenefits.isNotEmpty &&
        !_sameBenefits(current.survivalBenefits, scanned.survivalBenefits))
      ScanUpdate(
        field: ScanUpdateField.survivalBenefits,
        current: current.survivalBenefits.isEmpty
            ? null
            : current.survivalBenefits,
        proposed: scanned.survivalBenefits,
      ),
    if (scannedMaturity != null && scannedMaturity != _maturityOf(current))
      ScanUpdate(
        field: ScanUpdateField.maturity,
        current: _maturityOf(current),
        proposed: scannedMaturity,
      ),
    ?change(
      ScanUpdateField.sumAssured,
      current.sumAssuredPaise,
      scanned.sumAssuredPaise,
    ),
    if (premiumFound)
      ?change(
        ScanUpdateField.premium,
        current.premiumPaise,
        scanned.premiumPaise,
      ),
    ?change(
      ScanUpdateField.policyTerm,
      current.policyTermYears,
      scanned.policyTermYears,
    ),
    ?change(
      ScanUpdateField.premiumPayingTerm,
      current.premiumPayingTermYears,
      scanned.premiumPayingTermYears,
    ),
    ?change(ScanUpdateField.planName, current.planName, scanned.planName),
    ?change(ScanUpdateField.planUin, current.planUin, scanned.planUin),
  ];
}

/// [current] with the ticked [updates] applied; everything else unchanged.
Policy applyUpdates(Policy current, Iterable<ScanUpdate> updates) {
  var policy = current;
  for (final update in updates) {
    final value = update.proposed;
    policy = switch (update.field) {
      ScanUpdateField.survivalBenefits => policy.copyWith(
        survivalBenefits: value as List<SurvivalBenefit>,
      ),
      ScanUpdateField.maturity => switch (value as MaturityValues) {
        final m => policy.copyWith(
          maturityType: m.type,
          maturityGuaranteedPaise: m.guaranteed,
          maturityAt4Paise: m.at4,
          maturityAt8Paise: m.at8,
        ),
      },
      ScanUpdateField.sumAssured => policy.copyWith(
        sumAssuredPaise: value as int,
      ),
      ScanUpdateField.premium => policy.copyWith(premiumPaise: value as int),
      ScanUpdateField.policyTerm => policy.copyWith(
        policyTermYears: value as int,
      ),
      // A shorter premium-paying term than the policy term = limited pay.
      ScanUpdateField.premiumPayingTerm => policy.copyWith(
        premiumPayingTermYears: value as int,
        payType: PremiumPayType.limited,
      ),
      ScanUpdateField.planName => policy.copyWith(planName: value as String),
      ScanUpdateField.planUin => policy.copyWith(planUin: value as String),
    };
  }
  return policy;
}
