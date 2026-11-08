import 'policy.dart';

// Days after a due date during which the policy stays active and the
// premium can still be paid. IRDAI's usual rule, confirmed with the owner
// 2026-11-08. Change here if an insurer's product differs.
const graceDaysStandard = 30;
const graceDaysMonthly = 15;

/// Motor policies have no grace period: unpaid on the renewal date means
/// the cover has stopped.
const graceDaysMotor = 0;

int graceDays(Policy policy) {
  if (policy.type == PolicyType.motor) return graceDaysMotor;
  if (policy.paymentMode == PaymentMode.monthly) return graceDaysMonthly;
  return graceDaysStandard;
}
