import 'agency_code.dart';

/// Code numbers are compared without spaces and case, because agents type
/// the same code as "abc 123", "ABC123" or " Abc123 ".
String normalizeCodeNumber(String input) {
  return input.replaceAll(RegExp(r'\s+'), '').toUpperCase();
}

/// Trims text and turns blank input into null, so optional fields aren't
/// saved as empty strings.
String? cleanOptional(String? input) {
  final trimmed = input?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

/// True if [existing] already has a code with the same company and number.
/// [editingId] is skipped so saving an unchanged code isn't a "duplicate".
bool isDuplicateCode({
  required List<AgencyCode> existing,
  required String insurerName,
  required String codeNumber,
  String? editingId,
}) {
  final company = insurerName.trim().toLowerCase();
  final number = normalizeCodeNumber(codeNumber);
  return existing.any(
    (code) =>
        code.id != editingId &&
        code.insurerName.trim().toLowerCase() == company &&
        normalizeCodeNumber(code.codeNumber) == number,
  );
}

/// Codes grouped by company name (A–Z), each group sorted by code number.
Map<String, List<AgencyCode>> groupCodesByCompany(List<AgencyCode> codes) {
  final sorted = [...codes]
    ..sort((a, b) {
      final byCompany = a.insurerName.toLowerCase().compareTo(
        b.insurerName.toLowerCase(),
      );
      return byCompany != 0 ? byCompany : a.codeNumber.compareTo(b.codeNumber);
    });

  final groups = <String, List<AgencyCode>>{};
  for (final code in sorted) {
    groups.putIfAbsent(code.insurerName, () => []).add(code);
  }
  return groups;
}
