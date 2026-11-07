import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

/// The signed-in agent's id; every agent's data is stored under it.
///
/// Until phone-OTP login is built (step 8), the app signs in anonymously so
/// data is already per-agent and protected by the security rules. Login will
/// only change how this id is obtained.
final agentIdProvider = FutureProvider<String>((ref) async {
  final auth = ref.watch(firebaseAuthProvider);
  final user = auth.currentUser ?? (await auth.signInAnonymously()).user!;
  return user.uid;
});
