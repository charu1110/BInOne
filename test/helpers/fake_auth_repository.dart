import 'dart:async';

import 'package:binone/core/auth/auth_providers.dart';

/// Stand-in for phone login: any code except [wrongCode] works.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthSession? session})
    : _session =
          session ??
          const AuthSession(
            uid: 'agent-1',
            isAnonymous: false,
            phoneNumber: '+919812345678',
          );

  /// A signed-out start.
  FakeAuthRepository.signedOut() : _session = null;

  static const wrongCode = '000000';

  AuthSession? _session;
  final _changes = StreamController<AuthSession?>.broadcast();
  String? sentTo;

  AuthSession? get session => _session;

  @override
  Stream<AuthSession?> watchSession() async* {
    yield _session;
    yield* _changes.stream;
  }

  @override
  Future<String?> sendCode(String phoneNumber) async {
    sentTo = phoneNumber;
    return 'verification-1';
  }

  @override
  Future<void> confirmCode(String verificationId, String code) async {
    if (code == wrongCode) throw const AuthFailure(AuthProblem.wrongCode);
    // Like Firebase: a temporary account keeps its id when linked.
    _session = AuthSession(
      uid: _session?.uid ?? 'agent-1',
      isAnonymous: false,
      phoneNumber: sentTo,
    );
    _changes.add(_session);
  }

  /// What the next Google sign-in does: sign in (default), or cancel.
  bool googleCancels = false;

  @override
  Future<bool> signInWithGoogle() async {
    if (googleCancels) return false;
    _session = AuthSession(
      uid: _session?.uid ?? 'agent-google',
      isAnonymous: false,
      email: 'agent@example.com',
      emailVerified: true,
    );
    _changes.add(_session);
    return true;
  }

  @override
  Future<String?> idToken() async =>
      _session == null ? null : 'token-${_session!.uid}';

  @override
  Future<void> signOut() async {
    _session = null;
    _changes.add(null);
  }
}
