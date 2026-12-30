enum PaymentMethod { cash, mobileMoney, bankTransfer }

extension PaymentMethodExt on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash: return 'Cash';
      case PaymentMethod.mobileMoney: return 'Mobile Money';
      case PaymentMethod.bankTransfer: return 'Bank Transfer';
    }
  }

  String get value {
    switch (this) {
      case PaymentMethod.cash: return 'cash';
      case PaymentMethod.mobileMoney: return 'mobile_money';
      case PaymentMethod.bankTransfer: return 'bank_transfer';
    }
  }

  static PaymentMethod fromValue(String v) {
    switch (v) {
      case 'mobile_money': return PaymentMethod.mobileMoney;
      case 'bank_transfer': return PaymentMethod.bankTransfer;
      default: return PaymentMethod.cash;
    }
  }
}

class Payment {
  final String id;
  final String reference;
  final String customerId;
  final int amount; // RWF integer
  final PaymentMethod method;
  final String? externalReference;
  final String? notes;
  final bool isArchived;
  final DateTime createdAt;

  const Payment({
    required this.id,
    required this.reference,
    required this.customerId,
    required this.amount,
    required this.method,
    this.externalReference,
    this.notes,
    this.isArchived = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'reference': reference,
    'customer_id': customerId,
    'amount': amount,
    'method': method.value,
    'external_reference': externalReference,
    'notes': notes,
    'is_archived': isArchived ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
  };

  factory Payment.fromMap(Map<String, dynamic> map) => Payment(
    id: map['id'],
    reference: map['reference'],
    customerId: map['customer_id'],
    amount: map['amount'],
    method: PaymentMethodExt.fromValue(map['method']),
    externalReference: map['external_reference'],
    notes: map['notes'],
    isArchived: map['is_archived'] == 1,
    createdAt: DateTime.parse(map['created_at']),
  );
}
