import '../../../core/utils/dates.dart';

/// Cashless: the insurer pays the hospital/garage directly.
/// Reimbursement: the client pays and claims the money back.
enum ClaimSettlement { cashless, reimbursement }

enum ClaimStatus { filed, approved, settled, rejected }

/// A claim made on a policy — health, motor or life. Stored at
/// agents/{uid}/claims so open claims can be listed across policies.
class Claim {
  const Claim({
    this.id,
    required this.policyId,
    required this.clientId,
    required this.date,
    required this.status,
    this.settlement,
    this.claimFor,
    this.place,
    this.claimNumber,
    this.claimedPaise,
    this.settledPaise,
    this.note,
  });

  /// Null until saved.
  final String? id;
  final String policyId;
  final String clientId;

  /// When it happened (admission / accident / death).
  final DateTime date;
  final ClaimStatus status;
  final ClaimSettlement? settlement;

  /// Which member or vehicle, as shown to the agent.
  final String? claimFor;

  /// Hospital or garage.
  final String? place;
  final String? claimNumber;
  final int? claimedPaise;
  final int? settledPaise;
  final String? note;

  Claim copyWith({String? id}) => Claim(
    id: id ?? this.id,
    policyId: policyId,
    clientId: clientId,
    date: date,
    status: status,
    settlement: settlement,
    claimFor: claimFor,
    place: place,
    claimNumber: claimNumber,
    claimedPaise: claimedPaise,
    settledPaise: settledPaise,
    note: note,
  );

  Map<String, Object> toMap() => {
    'policyId': policyId,
    'clientId': clientId,
    'date': toIsoDate(date),
    'status': status.name,
    'settlement': ?settlement?.name,
    'claimFor': ?claimFor,
    'place': ?place,
    'claimNumber': ?claimNumber,
    'claimedPaise': ?claimedPaise,
    'settledPaise': ?settledPaise,
    'note': ?note,
  };

  factory Claim.fromMap(String id, Map<String, dynamic> map) {
    final settlement = map['settlement'] as String?;
    return Claim(
      id: id,
      policyId: map['policyId'] as String,
      clientId: map['clientId'] as String,
      date: parseIsoDate(map['date'] as String),
      status: ClaimStatus.values.byName(map['status'] as String),
      settlement: settlement == null
          ? null
          : ClaimSettlement.values.byName(settlement),
      claimFor: map['claimFor'] as String?,
      place: map['place'] as String?,
      claimNumber: map['claimNumber'] as String?,
      claimedPaise: map['claimedPaise'] as int?,
      settledPaise: map['settledPaise'] as int?,
      note: map['note'] as String?,
    );
  }
}
