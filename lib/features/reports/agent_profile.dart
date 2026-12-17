import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';

/// How the agent appears on reports: their name and, optionally, their firm
/// or agency name. Both optional — reports then just say "BInOne".
class AgentProfile {
  const AgentProfile({this.name, this.firm});

  final String? name;
  final String? firm;

  bool get isEmpty => name == null && firm == null;

  Map<String, Object> toMap() => {'name': ?name, 'firm': ?firm};

  factory AgentProfile.fromMap(Map<String, dynamic>? map) => AgentProfile(
    name: map?['name'] as String?,
    firm: map?['firm'] as String?,
  );
}

abstract class ProfileRepository {
  Stream<AgentProfile> watchProfile();

  Future<void> save(AgentProfile profile);
}

/// One document: /agents/{agentId}/profile/main.
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(FirebaseFirestore firestore, String agentId)
    : _doc = firestore
          .collection('agents')
          .doc(agentId)
          .collection('profile')
          .doc('main');

  final DocumentReference<Map<String, dynamic>> _doc;

  @override
  Stream<AgentProfile> watchProfile() =>
      _doc.snapshots().map((snapshot) => AgentProfile.fromMap(snapshot.data()));

  @override
  Future<void> save(AgentProfile profile) => _doc.set(profile.toMap());
}

final profileRepositoryProvider = FutureProvider<ProfileRepository>((
  ref,
) async {
  final agentId = await ref.watch(agentIdProvider.future);
  return FirestoreProfileRepository(FirebaseFirestore.instance, agentId);
});

final profileProvider = StreamProvider<AgentProfile>((ref) async* {
  final repository = await ref.watch(profileRepositoryProvider.future);
  yield* repository.watchProfile();
});
