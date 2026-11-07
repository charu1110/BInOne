import 'dart:async';

import 'package:binone/features/clients/data/clients_repository.dart';
import 'package:binone/features/clients/domain/client.dart';

/// In-memory stand-in for Firestore so widget tests run offline.
class FakeClientsRepository implements ClientsRepository {
  FakeClientsRepository([List<Client> initial = const []])
    : clients = [...initial];

  final List<Client> clients;
  final _changes = StreamController<List<Client>>.broadcast();
  int _nextId = 1;

  Client byName(String name) => clients.singleWhere((c) => c.name == name);

  @override
  Stream<List<Client>> watchClients() async* {
    yield List.of(clients);
    yield* _changes.stream;
  }

  @override
  Future<String> save(Client client) async {
    final saved = client.id == null
        ? client.copyWith(id: 'client-${_nextId++}')
        : client;
    _put(saved);
    _changes.add(List.of(clients));
    return saved.id!;
  }

  @override
  Future<void> saveAll(List<Client> changed) async {
    changed.forEach(_put);
    _changes.add(List.of(clients));
  }

  @override
  Future<void> delete(String clientId) async {
    clients.removeWhere((c) => c.id == clientId);
    _changes.add(List.of(clients));
  }

  void _put(Client client) {
    final index = clients.indexWhere((c) => c.id == client.id);
    index == -1 ? clients.add(client) : clients[index] = client;
  }
}
