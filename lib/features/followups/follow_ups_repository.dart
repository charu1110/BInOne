import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';
import 'follow_up.dart';

abstract class FollowUpsRepository {
  Stream<List<FollowUp>> watchFollowUps();

  Future<void> save(FollowUp followUp);

  Future<void> delete(String followUpId);
}

/// Stores follow-ups at /agents/{agentId}/followUps/{followUpId}.
class FirestoreFollowUpsRepository implements FollowUpsRepository {
  FirestoreFollowUpsRepository(FirebaseFirestore firestore, String agentId)
    : _followUps = firestore
          .collection('agents')
          .doc(agentId)
          .collection('followUps');

  final CollectionReference<Map<String, dynamic>> _followUps;

  @override
  Stream<List<FollowUp>> watchFollowUps() => _followUps.snapshots().map(
    (snapshot) => [
      for (final doc in snapshot.docs) FollowUp.fromMap(doc.id, doc.data()),
    ],
  );

  @override
  Future<void> save(FollowUp followUp) {
    final doc = followUp.id == null
        ? _followUps.doc()
        : _followUps.doc(followUp.id);
    return doc.set(followUp.toMap());
  }

  @override
  Future<void> delete(String followUpId) => _followUps.doc(followUpId).delete();
}

final followUpsRepositoryProvider = FutureProvider<FollowUpsRepository>((
  ref,
) async {
  final agentId = await ref.watch(agentIdProvider.future);
  return FirestoreFollowUpsRepository(FirebaseFirestore.instance, agentId);
});

final followUpsProvider = StreamProvider<List<FollowUp>>((ref) async* {
  final repository = await ref.watch(followUpsRepositoryProvider.future);
  yield* repository.watchFollowUps();
});
