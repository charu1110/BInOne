import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';

/// Where a signed-in person stands: approved to use BInOne (invite-only for
/// now), an admin who approves others, and whether they've asked to join.
class AccessState {
  const AccessState({
    required this.approved,
    required this.isAdmin,
    required this.requested,
  });

  final bool approved;
  final bool isAdmin;
  final bool requested;
}

/// Someone waiting to be let in.
class AccessRequest {
  const AccessRequest({
    required this.uid,
    required this.inviteId,
    required this.requestedAt,
    this.name,
  });

  final String uid;

  /// Their verified email or phone number — what approving them adds.
  final String inviteId;
  final String? name;
  final DateTime requestedAt;
}

/// Invite-only access, kept apart from Firebase so tests can fake it. The
/// database rules enforce the same thing; this only shows the right screen.
abstract class AccessRepository {
  Stream<AccessState> watch(AuthSession session);

  Future<void> requestAccess(AuthSession session, {String? name});

  // For admins.
  Stream<List<AccessRequest>> watchRequests();
  Stream<List<String>> watchInvites();
  Future<void> approve(String inviteId, {String? requestUid});
  Future<void> decline(String requestUid);
  Future<void> removeInvite(String inviteId);
}

/// /invites/{email or phone}, /admins/{uid}, /accessRequests/{uid}.
class FirestoreAccessRepository implements AccessRepository {
  FirestoreAccessRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _invites =>
      _db.collection('invites');
  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('accessRequests');

  @override
  Stream<AccessState> watch(AuthSession session) {
    final inviteId = session.inviteId;
    var invited = false;
    var admin = false;
    var requested = false;
    final out = StreamController<AccessState>();
    final subs = <StreamSubscription<Object?>>[];
    final seen = <int>{};

    void emit(int source) {
      seen.add(source);
      // Wait for all three answers, so nobody is briefly shown "waiting".
      if (seen.length == 3) {
        out.add(
          AccessState(
            approved: invited || admin,
            isAdmin: admin,
            requested: requested,
          ),
        );
      }
    }

    out.onListen = () {
      subs
        ..add(
          _db.collection('admins').doc(session.uid).snapshots().listen((d) {
            admin = d.exists;
            emit(0);
          }, onError: (_) => emit(0)),
        )
        ..add(
          _requests.doc(session.uid).snapshots().listen((d) {
            requested = d.exists;
            emit(2);
          }, onError: (_) => emit(2)),
        );
      if (inviteId == null) {
        emit(1);
      } else {
        subs.add(
          _invites.doc(inviteId).snapshots().listen((d) {
            invited = d.exists;
            emit(1);
          }, onError: (_) => emit(1)),
        );
      }
    };
    out.onCancel = () async {
      for (final sub in subs) {
        await sub.cancel();
      }
    };
    return out.stream;
  }

  @override
  Future<void> requestAccess(AuthSession session, {String? name}) =>
      _requests.doc(session.uid).set({
        'inviteId': session.inviteId,
        'name': ?name,
        'requestedAt': FieldValue.serverTimestamp(),
      });

  @override
  Stream<List<AccessRequest>> watchRequests() => _requests
      .orderBy('requestedAt')
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            AccessRequest(
              uid: doc.id,
              inviteId: doc.data()['inviteId'] as String,
              name: doc.data()['name'] as String?,
              requestedAt:
                  (doc.data()['requestedAt'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
            ),
        ],
      );

  @override
  Stream<List<String>> watchInvites() => _invites.snapshots().map(
    (snapshot) => [for (final doc in snapshot.docs) doc.id]..sort(),
  );

  @override
  Future<void> approve(String inviteId, {String? requestUid}) async {
    final batch = _db.batch()
      ..set(_invites.doc(inviteId), {'addedAt': FieldValue.serverTimestamp()});
    if (requestUid != null) batch.delete(_requests.doc(requestUid));
    await batch.commit();
  }

  @override
  Future<void> decline(String requestUid) => _requests.doc(requestUid).delete();

  @override
  Future<void> removeInvite(String inviteId) => _invites.doc(inviteId).delete();
}

final accessRepositoryProvider = Provider<AccessRepository>(
  (ref) => FirestoreAccessRepository(FirebaseFirestore.instance),
);

/// The signed-in person's access; null while signed out.
final accessProvider = StreamProvider<AccessState?>((ref) {
  final session = ref.watch(sessionProvider).value;
  if (session == null || session.isAnonymous) return Stream.value(null);
  return ref.watch(accessRepositoryProvider).watch(session);
});

/// Requests waiting, for the admin's screen.
final accessRequestsProvider = StreamProvider<List<AccessRequest>>(
  (ref) => ref.watch(accessRepositoryProvider).watchRequests(),
);

/// Everyone approved, for the admin's screen.
final invitesProvider = StreamProvider<List<String>>(
  (ref) => ref.watch(accessRepositoryProvider).watchInvites(),
);

/// What an admin types to approve someone: an email (lower case) or an
/// Indian mobile as +91 and 10 digits. Null if it's neither.
String? normalizeInviteId(String input) {
  final text = input.trim().toLowerCase();
  if (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) return text;
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  final mobile = digits.length == 12 && digits.startsWith('91')
      ? digits.substring(2)
      : digits;
  return RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile) ? '+91$mobile' : null;
}
