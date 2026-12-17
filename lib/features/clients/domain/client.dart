import '../../../core/utils/dates.dart';

/// How a family member is related to the head of their family.
enum FamilyRelation {
  spouse,
  son,
  daughter,
  father,
  mother,
  brother,
  sister,
  daughterInLaw,
  sonInLaw,
  grandson,
  granddaughter,
  other,
}

enum Gender { male, female, other }

/// A person the agent serves. They may belong to one family (a head plus
/// members). Which codes they are under comes from their policies.
class Client {
  const Client({
    this.id,
    required this.name,
    required this.mobile,
    required this.dateOfBirth,
    required this.consentAt,
    this.gender,
    this.clientClass,
    this.remarks,
    this.fatherName,
    this.motherName,
    this.spouseName,
    this.weddingAnniversary,
    this.email,
    this.address,
    this.city,
    this.pinCode,
    this.occupation,
    this.annualIncomePaise,
    this.pan,
    this.aadhaar,
    this.familyHeadId,
    this.relation,
  });

  /// Null until saved.
  final String? id;
  final String name;

  /// Always "+91" followed by 10 digits.
  final String mobile;

  /// Calendar date as UTC midnight.
  final DateTime dateOfBirth;

  /// When the client agreed to their details being stored (DPDP Act).
  final DateTime consentAt;

  /// Required by the form; null only on clients saved before it existed.
  final Gender? gender;

  /// Id from `clientClasses` (Super, A, B, C), or null if not ranked.
  final String? clientClass;

  /// The agent's private briefing about this client. Agent-only: must never
  /// be shown to customers.
  final String? remarks;

  final String? fatherName;
  final String? motherName;
  final String? spouseName;

  /// The day they married, for a greeting on the anniversary. Optional.
  final DateTime? weddingAnniversary;
  final String? email;
  final String? address;
  final String? city;
  final String? pinCode;
  final String? occupation;
  final int? annualIncomePaise;
  final String? pan;
  final String? aadhaar;

  /// Set on family members (not on the head): the head's client id.
  final String? familyHeadId;

  /// Relation to the head of the family; only set on members.
  final FamilyRelation? relation;

  Client copyWith({String? id}) =>
      _copy(id: id ?? this.id, familyHeadId: familyHeadId, relation: relation);

  /// Joins the family headed by [headId], or leaves it when [headId] is null.
  Client withFamily({String? headId, FamilyRelation? relation}) => _copy(
    id: id,
    familyHeadId: headId,
    relation: headId == null ? null : relation,
  );

  Client _copy({
    required String? id,
    required String? familyHeadId,
    required FamilyRelation? relation,
  }) {
    return Client(
      id: id,
      name: name,
      mobile: mobile,
      dateOfBirth: dateOfBirth,
      consentAt: consentAt,
      gender: gender,
      clientClass: clientClass,
      remarks: remarks,
      fatherName: fatherName,
      motherName: motherName,
      spouseName: spouseName,
      weddingAnniversary: weddingAnniversary,
      email: email,
      address: address,
      city: city,
      pinCode: pinCode,
      occupation: occupation,
      annualIncomePaise: annualIncomePaise,
      pan: pan,
      aadhaar: aadhaar,
      familyHeadId: familyHeadId,
      relation: relation,
    );
  }

  /// Firestore document fields. Optional fields are left out when empty so
  /// documents stay small and match the security rules.
  Map<String, Object> toMap() {
    return {
      'name': name,
      'mobile': mobile,
      'dateOfBirth': toIsoDate(dateOfBirth),
      'consentAt': consentAt,
      'gender': ?gender?.name,
      'clientClass': ?clientClass,
      'remarks': ?remarks,
      'fatherName': ?fatherName,
      'motherName': ?motherName,
      'spouseName': ?spouseName,
      if (weddingAnniversary != null)
        'weddingAnniversary': toIsoDate(weddingAnniversary!),
      'email': ?email,
      'address': ?address,
      'city': ?city,
      'pinCode': ?pinCode,
      'occupation': ?occupation,
      'annualIncomePaise': ?annualIncomePaise,
      'pan': ?pan,
      'aadhaar': ?aadhaar,
      'familyHeadId': ?familyHeadId,
      'relation': ?relation?.name,
    };
  }

  /// [map] must hold `consentAt` as a [DateTime] (the repository converts
  /// Firestore's Timestamp), keeping this class free of Firebase types.
  factory Client.fromMap(String id, Map<String, dynamic> map) {
    final gender = map['gender'] as String?;
    final relation = map['relation'] as String?;
    final wedding = map['weddingAnniversary'] as String?;
    return Client(
      id: id,
      name: map['name'] as String,
      mobile: map['mobile'] as String,
      dateOfBirth: parseIsoDate(map['dateOfBirth'] as String),
      consentAt: map['consentAt'] as DateTime,
      gender: gender == null ? null : Gender.values.byName(gender),
      clientClass: map['clientClass'] as String?,
      remarks: map['remarks'] as String?,
      fatherName: map['fatherName'] as String?,
      motherName: map['motherName'] as String?,
      spouseName: map['spouseName'] as String?,
      weddingAnniversary: wedding == null ? null : parseIsoDate(wedding),
      email: map['email'] as String?,
      address: map['address'] as String?,
      city: map['city'] as String?,
      pinCode: map['pinCode'] as String?,
      occupation: map['occupation'] as String?,
      annualIncomePaise: map['annualIncomePaise'] as int?,
      pan: map['pan'] as String?,
      aadhaar: map['aadhaar'] as String?,
      familyHeadId: map['familyHeadId'] as String?,
      relation: relation == null
          ? null
          : FamilyRelation.values.byName(relation),
    );
  }
}
