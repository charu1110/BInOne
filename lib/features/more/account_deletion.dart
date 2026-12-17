import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything stored for an agent, under /agents/{agentId}/…. A new
/// collection must be added here so "Delete my account" removes it too.
const agentCollections = [
  'clients',
  'policies',
  'payments',
  'claims',
  'followUps',
  'codes',
  'profile',
];

/// Why deleting stopped.
enum DeletionProblem {
  /// Firebase wants a fresh sign-in before deleting an account.
  signInAgain,
  failed,
}

class DeletionFailure implements Exception {
  const DeletionFailure(this.problem);
  final DeletionProblem problem;
}

/// Deletes the agent's account and every record they saved (DPDP Act:
/// the right to erasure). Can't be undone.
abstract class AccountDeleter {
  Future<void> deleteEverything();
}

class FirebaseAccountDeleter implements AccountDeleter {
  FirebaseAccountDeleter(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Firebase's own limit is about 5 minutes; a little less to be safe.
  static const freshSignInWindow = Duration(minutes: 4);

  /// Firestore allows 500 writes per batch.
  static const _batchSize = 400;

  @override
  Future<void> deleteEverything() async {
    final user = _auth.currentUser;
    if (user == null) throw const DeletionFailure(DeletionProblem.failed);
    // Firebase deletes an account only shortly after signing in. Check that
    // first, so a refused deletion never leaves the data half-deleted.
    final signedIn = user.metadata.lastSignInTime;
    if (signedIn == null ||
        DateTime.now().difference(signedIn) > freshSignInWindow) {
      throw const DeletionFailure(DeletionProblem.signInAgain);
    }
    try {
      final agent = _firestore.collection('agents').doc(user.uid);
      for (final name in agentCollections) {
        final docs = (await agent.collection(name).get()).docs;
        for (var i = 0; i < docs.length; i += _batchSize) {
          final batch = _firestore.batch();
          for (final doc in docs.skip(i).take(_batchSize)) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
      }
      await user.delete();
    } on FirebaseAuthException catch (error) {
      throw DeletionFailure(
        error.code == 'requires-recent-login'
            ? DeletionProblem.signInAgain
            : DeletionProblem.failed,
      );
    } on FirebaseException {
      throw const DeletionFailure(DeletionProblem.failed);
    }
  }
}

final accountDeleterProvider = Provider<AccountDeleter>(
  (ref) =>
      FirebaseAccountDeleter(FirebaseFirestore.instance, FirebaseAuth.instance),
);
