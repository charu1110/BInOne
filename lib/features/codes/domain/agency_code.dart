/// How the agent is connected to the insurer through this code.
enum CodeType { agent, partner, posp, other }

/// Whose code it is: the agent's own, or a family member's that they manage.
enum CodeHolder { self, family }

/// A code the agent sells policies under, e.g. an LIC agency code or an
/// HDFC partner code. Policies will point to the code they were sold under.
class AgencyCode {
  const AgencyCode({
    this.id,
    required this.insurerId,
    required this.insurerName,
    required this.type,
    required this.codeNumber,
    this.holder = CodeHolder.self,
    this.holderName,
    this.holderRelation,
    this.shortName,
    this.note,
  });

  /// Null until saved.
  final String? id;
  final String insurerId;

  /// Stored alongside [insurerId] so renamed or "Other" companies still show
  /// the name the agent saw when adding the code.
  final String insurerName;
  final CodeType type;
  final String codeNumber;
  final CodeHolder holder;
  final String? holderName;
  final String? holderRelation;

  /// The agent's own name for the code, e.g. "LIC main" — shown first, so
  /// codes are told apart without remembering numbers.
  final String? shortName;
  final String? note;

  AgencyCode copyWith({String? id}) {
    return AgencyCode(
      id: id ?? this.id,
      insurerId: insurerId,
      insurerName: insurerName,
      type: type,
      codeNumber: codeNumber,
      holder: holder,
      holderName: holderName,
      holderRelation: holderRelation,
      shortName: shortName,
      note: note,
    );
  }

  /// Firestore document fields. Optional fields are left out when empty so
  /// documents stay small and match the security rules.
  Map<String, Object> toMap() {
    return {
      'insurerId': insurerId,
      'insurerName': insurerName,
      'type': type.name,
      'codeNumber': codeNumber,
      'holder': holder.name,
      if (holder == CodeHolder.family && holderName != null)
        'holderName': holderName!,
      if (holder == CodeHolder.family && holderRelation != null)
        'holderRelation': holderRelation!,
      'shortName': ?shortName,
      'note': ?note,
    };
  }

  factory AgencyCode.fromMap(String id, Map<String, dynamic> map) {
    return AgencyCode(
      id: id,
      insurerId: map['insurerId'] as String,
      insurerName: map['insurerName'] as String,
      type: CodeType.values.byName(map['type'] as String),
      codeNumber: map['codeNumber'] as String,
      holder: CodeHolder.values.byName(map['holder'] as String),
      holderName: map['holderName'] as String?,
      holderRelation: map['holderRelation'] as String?,
      shortName: map['shortName'] as String?,
      note: map['note'] as String?,
    );
  }
}
