import '../../../core/utils/dates.dart';

enum PaymentMethod { cash, cheque, online, autoDebit }

/// One premium paid for a policy. Commissions (step 6) attach to these.
class PremiumPayment {
  const PremiumPayment({
    this.id,
    required this.policyId,
    required this.clientId,
    required this.dueDate,
    required this.paidOn,
    required this.amountPaise,
    required this.method,
    this.receiptNumber,
  });

  /// Null until saved.
  final String? id;
  final String policyId;

  /// The proposer, so a client's payments can be listed without the policy.
  final String clientId;

  /// The premium's due date this payment covers.
  final DateTime dueDate;
  final DateTime paidOn;
  final int amountPaise;
  final PaymentMethod method;
  final String? receiptNumber;

  PremiumPayment copyWith({String? id}) => PremiumPayment(
    id: id ?? this.id,
    policyId: policyId,
    clientId: clientId,
    dueDate: dueDate,
    paidOn: paidOn,
    amountPaise: amountPaise,
    method: method,
    receiptNumber: receiptNumber,
  );

  Map<String, Object> toMap() => {
    'policyId': policyId,
    'clientId': clientId,
    'dueDate': toIsoDate(dueDate),
    'paidOn': toIsoDate(paidOn),
    'amountPaise': amountPaise,
    'method': method.name,
    'receiptNumber': ?receiptNumber,
  };

  factory PremiumPayment.fromMap(String id, Map<String, dynamic> map) {
    return PremiumPayment(
      id: id,
      policyId: map['policyId'] as String,
      clientId: map['clientId'] as String,
      dueDate: parseIsoDate(map['dueDate'] as String),
      paidOn: parseIsoDate(map['paidOn'] as String),
      amountPaise: map['amountPaise'] as int,
      method: PaymentMethod.values.byName(map['method'] as String),
      receiptNumber: map['receiptNumber'] as String?,
    );
  }
}
