/// A ranking the agent gives a client, e.g. "Super" for their best clients.
class ClientClass {
  const ClientClass({required this.id, required this.name});

  /// Stored on the client. Keep in sync with `isValidClient` in
  /// firestore.rules when adding or removing classes.
  final String id;
  final String name;
}

/// Highest first.
const clientClasses = [
  ClientClass(id: 'super', name: 'Super'),
  ClientClass(id: 'a', name: 'A'),
  ClientClass(id: 'b', name: 'B'),
  ClientClass(id: 'c', name: 'C'),
];

ClientClass? clientClassById(String? id) =>
    clientClasses.where((c) => c.id == id).firstOrNull;
