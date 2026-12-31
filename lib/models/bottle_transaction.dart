enum BottleClass {
  bralirwa('bralirwa', 'Bralirwa'),
  skol('skol', 'Skol'),
  unclassified('unclassified', 'Unclassified');

  const BottleClass(this.value, this.label);

  final String value;
  final String label;

  static BottleClass fromValue(String value) => BottleClass.values.firstWhere(
    (bottleClass) => bottleClass.value == value,
  );
}

enum BottleMovementType {
  given('given', 'Given'),
  returned('returned', 'Returned');

  const BottleMovementType(this.value, this.label);

  final String value;
  final String label;

  static BottleMovementType fromValue(String value) =>
      BottleMovementType.values.firstWhere((type) => type.value == value);
}

class BottleTransactionItem {
  final BottleClass bottleClass;
  final int quantity;

  const BottleTransactionItem({
    required this.bottleClass,
    required this.quantity,
  });
}

class BottleTransaction {
  final String id;
  final String customerId;
  final BottleMovementType type;
  final DateTime transactionDate;
  final DateTime createdAt;
  final String? notes;
  final List<BottleTransactionItem> items;

  const BottleTransaction({
    required this.id,
    required this.customerId,
    required this.type,
    required this.transactionDate,
    required this.createdAt,
    required this.items,
    this.notes,
  });
}

class BottleClassBalance {
  final int given;
  final int returned;

  const BottleClassBalance({this.given = 0, this.returned = 0});

  int get outstanding => given - returned;
}

class BottleCustomerSummary {
  final String customerId;
  final Map<BottleClass, BottleClassBalance> balances;
  final DateTime? latestTransaction;

  const BottleCustomerSummary({
    required this.customerId,
    required this.balances,
    this.latestTransaction,
  });

  factory BottleCustomerSummary.fromTransactions({
    required String customerId,
    required Iterable<BottleTransaction> transactions,
  }) {
    final totals = {
      for (final bottleClass in BottleClass.values) bottleClass: [0, 0],
    };
    DateTime? latest;
    for (final transaction in transactions) {
      if (transaction.customerId != customerId) continue;
      if (latest == null || transaction.transactionDate.isAfter(latest)) {
        latest = transaction.transactionDate;
      }
      for (final item in transaction.items) {
        final totalsForClass = totals[item.bottleClass]!;
        totalsForClass[transaction.type == BottleMovementType.given ? 0 : 1] +=
            item.quantity;
      }
    }

    return BottleCustomerSummary(
      customerId: customerId,
      balances: Map.unmodifiable({
        for (final bottleClass in BottleClass.values)
          bottleClass: BottleClassBalance(
            given: totals[bottleClass]![0],
            returned: totals[bottleClass]![1],
          ),
      }),
      latestTransaction: latest,
    );
  }

  int get given =>
      balances.values.fold(0, (total, balance) => total + balance.given);
  int get returned =>
      balances.values.fold(0, (total, balance) => total + balance.returned);
  int get outstanding =>
      balances.values.fold(0, (total, balance) => total + balance.outstanding);

  int outstandingFor(BottleClass bottleClass) =>
      balances[bottleClass]?.outstanding ?? 0;
}
