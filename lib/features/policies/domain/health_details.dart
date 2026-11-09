import '../../../core/utils/dates.dart';
import 'policy.dart';

/// One person covered by a health policy: a client, or someone typed in who
/// isn't a client (e.g. an elderly parent).
class HealthMember {
  const HealthMember({
    required this.person,
    this.sumInsuredPaise,
    this.conditions,
  });

  final InsuredPerson person;

  /// Only for plans where each member has their own cover; floaters share
  /// the policy's sum insured.
  final int? sumInsuredPaise;

  /// Pre-existing illnesses declared to the insurer, e.g. "Diabetes, BP".
  /// Health data: agent-only, never logged.
  final String? conditions;

  Map<String, Object> toMap() => {
    ...person.toMap(),
    'sumInsuredPaise': ?sumInsuredPaise,
    'conditions': ?conditions,
  };

  factory HealthMember.fromMap(Map<String, dynamic> map) => HealthMember(
    person: InsuredPerson.fromMap(map),
    sumInsuredPaise: map['sumInsuredPaise'] as int?,
    conditions: map['conditions'] as String?,
  );
}

/// What only health policies have. Stored as the policy's `health` map so
/// each type's details stay in one place.
class HealthDetails {
  const HealthDetails({
    this.members = const [],
    this.periodYears = 1,
    this.bonusPaise,
    this.coveredSince,
    this.previousInsurer,
    this.initialWaitingDays,
    this.preExistingWaitingMonths,
    this.specificWaitingMonths,
    this.coPayPercent,
    this.roomRentLimit,
    this.deductiblePaise,
  });

  /// Everyone covered. Empty means only the proposer.
  final List<HealthMember> members;

  /// 1, 2 or 3 — multi-year plans are renewed once per period.
  final int periodYears;

  /// No-claim / cumulative bonus earned on top of the sum insured.
  final int? bonusPaise;

  /// First day of continuous health cover, kept when the policy is ported
  /// from another insurer. Waiting periods count from here.
  final DateTime? coveredSince;
  final String? previousInsurer;

  /// From the policy wording; the form pre-fills the usual values.
  final int? initialWaitingDays;
  final int? preExistingWaitingMonths;
  final int? specificWaitingMonths;

  final int? coPayPercent;

  /// As written in the policy, e.g. "1% of sum insured per day".
  final String? roomRentLimit;

  /// Top-up / super top-up: claims start paying above this amount.
  final int? deductiblePaise;

  Map<String, Object> toMap() => {
    if (members.isNotEmpty) 'members': [for (final m in members) m.toMap()],
    'periodYears': periodYears,
    'bonusPaise': ?bonusPaise,
    if (coveredSince != null) 'coveredSince': toIsoDate(coveredSince!),
    'previousInsurer': ?previousInsurer,
    'initialWaitingDays': ?initialWaitingDays,
    'preExistingWaitingMonths': ?preExistingWaitingMonths,
    'specificWaitingMonths': ?specificWaitingMonths,
    'coPayPercent': ?coPayPercent,
    'roomRentLimit': ?roomRentLimit,
    'deductiblePaise': ?deductiblePaise,
  };

  factory HealthDetails.fromMap(Map<String, dynamic> map) {
    final coveredSince = map['coveredSince'] as String?;
    return HealthDetails(
      members: [
        for (final item in (map['members'] as List?) ?? const [])
          HealthMember.fromMap(Map<String, dynamic>.from(item as Map)),
      ],
      periodYears: (map['periodYears'] as int?) ?? 1,
      bonusPaise: map['bonusPaise'] as int?,
      coveredSince: coveredSince == null ? null : parseIsoDate(coveredSince),
      previousInsurer: map['previousInsurer'] as String?,
      initialWaitingDays: map['initialWaitingDays'] as int?,
      preExistingWaitingMonths: map['preExistingWaitingMonths'] as int?,
      specificWaitingMonths: map['specificWaitingMonths'] as int?,
      coPayPercent: map['coPayPercent'] as int?,
      roomRentLimit: map['roomRentLimit'] as String?,
      deductiblePaise: map['deductiblePaise'] as int?,
    );
  }
}
