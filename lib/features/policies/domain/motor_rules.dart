import 'motor_add_ons.dart';
import 'motor_details.dart';
import 'policy.dart';
import 'policy_rules.dart';

// Motor insurance rules. Sources: IRDAI motor master circular (2024), the
// four-part structure from 15 Dec 2026, and the standard NCB slabs.

/// No-claim bonus steps for 0, 1, 2, 3, 4 and 5+ claim-free years.
const ncbSlabs = [0, 20, 25, 35, 45, 50];

/// After the own-damage cover expires, NCB can still be carried into a new
/// policy for this many days; later it's lost.
const ncbKeepDays = 90;

/// Owner-driver accident cover isn't needed if the owner has a personal
/// accident policy of at least this much (₹15 lakh).
const ownerPaExemptAbovePaise = 150000000;

/// Usual lengths of a part, offered as one-tap expiry choices: 1 year, or
/// 3 / 5 years of third-party cover on a new car / two-wheeler.
const partYearChoices = [1, 3, 5];

final _statePlate = RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{0,3}[0-9]{1,4}$');
final _bharatPlate = RegExp(r'^[0-9]{2}BH[0-9]{4}[A-Z]{1,2}$');

/// Upper case without spaces, dots or dashes: "pb 10-ab 1234" → "PB10AB1234".
String normalizeRegistration(String input) =>
    input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// Accepts state plates (incl. older ones with shorter parts) and Bharat
/// (BH) series plates. Deliberately loose: a real number must never be
/// refused.
bool isValidRegistration(String normalized) =>
    _statePlate.hasMatch(normalized) || _bharatPlate.hasMatch(normalized);

/// Shows a plate with spaces: "PB10AB1234" → "PB 10 AB 1234",
/// "22BH1234AA" → "22 BH 1234 AA".
String formatRegistration(String normalized) {
  final bharat = RegExp(r'^([0-9]{2})(BH)([0-9]{4})([A-Z]{1,2})$');
  final state = RegExp(r'^([A-Z]{2})([0-9]{1,2})([A-Z]{0,3})([0-9]{1,4})$');
  final match = bharat.firstMatch(normalized) ?? state.firstMatch(normalized);
  if (match == null) return normalized;
  return [for (var i = 1; i <= match.groupCount; i++) match.group(i)!]
      .where((part) => part.isNotEmpty)
      .join(' ');
}

/// Next year's NCB: one slab up after a claim-free year, back to 0 after a
/// claim — unless the NCB protector add-on keeps it.
int nextNcb(int current, {bool claimed = false, bool protected = false}) {
  if (claimed) return protected ? current : 0;
  final index = ncbSlabs.indexOf(current);
  if (index < 0) return current;
  return ncbSlabs[(index + 1).clamp(0, ncbSlabs.length - 1)];
}

/// The last day a renewal can still keep the NCB.
DateTime ncbLastDay(DateTime ownDamageExpiry) =>
    ownDamageExpiry.add(const Duration(days: ncbKeepDays));

/// Expiry for a part that runs [years] from [start]: the day before the
/// same date [years] later (cover from 1 Apr 2026 ends 31 Mar 2027).
DateTime expiryAfterYears(DateTime start, int years) =>
    addYears(start, years).subtract(const Duration(days: 1));

/// The first renewal: the earliest expiry of the parts, or null when none
/// is known.
DateTime? firstMotorRenewal(MotorDetails motor) {
  final expiries = [for (final cover in motor.parts.values) ?cover.expiry]
    ..sort();
  return expiries.firstOrNull;
}

/// The parts' premiums added up, when at least one is known.
int? partsPremiumPaise(MotorDetails motor) {
  final premiums = [
    for (final cover in motor.parts.values) ?cover.premiumPaise,
  ];
  return premiums.isEmpty ? null : premiums.fold<int>(0, (a, b) => a + b);
}

/// Owner-driver accident cover is compulsory unless the owner is exempt.
bool isMissingOwnerPa(MotorDetails motor) =>
    !motor.parts.containsKey(MotorPart.ownerDriverPa) && !motor.ownerPaExempt;

bool hasNcbProtector(MotorDetails motor) =>
    motor.addOnIds.contains(ncbProtectorAddOnId);

/// For search and lists: the plate of a motor policy, if any.
String? registrationOf(Policy policy) => policy.motor?.registrationNumber;
