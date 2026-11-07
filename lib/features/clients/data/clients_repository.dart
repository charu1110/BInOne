import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_providers.dart';
import '../domain/client.dart';

abstract class ClientsRepository {
  Stream<List<Client>> watchClients();

  /// Saves [client] and returns its id (a new one if it had none).
  Future<String> save(Client client);

  /// Saves several existing clients together, e.g. when a family's head
  /// changes — either all are saved or none.
  Future<void> saveAll(List<Client> clients);

  Future<void> delete(String clientId);
}

/// Stores clients at /agents/{agentId}/clients/{clientId}.
class FirestoreClientsRepository implements ClientsRepository {
  FirestoreClientsRepository(this._firestore, String agentId)
    : _clients = _firestore
          .collection('agents')
          .doc(agentId)
          .collection('clients');

  final FirebaseFirestore _firestore;
  final CollectionReference<Map<String, dynamic>> _clients;

  @override
  Stream<List<Client>> watchClients() {
    return _clients.snapshots().map(
      (snapshot) => [
        for (final doc in snapshot.docs)
          Client.fromMap(doc.id, {
            ...doc.data(),
            'consentAt': (doc.data()['consentAt'] as Timestamp).toDate(),
          }),
      ],
    );
  }

  @override
  Future<String> save(Client client) async {
    final doc = client.id == null ? _clients.doc() : _clients.doc(client.id);
    await doc.set(client.toMap());
    return doc.id;
  }

  @override
  Future<void> saveAll(List<Client> clients) {
    final batch = _firestore.batch();
    for (final client in clients) {
      batch.set(_clients.doc(client.id), client.toMap());
    }
    return batch.commit();
  }

  @override
  Future<void> delete(String clientId) => _clients.doc(clientId).delete();
}

final clientsRepositoryProvider = FutureProvider<ClientsRepository>((
  ref,
) async {
  final agentId = await ref.watch(agentIdProvider.future);
  return FirestoreClientsRepository(FirebaseFirestore.instance, agentId);
});

final clientsProvider = StreamProvider<List<Client>>((ref) async* {
  final repository = await ref.watch(clientsRepositoryProvider.future);
  yield* repository.watchClients();
});
