import 'package:intl/intl.dart';

// Calendar dates (birthdays, policy start dates) have no time of day, so they
// are kept as UTC midnight and stored as "YYYY-MM-DD". Storing them as a
// moment in time would shift the day for users in other time zones.

final _isoDate = DateFormat('yyyy-MM-dd');
final _indianDate = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$');

/// "YYYY-MM-DD", the storage format for calendar dates.
String toIsoDate(DateTime date) => _isoDate.format(date);

/// Reads a stored "YYYY-MM-DD" date as UTC midnight.
DateTime parseIsoDate(String value) {
  final parts = value.split('-').map(int.parse).toList();
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

/// Reads a date typed as "DD-MM-YYYY". Returns null for impossible dates
/// such as 31-02-2020 (DateTime would silently roll those into March).
DateTime? parseIndianDate(String input) {
  final match = _indianDate.firstMatch(input.trim());
  if (match == null) return null;

  final day = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final year = int.parse(match.group(3)!);
  final date = DateTime.utc(year, month, day);
  final isReal = date.year == year && date.month == month && date.day == day;
  return isReal ? date : null;
}

/// Today's calendar date in India, as UTC midnight.
DateTime todayInIndia([DateTime? now]) {
  final ist = (now ?? DateTime.now()).toUtc().add(
    const Duration(hours: 5, minutes: 30),
  );
  return DateTime.utc(ist.year, ist.month, ist.day);
}

/// The hour of the day (0–23) in India.
int hourInIndia([DateTime? now]) => (now ?? DateTime.now())
    .toUtc()
    .add(const Duration(hours: 5, minutes: 30))
    .hour;

/// Completed years between [birthDate] and [today].
int ageOn(DateTime birthDate, DateTime today) {
  var age = today.year - birthDate.year;
  final hadBirthdayThisYear =
      today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  if (!hadBirthdayThisYear) age--;
  return age;
}
