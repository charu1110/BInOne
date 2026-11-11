import '../../../core/utils/dates.dart';

/// One past year (term) of a renewed policy, kept when the agent presses
/// Renew. Motor policies usually get a new number every year, so the
/// number and company are kept per year too.
class PolicyYear {
  const PolicyYear({
    required this.startDate,
    required this.endDate,
    required this.policyNumber,
    required this.insurerId,
    required this.insurerName,
    required this.premiumPaise,
    this.coverPaise,
    this.ncbPercent,
    this.bonusPaise,
  });

  final DateTime startDate;

  /// Last day of cover.
  final DateTime endDate;
  final String policyNumber;
  final String insurerId;
  final String insurerName;
  final int premiumPaise;

  /// Sum insured (health) or IDV (motor) that year.
  final int? coverPaise;
  final int? ncbPercent;
  final int? bonusPaise;

  Map<String, Object> toMap() => {
    'startDate': toIsoDate(startDate),
    'endDate': toIsoDate(endDate),
    'policyNumber': policyNumber,
    'insurerId': insurerId,
    'insurerName': insurerName,
    'premiumPaise': premiumPaise,
    'coverPaise': ?coverPaise,
    'ncbPercent': ?ncbPercent,
    'bonusPaise': ?bonusPaise,
  };

  factory PolicyYear.fromMap(Map<String, dynamic> map) => PolicyYear(
    startDate: parseIsoDate(map['startDate'] as String),
    endDate: parseIsoDate(map['endDate'] as String),
    policyNumber: map['policyNumber'] as String,
    insurerId: map['insurerId'] as String,
    insurerName: map['insurerName'] as String,
    premiumPaise: map['premiumPaise'] as int,
    coverPaise: map['coverPaise'] as int?,
    ncbPercent: map['ncbPercent'] as int?,
    bonusPaise: map['bonusPaise'] as int?,
  );
}
