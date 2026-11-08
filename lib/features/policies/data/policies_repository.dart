import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_providers.dart';
import '../../../core/utils/dates.dart';
import '../domain/policy.dart';
import '../domain/premium_payment.dart';

abstract class PoliciesRepository {
  Stream<List<Policy>> watchPolicies();

  /// Saves [policy] and returns its id (a new one if it had none).
  Future<String> save(Policy policy);

  /// Deletes the policy and its payment history.
  Future<void> delete(String policyId);

  Stream<List<PremiumPayment>> watchPayments();

  /// Saves [payment] and moves its policy's "paid up to" to the payment's
  /// due date — together, so the two never disagree.
  Future<void> recordPayment(PremiumPayment payment);

  /// Removes [payment] and sets its policy's "paid up to" back to
  /// [paidUpTo] (the due date before it, or null).
  Future<void> removePayment(PremiumPayment payment, {DateTime? paidUpTo});
}

/// Stores policies at /agents/{agentId}/policies/{policyId} and premium
/// payments at /agents/{agentId}/payments/{paymentId}. One collection each
/// for all of the agent's data, so the Policies tab, a client's page and
/// the Dues tab all read the same data.
class FirestorePoliciesRepository implements PoliciesRepository {
  FirestorePoliciesRepository(this._firestore, String agentId)
    : _policies = _firestore
          .collection('agents')
          .doc(agentId)
          .collection('policies'),
      _payments = _firestore
          .collection('agents')
          .doc(agentId)
          .collection('payments');

  final FirebaseFirestore _firestore;
  final CollectionReference<Map<String, dynamic>> _policies;
  final CollectionReference<Map<String, dynamic>> _payments;

  @override
  Stream<List<Policy>> watchPolicies() {
    return _policies.snapshots().map(
      (snapshot) => [
        for (final doc in snapshot.docs) Policy.fromMap(doc.id, doc.data()),
      ],
    );
  }

  @override
  Future<String> save(Policy policy) async {
    final doc = policy.id == null ? _policies.doc() : _policies.doc(policy.id);
    await doc.set(policy.toMap());
    return doc.id;
  }

  @override
  Future<void> delete(String policyId) async {
    final payments = await _payments
        .where('policyId', isEqualTo: policyId)
        .get();
    final batch = _firestore.batch()..delete(_policies.doc(policyId));
    for (final doc in payments.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Stream<List<PremiumPayment>> watchPayments() {
    return _payments.snapshots().map(
      (snapshot) => [
        for (final doc in snapshot.docs)
          PremiumPayment.fromMap(doc.id, doc.data()),
      ],
    );
  }

  @override
  Future<void> recordPayment(PremiumPayment payment) {
    return (_firestore.batch()
          ..set(_payments.doc(), payment.toMap())
          ..update(_policies.doc(payment.policyId), {
            'paidUpTo': toIsoDate(payment.dueDate),
          }))
        .commit();
  }

  @override
  Future<void> removePayment(PremiumPayment payment, {DateTime? paidUpTo}) {
    return (_firestore.batch()
          ..delete(_payments.doc(payment.id))
          ..update(_policies.doc(payment.policyId), {
            'paidUpTo': paidUpTo == null
                ? FieldValue.delete()
                : toIsoDate(paidUpTo),
          }))
        .commit();
  }
}

final policiesRepositoryProvider = FutureProvider<PoliciesRepository>((
  ref,
) async {
  final agentId = await ref.watch(agentIdProvider.future);
  return FirestorePoliciesRepository(FirebaseFirestore.instance, agentId);
});

final policiesProvider = StreamProvider<List<Policy>>((ref) async* {
  final repository = await ref.watch(policiesRepositoryProvider.future);
  yield* repository.watchPolicies();
});

final paymentsProvider = StreamProvider<List<PremiumPayment>>((ref) async* {
  final repository = await ref.watch(policiesRepositoryProvider.future);
  yield* repository.watchPayments();
});
