import 'package:dbm/models/bottle_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('summarizes bottle balances independently by class', () {
    final givenAt = DateTime(2026, 12, 1);
    final returnedAt = DateTime(2026, 12, 2);
    final transactions = [
      BottleTransaction(
        id: 'given',
        customerId: 'customer-1',
        type: BottleMovementType.given,
        transactionDate: givenAt,
        createdAt: givenAt,
        items: const [
          BottleTransactionItem(
            bottleClass: BottleClass.bralirwa,
            quantity: 10,
          ),
          BottleTransactionItem(bottleClass: BottleClass.skol, quantity: 5),
          BottleTransactionItem(
            bottleClass: BottleClass.unclassified,
            quantity: 3,
          ),
        ],
      ),
      BottleTransaction(
        id: 'returned',
        customerId: 'customer-1',
        type: BottleMovementType.returned,
        transactionDate: returnedAt,
        createdAt: returnedAt,
        items: const [
          BottleTransactionItem(bottleClass: BottleClass.bralirwa, quantity: 4),
          BottleTransactionItem(bottleClass: BottleClass.skol, quantity: 2),
          BottleTransactionItem(
            bottleClass: BottleClass.unclassified,
            quantity: 1,
          ),
        ],
      ),
      BottleTransaction(
        id: 'other-customer',
        customerId: 'customer-2',
        type: BottleMovementType.given,
        transactionDate: returnedAt.add(const Duration(days: 1)),
        createdAt: returnedAt.add(const Duration(days: 1)),
        items: const [
          BottleTransactionItem(
            bottleClass: BottleClass.bralirwa,
            quantity: 100,
          ),
        ],
      ),
    ];

    final summary = BottleCustomerSummary.fromTransactions(
      customerId: 'customer-1',
      transactions: transactions,
    );

    expect(summary.balances[BottleClass.bralirwa]?.outstanding, 6);
    expect(summary.balances[BottleClass.skol]?.outstanding, 3);
    expect(summary.balances[BottleClass.unclassified]?.outstanding, 2);
    expect(summary.given, 18);
    expect(summary.returned, 7);
    expect(summary.outstanding, 11);
    expect(summary.latestTransaction, returnedAt);
  });

  test('empty customer has zero balances and no last activity', () {
    final summary = BottleCustomerSummary.fromTransactions(
      customerId: 'customer-1',
      transactions: const [],
    );

    expect(summary.outstanding, 0);
    expect(summary.latestTransaction, isNull);
    for (final bottleClass in BottleClass.values) {
      expect(summary.outstandingFor(bottleClass), 0);
    }
  });
}
