import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who is signed in. [isAnonymous] marks the temporary account used before
/// phone login existed; its data is kept by linking it to a phone number.
class AuthSession {
  const AuthSession({
    required this.uid,
    required this.isAnonymous,
    this.phoneNumber,
  });

  final String uid;
  final bool isAnonymous;

  /// "+919876543210" once signed in with a phone.
  final String? phoneNumber;
}

/// Phone-number login. Separated from Firebase so tests can use a fake.
abstract class AuthRepository {
  Stream<AuthSession?> watchSession();

  /// Sends an SMS code to [phoneNumber] ("+91…"). Returns an id for
  /// [confirmCode], or null if the phone confirmed itself automatically
  /// (Android can read the SMS) and the agent is already signed in.
  Future<String?> sendCode(String phoneNumber);

  /// Signs in with the 6-digit [code]. A temporary (anonymous) account is
  /// linked to the phone number instead, so its data stays.
  Future<void> confirmCode(String verificationId, String code);

  Future<void> signOut();
}

/// Why a login step failed, in words the login screen can show.
enum AuthProblem {
  wrongCode,
  tooManyTries,
  noConnection,
  invalidNumber,

  /// Phone sign-in (or SMS to this country) isn't switched on in the
  /// Firebase console.
  notEnabled,
  other,
}

class AuthFailure implements Exception {
  const AuthFailure(this.problem);

  final AuthProblem problem;
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AuthSession?> watchSession() => _auth.userChanges().map(
    (user) => user == null
        ? null
        : AuthSession(
            uid: user.uid,
            isAnonymous: user.isAnonymous,
            phoneNumber: user.phoneNumber,
          ),
  );

  @override
  Future<String?> sendCode(String phoneNumber) {
    final result = Completer<String?>();
    _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      // Android sometimes reads the SMS itself: sign in straight away.
      verificationCompleted: (credential) async {
        try {
          await _signIn(credential);
          if (!result.isCompleted) result.complete(null);
        } on AuthFailure catch (error) {
          if (!result.isCompleted) result.completeError(error);
        }
      },
      verificationFailed: (error) {
        if (!result.isCompleted) result.completeError(_failure(error));
      },
      codeSent: (verificationId, _) {
        if (!result.isCompleted) result.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return result.future;
  }

  @override
  Future<void> confirmCode(String verificationId, String code) => _signIn(
    PhoneAuthProvider.credential(verificationId: verificationId, smsCode: code),
  );

  Future<void> _signIn(PhoneAuthCredential credential) async {
    try {
      final current = _auth.currentUser;
      if (current != null && current.isAnonymous) {
        try {
          // Keeps the same account id, so everything saved so far stays.
          await current.linkWithCredential(credential);
          return;
        } on FirebaseAuthException catch (error) {
          // The number already has an account (e.g. app reinstalled): open
          // that one instead of the empty temporary account.
          if (error.code != 'credential-already-in-use') rethrow;
        }
      }
      await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (error) {
      throw _failure(error);
    }
  }

  AuthFailure _failure(FirebaseAuthException error) =>
      AuthFailure(switch (error.code) {
        'invalid-verification-code' ||
        'invalid-verification-id' ||
        'session-expired' => AuthProblem.wrongCode,
        'too-many-requests' || 'quota-exceeded' => AuthProblem.tooManyTries,
        'network-request-failed' => AuthProblem.noConnection,
        'invalid-phone-number' => AuthProblem.invalidNumber,
        'operation-not-allowed' => AuthProblem.notEnabled,
        _ => AuthProblem.other,
      });

  @override
  Future<void> signOut() => _auth.signOut();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

/// The current session; null when signed out.
final sessionProvider = StreamProvider<AuthSession?>(
  (ref) => ref.watch(authRepositoryProvider).watchSession(),
);

/// The signed-in agent's id; every agent's data is stored under it. The
/// router keeps signed-out agents on the login screen, so screens that
/// need data only run once this has a value.
final agentIdProvider = FutureProvider<String>((ref) async {
  final session = await ref.watch(sessionProvider.future);
  if (session == null) throw StateError('Not signed in');
  return session.uid;
});
