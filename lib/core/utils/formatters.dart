import 'package:intl/intl.dart';

final _indianGrouping = NumberFormat.decimalPattern('en_IN');
final _dateFormat = DateFormat('dd-MM-yyyy');

// India has no daylight saving, so a fixed offset is always correct.
const _istOffset = Duration(hours: 5, minutes: 30);

/// Formats an amount stored in paise as rupees with Indian digit grouping,
/// e.g. 10000000 → "₹1,00,000" and 123456789 → "₹12,34,567.89".
///
/// Works on whole paise (no floating point) so amounts are never rounded.
String formatRupees(int paise) {
  final sign = paise < 0 ? '-' : '';
  final absolutePaise = paise.abs();
  final rupees = _indianGrouping.format(absolutePaise ~/ 100);
  final remainder = absolutePaise % 100;
  final decimals = remainder == 0
      ? ''
      : '.${remainder.toString().padLeft(2, '0')}';
  return '$sign₹$rupees$decimals';
}

/// "+919876543210" → "+91 98765 43210", the way Indian numbers are read out.
String formatMobile(String mobile) {
  if (!mobile.startsWith('+91') || mobile.length != 13) return mobile;
  return '+91 ${mobile.substring(3, 8)} ${mobile.substring(8)}';
}

/// Formats a moment as an Indian calendar date (DD-MM-YYYY) in IST,
/// whatever time zone the device or the stored value is in.
String formatDate(DateTime moment) {
  return _dateFormat.format(moment.toUtc().add(_istOffset));
}
