import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/codes/domain/agency_code.dart';
import 'package:binone/features/policies/domain/health_details.dart';
import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:binone/features/policies/domain/policy.dart';

// Made-up data only — never real people's details in tests.

const licCode = AgencyCode(
  id: 'code-lic',
  insurerId: 'lic',
  insurerName: 'LIC',
  type: CodeType.agent,
  codeNumber: 'TEST123',
);

const hdfcCode = AgencyCode(
  id: 'code-hdfc',
  insurerId: 'hdfc-life',
  insurerName: 'HDFC Life',
  type: CodeType.partner,
  codeNumber: 'P999',
);

Client sampleClient(
  String id,
  String name, {
  String mobile = '+919876543210',
  String? familyHeadId,
  FamilyRelation? relation,
  String? pan,
  String? aadhaar,
  String? clientClass,
  String? remarks,
  Gender? gender = Gender.male,
}) {
  return Client(
    id: id,
    name: name,
    mobile: mobile,
    dateOfBirth: DateTime.utc(1980, 8, 15),
    consentAt: DateTime.utc(2026, 11, 1),
    gender: gender,
    clientClass: clientClass,
    remarks: remarks,
    familyHeadId: familyHeadId,
    relation: relation,
    pan: pan,
    aadhaar: aadhaar,
  );
}

Policy samplePolicy({
  String? id = 'p1',
  String clientId = 'c1',
  String policyNumber = '123456789',
  String insurerName = 'LIC',
  PolicyType type = PolicyType.life,
  PolicyStatus status = PolicyStatus.inForce,
  DateTime? startDate,
  PremiumPayType payType = PremiumPayType.regular,
  PaymentMode? paymentMode = PaymentMode.yearly,
  int? premiumPayingTermYears,
  int? policyTermYears = 20,
  int? sumAssuredPaise,
  int? maturityGuaranteedPaise,
  String? kindId = 'savings',
  InsuredPerson? insured,
  List<Nominee> nominees = const [],
  List<Rider> riders = const [],
  List<SurvivalBenefit> survivalBenefits = const [],
  DateTime? paidUpTo,
  PolicySource source = const PolicySource.myCode('code-lic'),
  HealthDetails? health,
  MotorDetails? motor,
}) {
  return Policy(
    id: id,
    clientId: clientId,
    insurerId: insurerName.toLowerCase(),
    insurerName: insurerName,
    policyNumber: policyNumber,
    type: type,
    status: status,
    startDate: startDate ?? DateTime.utc(2020, 4, 1),
    premiumPaise: 2500000,
    payType: payType,
    paymentMode: paymentMode,
    premiumPayingTermYears: premiumPayingTermYears,
    policyTermYears: policyTermYears,
    sumAssuredPaise: sumAssuredPaise,
    maturityGuaranteedPaise: maturityGuaranteedPaise,
    kindId: kindId,
    kindName: kindId == null ? null : 'Plan kind $kindId',
    insured: insured,
    nominees: nominees,
    riders: riders,
    survivalBenefits: survivalBenefits,
    source: source,
    paidUpTo: paidUpTo,
    health: health,
    motor: motor,
  );
}
