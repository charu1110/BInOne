import 'dart:async';

import 'package:binone/core/utils/dates.dart';
import 'package:binone/features/policies/data/policies_repository.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/premium_payment.dart';

/// In-memory stand-in for Firestore so widget tests run offline.
class FakePoliciesRepository implements PoliciesRepository {
  FakePoliciesRepository([
    List<Policy> initial = const [],
    List<PremiumPayment> initialPayments = const [],
  ]) : policies = [...initial],
       payments = [...initialPayments];

  final List<Policy> policies;
  final List<PremiumPayment> payments;
  final _changes = StreamController<List<Policy>>.broadcast();
  final _paymentChanges = StreamController<List<PremiumPayment>>.broadcast();
  int _nextId = 1;

  Policy byId(String id) => policies.singleWhere((p) => p.id == id);

  @override
  Stream<List<Policy>> watchPolicies() async* {
    yield List.of(policies);
    yield* _changes.stream;
  }

  @override
  Future<String> save(Policy policy) async {
    final saved = policy.id == null
        ? policy.copyWith(id: 'policy-${_nextId++}')
        : policy;
    _put(saved);
    return saved.id!;
  }

  @override
  Future<void> delete(String policyId) async {
    policies.removeWhere((p) => p.id == policyId);
    payments.removeWhere((p) => p.policyId == policyId);
    _changes.add(List.of(policies));
    _paymentChanges.add(List.of(payments));
  }

  @override
  Stream<List<PremiumPayment>> watchPayments() async* {
    yield List.of(payments);
    yield* _paymentChanges.stream;
  }

  @override
  Future<void> recordPayment(PremiumPayment payment) async {
    payments.add(payment.copyWith(id: 'payment-${_nextId++}'));
    _paymentChanges.add(List.of(payments));
    _setPaidUpTo(payment.policyId, payment.dueDate);
  }

  @override
  Future<void> removePayment(
    PremiumPayment payment, {
    DateTime? paidUpTo,
  }) async {
    payments.removeWhere((p) => p.id == payment.id);
    _paymentChanges.add(List.of(payments));
    _setPaidUpTo(payment.policyId, paidUpTo);
  }

  /// Changes one field through the stored map, as Firestore's update does.
  void _setPaidUpTo(String policyId, DateTime? paidUpTo) {
    final map = Map<String, dynamic>.from(byId(policyId).toMap())
      ..remove('paidUpTo');
    if (paidUpTo != null) map['paidUpTo'] = toIsoDate(paidUpTo);
    _put(Policy.fromMap(policyId, map));
  }

  void _put(Policy policy) {
    final index = policies.indexWhere((p) => p.id == policy.id);
    index == -1 ? policies.add(policy) : policies[index] = policy;
    _changes.add(List.of(policies));
  }
}
