class DebtTransaction {
  final String id;
  final String reference;
  final String customerId;
  final String tariffVersionId;
  final int tariffVersionNumber;
  final int totalAmount; // RWF integer
  final String? notes;
  final bool isArchived;
  final DateTime createdAt;

  const DebtTransaction({
    required this.id,
    required this.reference,
    required this.customerId,
    required this.tariffVersionId,
    required this.tariffVersionNumber,
    required this.totalAmount,
    this.notes,
    this.isArchived = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'reference': reference,
    'customer_id': customerId,
    'tariff_version_id': tariffVersionId,
    'tariff_version_number': tariffVersionNumber,
    'total_amount': totalAmount,
    'notes': notes,
    'is_archived': isArchived ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
  };

  factory DebtTransaction.fromMap(Map<String, dynamic> map) => DebtTransaction(
    id: map['id'],
    reference: map['reference'],
    customerId: map['customer_id'],
    tariffVersionId: map['tariff_version_id'],
    tariffVersionNumber: map['tariff_version_number'],
    totalAmount: map['total_amount'],
    notes: map['notes'],
    isArchived: map['is_archived'] == 1,
    createdAt: DateTime.parse(map['created_at']),
  );
}

class DebtItem {
  final String id;
  final String debtTransactionId;
  final String productId;
  final String productName;
  final String productUnit;
  final int pricePerUnit; // snapshot at time of debt
  final double quantity;
  final int subtotal; // RWF integer

  const DebtItem({
    required this.id,
    required this.debtTransactionId,
    required this.productId,
    required this.productName,
    required this.productUnit,
    required this.pricePerUnit,
    required this.quantity,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'debt_transaction_id': debtTransactionId,
    'product_id': productId,
    'product_name': productName,
    'product_unit': productUnit,
    'price_per_unit': pricePerUnit,
    'quantity': quantity,
    'subtotal': subtotal,
  };

  factory DebtItem.fromMap(Map<String, dynamic> map) => DebtItem(
    id: map['id'],
    debtTransactionId: map['debt_transaction_id'],
    productId: map['product_id'],
    productName: map['product_name'],
    productUnit: map['product_unit'],
    pricePerUnit: map['price_per_unit'],
    quantity: map['quantity'],
    subtotal: map['subtotal'],
  );
}
