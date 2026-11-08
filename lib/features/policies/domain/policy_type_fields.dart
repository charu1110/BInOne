import 'policy.dart';

/// What the cover amount is called for a type, or none (motor's IDV comes
/// with the motor details).
enum CoverKind { sumAssured, sumInsured, none }

/// Which parts of the policy form a policy type and plan kind use. Hidden
/// parts are not saved, so e.g. a health policy never carries riders.
class PolicyTypeFields {
  const PolicyTypeFields({
    this.cover = CoverKind.sumAssured,
    this.payType = true,
    this.term = true,
    this.maturity = false,
    this.survivalBenefits = false,
    this.pension = false,
    this.riders = false,
    this.nominees = true,
  });

  final CoverKind cover;

  /// Regular / limited / single. Without it the policy renews regularly.
  final bool payType;

  /// Policy term in years (health/motor renew every year instead).
  final bool term;

  /// Maturity date and guaranteed / non-guaranteed maturity amounts.
  final bool maturity;

  /// Money-back payouts during the term.
  final bool survivalBenefits;

  /// Pension amount, how often it's paid and from when.
  final bool pension;
  final bool riders;
  final bool nominees;
}

const _lifeSavings = PolicyTypeFields(
  maturity: true,
  survivalBenefits: true,
  riders: true,
);

/// Life plan kinds that differ from a savings plan.
const _lifeKinds = <String, PolicyTypeFields>{
  'term': PolicyTypeFields(riders: true),
  'pension': PolicyTypeFields(pension: true),
  'ulip': PolicyTypeFields(maturity: true, riders: true),
};

const _health = PolicyTypeFields(
  cover: CoverKind.sumInsured,
  payType: false,
  term: false,
);

const _motor = PolicyTypeFields(
  cover: CoverKind.none,
  payType: false,
  term: false,
  nominees: false,
);

// Unknown kinds of policy get every field, so nothing is lost.
const _other = PolicyTypeFields(
  maturity: true,
  survivalBenefits: true,
  pension: true,
  riders: true,
);

PolicyTypeFields fieldsFor(PolicyType type, [String? kindId]) => switch (type) {
  PolicyType.life => _lifeKinds[kindId] ?? _lifeSavings,
  PolicyType.health => _health,
  PolicyType.motor => _motor,
  PolicyType.other => _other,
};
