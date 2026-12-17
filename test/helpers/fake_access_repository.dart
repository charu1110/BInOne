import 'dart:async';

import 'package:binone/core/auth/auth_providers.dart';
import 'package:binone/features/access/access_repository.dart';

/// In-memory invite-only access. Approved (not admin) unless told otherwise.
class FakeAccessRepository implements AccessRepository {
  FakeAccessRepository({this.approved = true, this.isAdmin = false});

  bool approved;
  bool isAdmin;
  final requests = <AccessRequest>[];
  final invites = <String>{};
  final _changes = StreamController<void>.broadcast();

  void _changed() => _changes.add(null);

  AccessState _state(AuthSession session) => AccessState(
    approved: approved || isAdmin || invites.contains(session.inviteId),
    isAdmin: isAdmin,
    requested: requests.any((r) => r.uid == session.uid),
  );

  @override
  Stream<AccessState> watch(AuthSession session) async* {
    yield _state(session);
    await for (final _ in _changes.stream) {
      yield _state(session);
    }
  }

  @override
  Future<void> requestAccess(AuthSession session, {String? name}) async {
    requests.add(
      AccessRequest(
        uid: session.uid,
        inviteId: session.inviteId!,
        name: name,
        requestedAt: DateTime.utc(2026, 11, 13),
      ),
    );
    _changed();
  }

  /// What the owner does in their own app: let someone in.
  void approveNow(String inviteId) {
    invites.add(inviteId);
    _changed();
  }

  @override
  Stream<List<AccessRequest>> watchRequests() async* {
    yield List.of(requests);
    await for (final _ in _changes.stream) {
      yield List.of(requests);
    }
  }

  @override
  Stream<List<String>> watchInvites() async* {
    yield invites.toList()..sort();
    await for (final _ in _changes.stream) {
      yield invites.toList()..sort();
    }
  }

  @override
  Future<void> approve(String inviteId, {String? requestUid}) async {
    invites.add(inviteId);
    requests.removeWhere((r) => r.uid == requestUid);
    _changed();
  }

  @override
  Future<void> decline(String requestUid) async {
    requests.removeWhere((r) => r.uid == requestUid);
    _changed();
  }

  @override
  Future<void> removeInvite(String inviteId) async {
    invites.remove(inviteId);
    _changed();
  }
}
