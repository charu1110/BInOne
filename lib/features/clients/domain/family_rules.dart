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

/// How many families there are (heads with at least one member).
int familyCount(List<Client> all) =>
    {for (final c in all) ?c.familyHeadId}.length;

/// How another client can join a family: [free] (in no family), [move]
/// (a member of another family, moved on request) or [blocked] (the head of
/// another family — their members would be left without a head).
enum JoinKind { free, move, blocked }

class JoinOption {
  const JoinOption(this.client, this.kind, {this.currentHead});

  final Client client;
  final JoinKind kind;

  /// The head of the family they're in now (for [JoinKind.move]/blocked).
  final Client? currentHead;
}

/// Every other client, for "add to the family headed by [headId]": free
/// ones first, then members of other families, then heads of other
/// families (shown but not pickable); A–Z within each group. People
/// already in this family are left out.
List<JoinOption> familyJoinOptions(List<Client> all, String headId) {
  final options = <JoinOption>[
    for (final client in all)
      if (client.id != headId && client.familyHeadId != headId)
        switch (familyOf(client, all)) {
          null => JoinOption(client, JoinKind.free),
          final family when family.head.id == client.id => JoinOption(
            client,
            JoinKind.blocked,
            currentHead: client,
          ),
          final family => JoinOption(
            client,
            JoinKind.move,
            currentHead: family.head,
          ),
        },
  ];
  return options..sort((a, b) {
    final byKind = a.kind.index.compareTo(b.kind.index);
    return byKind != 0
        ? byKind
        : a.client.name.toLowerCase().compareTo(b.client.name.toLowerCase());
  });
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

/// Family members who could be [insured]'s nominee: everyone else in
/// their family (head first), or nobody if they aren't in one.
List<Client> familyNomineeChoices(Client insured, List<Client> all) => [
  for (final person in familyOf(insured, all)?.everyone ?? const <Client>[])
    if (person.id != insured.id) person,
];

const _children = {FamilyRelation.son, FamilyRelation.daughter};
const _parents = {FamilyRelation.father, FamilyRelation.mother};
const _siblings = {FamilyRelation.brother, FamilyRelation.sister};

/// [person]'s relation to [insured] (both in the same family), worked out
/// from how each is related to the head. Null when it can't be told for
/// sure (e.g. an in-law, or a gender that isn't recorded) — the agent then
/// picks it, so a nominee's relation is never guessed wrong.
FamilyRelation? relationToInsured(Client person, {required Client insured}) {
  FamilyRelation? byGender(FamilyRelation male, FamilyRelation female) =>
      switch (person.gender) {
        Gender.male => male,
        Gender.female => female,
        _ => null,
      };
  final insuredIsHead = insured.familyHeadId == null;
  final personIsHead = person.familyHeadId == null;
  // A relation to the head is a relation to the insured when that's them.
  if (insuredIsHead) return person.relation;

  final a = insured.relation;
  if (personIsHead) {
    if (a == FamilyRelation.spouse) return FamilyRelation.spouse;
    if (_children.contains(a)) {
      return byGender(FamilyRelation.father, FamilyRelation.mother);
    }
    if (_parents.contains(a)) {
      return byGender(FamilyRelation.son, FamilyRelation.daughter);
    }
    if (_siblings.contains(a)) {
      return byGender(FamilyRelation.brother, FamilyRelation.sister);
    }
    return null;
  }

  // Both are members: only the plain cases of one household.
  final b = person.relation;
  if (a == FamilyRelation.spouse && _children.contains(b)) return b;
  if (_children.contains(a) && b == FamilyRelation.spouse) {
    return byGender(FamilyRelation.father, FamilyRelation.mother);
  }
  if (_children.contains(a) && _children.contains(b)) {
    return byGender(FamilyRelation.brother, FamilyRelation.sister);
  }
  if (_parents.contains(a) && _parents.contains(b)) {
    return FamilyRelation.spouse;
  }
  if (_parents.contains(a) && _siblings.contains(b)) {
    return byGender(FamilyRelation.son, FamilyRelation.daughter);
  }
  if (_siblings.contains(a) && _parents.contains(b)) {
    return byGender(FamilyRelation.father, FamilyRelation.mother);
  }
  if (_siblings.contains(a) && _siblings.contains(b)) {
    return byGender(FamilyRelation.brother, FamilyRelation.sister);
  }
  return null;
}
