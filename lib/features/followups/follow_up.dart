import '../../core/utils/dates.dart';

/// Someone to call back on a date: an existing client, or a prospect who
/// isn't a client yet (name + mobile). Stored at agents/{uid}/followUps.
class FollowUp {
  const FollowUp({
    this.id,
    required this.date,
    required this.note,
    this.clientId,
    this.name,
    this.mobile,
    this.done = false,
  });

  /// Null until saved.
  final String? id;
  final DateTime date;

  /// What it's about, e.g. "Term plan quote".
  final String note;

  /// Set for a client; otherwise [name] and [mobile] describe a prospect.
  final String? clientId;
  final String? name;
  final String? mobile;
  final bool done;

  bool get isProspect => clientId == null;

  FollowUp copyWith({String? id, bool? done, DateTime? date}) => FollowUp(
    id: id ?? this.id,
    date: date ?? this.date,
    note: note,
    clientId: clientId,
    name: name,
    mobile: mobile,
    done: done ?? this.done,
  );

  Map<String, Object> toMap() => {
    'date': toIsoDate(date),
    'note': note,
    'clientId': ?clientId,
    'name': ?name,
    'mobile': ?mobile,
    'done': done,
  };

  factory FollowUp.fromMap(String id, Map<String, dynamic> map) => FollowUp(
    id: id,
    date: parseIsoDate(map['date'] as String),
    note: map['note'] as String,
    clientId: map['clientId'] as String?,
    name: map['name'] as String?,
    mobile: map['mobile'] as String?,
    done: (map['done'] as bool?) ?? false,
  );
}

/// Open follow-ups up to [days] ahead (overdue ones included), oldest
/// first — the Home card's list.
List<FollowUp> openFollowUps(
  List<FollowUp> all,
  DateTime today, {
  int days = 7,
}) {
  final until = today.add(Duration(days: days));
  return [
    for (final f in all)
      if (!f.done && !f.date.isAfter(until)) f,
  ]..sort((a, b) => a.date.compareTo(b.date));
}
