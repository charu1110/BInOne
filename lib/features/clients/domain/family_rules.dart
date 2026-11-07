import 'client.dart';

// A family is not stored as its own document: members point to the head
// through `familyHeadId`. That keeps "one family per client" true by design
// and needs no extra reads.

class Family {
  const Family({required this.head, required this.members});

  final Client head;

  /// Everyone except the head, sorted A–Z.
  final List<Client> members;

  /// Head first, then members.
  List<Client> get everyone => [head, ...members];
}

/// The family [client] belongs to (as head or member), or null if none.
Family? familyOf(Client client, List<Client> all) {
  final headId = client.familyHeadId ?? client.id;
  final members = all.where((other) => other.familyHeadId == headId).toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  if (members.isEmpty) return null;

  final head = all.where((other) => other.id == headId).firstOrNull;
  if (head == null) return null;
  return Family(head: head, members: members);
}

/// Clients who could join the family headed by [headId]: anyone not already
/// in a family, other than the head.
List<Client> clientsFreeToJoin(List<Client> all, String headId) {
  return [
    for (final client in all)
      if (client.id != headId && familyOf(client, all) == null) client,
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}

/// The head id a new member added from [client]'s screen should join under:
/// the client's own head if they are a member, otherwise the client.
String headIdForNewMember(Client client) => client.familyHeadId ?? client.id!;

/// The updated clients to save when [newHead] takes over [family].
/// Relations are cleared because they described the link to the old head.
List<Client> makeHead(Family family, Client newHead) {
  return [
    for (final person in family.everyone)
      person.id == newHead.id
          ? person.withFamily(headId: null)
          : person.withFamily(headId: newHead.id),
  ];
}

/// A head with members can't be deleted, or the members would point to a
/// client that no longer exists.
bool canDeleteClient(Client client, List<Client> all) {
  return !all.any((other) => other.familyHeadId == client.id);
}
