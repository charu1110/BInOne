import 'claim.dart';
import 'motor_details.dart';
import 'motor_rules.dart';
import 'policy.dart';
import 'policy_rules.dart';
import 'policy_status.dart';
import 'policy_year.dart';

/// Health and motor cover is bought again every term ("renewed"), often
/// with a new policy number, new premium and new cover. Instalments in
/// between (e.g. monthly health) are still just "Mark paid".
bool usesRenewal(Policy policy) =>
    policy.type == PolicyType.motor ||
    (policy.type == PolicyType.health &&
        policy.paymentMode == PaymentMode.yearly);

/// First day of the next term: the day after the earliest motor expiry,
/// or the next due date for health.
DateTime renewalStartDate(Policy policy) {
  final motor = policy.motor;
  final firstExpiry = motor == null ? null : firstMotorRenewal(motor);
  if (firstExpiry != null) return firstExpiry.add(const Duration(days: 1));
  return nextUnpaidDue(policy) ??
      addYears(policy.startDate, policy.health?.periodYears ?? 1);
}

/// The term being renewed, as a history line.
PolicyYear currentYear(Policy policy) => PolicyYear(
  startDate: policy.startDate,
  endDate: renewalStartDate(policy).subtract(const Duration(days: 1)),
  policyNumber: policy.policyNumber,
  insurerId: policy.insurerId,
  insurerName: policy.insurerName,
  premiumPaise: policy.premiumPaise,
  coverPaise: policy.motor?.idvPaise ?? policy.sumAssuredPaise,
  ncbPercent: policy.motor?.ncbPercent,
  bonusPaise: policy.health?.bonusPaise,
);

/// Whether a claim (not rejected) was made during the current term — at
/// renewal it costs the motor NCB.
bool claimedThisTerm(Policy policy, List<Claim> claims) {
  final end = renewalStartDate(policy);
  return claims.any(
    (claim) =>
        claim.policyId == policy.id &&
        claim.status != ClaimStatus.rejected &&
        !claim.date.isBefore(policy.startDate) &&
        claim.date.isBefore(end),
  );
}

/// The NCB the next term gets: one slab up, or 0 after a claim unless the
/// NCB protector add-on was taken. Null without own damage.
int? renewedNcb(MotorDetails motor, {required bool claimed}) {
  final ncb = motor.ncbPercent;
  if (ncb == null || !motor.parts.containsKey(MotorPart.ownDamage)) {
    return ncb;
  }
  return nextNcb(ncb, claimed: claimed, protected: hasNcbProtector(motor));
}

/// New expiry dates: parts that end with this term run one more year from
/// [newStart]; longer ones (e.g. a 3-year third-party) keep their date.
Map<MotorPart, MotorPartCover> renewedParts(
  MotorDetails motor,
  DateTime newStart,
) => {
  for (final MapEntry(key: part, value: cover) in motor.parts.entries)
    part: cover.expiry != null && cover.expiry!.isBefore(newStart)
        ? MotorPartCover(
            premiumPaise: cover.premiumPaise,
            expiry: expiryAfterYears(newStart, 1),
          )
        : cover,
};

/// What the agent confirms on the Renew screen.
class RenewalInput {
  const RenewalInput({
    required this.newStart,
    required this.policyNumber,
    required this.insurerId,
    required this.insurerName,
    required this.premiumPaise,
    this.coverPaise,
    this.bonusPaise,
    this.ncbPercent,
    this.parts,
  });

  final DateTime newStart;
  final String policyNumber;
  final String insurerId;
  final String insurerName;
  final int premiumPaise;

  /// Sum insured (health) or IDV (motor) for the new term.
  final int? coverPaise;
  final int? bonusPaise;
  final int? ncbPercent;
  final Map<MotorPart, MotorPartCover>? parts;
}

/// The policy after renewal: last term moved into the history, the new
/// term's details in place, and paid up to the new start (the renewal
/// premium is recorded at the same time).
Policy renewPolicy(Policy policy, RenewalInput input) {
  final health = policy.health;
  final motor = policy.motor;
  final switchedInsurer = input.insurerId != policy.insurerId;
  return policy.copyWith(
    history: [...policy.history, currentYear(policy)],
    startDate: input.newStart,
    policyNumber: input.policyNumber,
    insurerId: input.insurerId,
    insurerName: input.insurerName,
    premiumPaise: input.premiumPaise,
    sumAssuredPaise: health == null ? null : input.coverPaise,
    paidUpTo: input.newStart,
    // Waiting periods keep counting from the very first day of cover, and
    // a change of insurer is a port.
    health: health?.copyWith(
      bonusPaise: input.bonusPaise,
      coveredSince: health.coveredSince ?? policy.startDate,
      previousInsurer: switchedInsurer ? policy.insurerName : null,
    ),
    motor: motor?.copyWith(
      parts: input.parts ?? renewedParts(motor, input.newStart),
      idvPaise: input.coverPaise,
      ncbPercent: input.ncbPercent,
    ),
  );
}
