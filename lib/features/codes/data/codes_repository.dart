import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_providers.dart';
import '../domain/agency_code.dart';

abstract class CodesRepository {
  Stream<List<AgencyCode>> watchCodes();

  Future<void> save(AgencyCode code);

  Future<void> delete(String codeId);
}

/// Stores codes at /agents/{agentId}/codes/{codeId}.
class FirestoreCodesRepository implements CodesRepository {
  FirestoreCodesRepository(FirebaseFirestore firestore, String agentId)
    : _codes = firestore.collection('agents').doc(agentId).collection('codes');

  final CollectionReference<Map<String, dynamic>> _codes;

  @override
  Stream<List<AgencyCode>> watchCodes() {
    return _codes.snapshots().map(
      (snapshot) => [
        for (final doc in snapshot.docs) AgencyCode.fromMap(doc.id, doc.data()),
      ],
    );
  }

  @override
  Future<void> save(AgencyCode code) {
    final doc = code.id == null ? _codes.doc() : _codes.doc(code.id);
    return doc.set(code.toMap());
  }

  @override
  Future<void> delete(String codeId) => _codes.doc(codeId).delete();
}

final codesRepositoryProvider = FutureProvider<CodesRepository>((ref) async {
  final agentId = await ref.watch(agentIdProvider.future);
  return FirestoreCodesRepository(FirebaseFirestore.instance, agentId);
});

final codesProvider = StreamProvider<List<AgencyCode>>((ref) async* {
  final repository = await ref.watch(codesRepositoryProvider.future);
  yield* repository.watchCodes();
});
