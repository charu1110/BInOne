import '../../../core/utils/dates.dart';
import 'client.dart';

final _nonDigits = RegExp(r'\D');
final _panPattern = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
final _aadhaarPattern = RegExp(r'^[2-9][0-9]{11}$');
final _pinCodePattern = RegExp(r'^[1-9][0-9]{5}$');
final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Oldest age accepted for a date of birth; anything older is a typo.
const maxClientAge = 120;

/// Turns what the agent typed ("98765 43210", "+91-9876543210",
/// "09876543210") into "+919876543210". Returns null if it isn't a valid
/// Indian mobile number (10 digits starting with 6–9).
String? normalizeMobile(String input) {
  var digits = input.replaceAll(_nonDigits, '');
  if (digits.length == 12 && digits.startsWith('91')) {
    digits = digits.substring(2);
  } else if (digits.length == 11 && digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  final isValid = digits.length == 10 && '6789'.contains(digits[0]);
  return isValid ? '+91$digits' : null;
}

/// Upper-cased PAN without spaces, or null if it isn't shaped like a PAN
/// (5 letters, 4 digits, 1 letter).
String? normalizePan(String input) {
  final pan = input.replaceAll(RegExp(r'\s'), '').toUpperCase();
  return _panPattern.hasMatch(pan) ? pan : null;
}

/// 12-digit Aadhaar number without spaces, or null if invalid. Aadhaar
/// numbers never start with 0 or 1.
String? normalizeAadhaar(String input) {
  final digits = input.replaceAll(_nonDigits, '');
  return _aadhaarPattern.hasMatch(digits) ? digits : null;
}

bool isValidPinCode(String input) => _pinCodePattern.hasMatch(input.trim());

bool isValidEmail(String input) => _emailPattern.hasMatch(input.trim());

/// A birth date can't be in the future or more than [maxClientAge] years ago.
bool isValidDateOfBirth(DateTime date, DateTime today) {
  return !date.isAfter(today) && ageOn(date, today) <= maxClientAge;
}

/// "XXXXXX234F": only the last 4 characters stay visible.
String maskPan(String pan) => 'XXXXXX${pan.substring(pan.length - 4)}';

/// "XXXX-XXXX-1234": only the last 4 digits stay visible.
String maskAadhaar(String aadhaar) =>
    'XXXX-XXXX-${aadhaar.substring(aadhaar.length - 4)}';

/// Clients matching [query] (part of the name, or 3+ digits of the mobile)
/// and, if given, under [codeId] — sorted A–Z by name.
List<Client> searchClients(
  List<Client> clients, {
  String query = '',
  String? codeId,
}) {
  final text = query.trim().toLowerCase();
  final digits = text.replaceAll(_nonDigits, '');

  bool matchesQuery(Client client) {
    if (text.isEmpty) return true;
    if (client.name.toLowerCase().contains(text)) return true;
    return digits.length >= 3 && client.mobile.contains(digits);
  }

  return [
    for (final client in clients)
      if ((codeId == null || client.codeIds.contains(codeId)) &&
          matchesQuery(client))
        client,
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}

/// How many clients are under the code with [codeId].
int countClientsUsingCode(List<Client> clients, String codeId) {
  return clients.where((client) => client.codeIds.contains(codeId)).length;
}
