import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/codes/domain/agency_code.dart';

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
  List<String> codeIds = const ['code-lic'],
  String? familyHeadId,
  FamilyRelation? relation,
  String? pan,
  String? aadhaar,
}) {
  return Client(
    id: id,
    name: name,
    mobile: mobile,
    dateOfBirth: DateTime.utc(1980, 8, 15),
    codeIds: codeIds,
    consentAt: DateTime.utc(2026, 11, 1),
    familyHeadId: familyHeadId,
    relation: relation,
    pan: pan,
    aadhaar: aadhaar,
  );
}
