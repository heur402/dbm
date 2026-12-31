import 'package:flutter/foundation.dart';

import '../models/bottle_transaction.dart';
import '../repositories/bottle_repository.dart';

class BottleProvider extends ChangeNotifier {
  final BottleRepository _repository = BottleRepository();

  List<BottleTransaction> _transactions = [];
  List<BottleTransaction> get transactions => List.unmodifiable(_transactions);

  bool _loading = false;
  bool get loading => _loading;
  Future<void>? _loadingRequest;

  BottleProvider() {
    load();
  }

  Future<void> load() async {
    if (_loadingRequest != null) return _loadingRequest!;
    final request = _load();
    _loadingRequest = request;
    try {
      await request;
    } finally {
      if (identical(_loadingRequest, request)) _loadingRequest = null;
    }
  }

  Future<void> _load() async {
    _loading = true;
    notifyListeners();
    try {
      _transactions = await _repository.getTransactions();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  List<BottleTransaction> transactionsForCustomer(String customerId) =>
      _transactions
          .where((transaction) => transaction.customerId == customerId)
          .toList();

  BottleCustomerSummary summaryForCustomer(String customerId) {
    final balances = {
      for (final bottleClass in BottleClass.values)
        bottleClass: const BottleClassBalance(),
    };
    DateTime? latest;
    for (final transaction in transactionsForCustomer(customerId)) {
      if (latest == null || transaction.transactionDate.isAfter(latest)) {
        latest = transaction.transactionDate;
      }
      for (final item in transaction.items) {
        final current = balances[item.bottleClass]!;
        balances[item.bottleClass] = BottleClassBalance(
          given:
              current.given +
              (transaction.type == BottleMovementType.given
                  ? item.quantity
                  : 0),
          returned:
              current.returned +
              (transaction.type == BottleMovementType.returned
                  ? item.quantity
                  : 0),
        );
      }
    }
    return BottleCustomerSummary(
      customerId: customerId,
      balances: Map.unmodifiable(balances),
      latestTransaction: latest,
    );
  }

  Future<void> recordGiven({
    required String customerId,
    required DateTime date,
    required List<BottleTransactionItem> items,
    String? notes,
  }) => _record(
    customerId: customerId,
    type: BottleMovementType.given,
    date: date,
    items: items,
    notes: notes,
  );

  Future<void> recordReturned({
    required String customerId,
    required DateTime date,
    required List<BottleTransactionItem> items,
    String? notes,
  }) => _record(
    customerId: customerId,
    type: BottleMovementType.returned,
    date: date,
    items: items,
    notes: notes,
  );

  Future<void> _record({
    required String customerId,
    required BottleMovementType type,
    required DateTime date,
    required List<BottleTransactionItem> items,
    String? notes,
  }) async {
    if (items.isEmpty || items.any((item) => item.quantity <= 0)) {
      throw ArgumentError(
        'Enter a positive quantity for at least one bottle class.',
      );
    }
    await _repository.recordMovement(
      customerId: customerId,
      type: type,
      transactionDate: date,
      items: items,
      notes: notes,
    );
    _transactions = await _repository.getTransactions();
    notifyListeners();
  }
}
