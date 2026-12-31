import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../models/bottle_transaction.dart';

class BottleRepository {
  static const _uuid = Uuid();

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<List<BottleTransaction>> getTransactions({
    String? customerId,
    DateTime? from,
    DateTime? to,
  }) async {
    final db = await _db;
    final clauses = <String>[];
    final args = <Object?>[];
    if (customerId != null) {
      clauses.add('t.customer_id = ?');
      args.add(customerId);
    }
    if (from != null) {
      clauses.add('t.transaction_date >= ?');
      args.add(from.toIso8601String());
    }
    if (to != null) {
      clauses.add('t.transaction_date < ?');
      args.add(to.toIso8601String());
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final rows = await db.rawQuery('''
      SELECT t.id, t.customer_id, t.movement_type, t.transaction_date,
             t.created_at, t.notes, i.bottle_class, i.quantity
      FROM bottle_transactions t
      LEFT JOIN bottle_transaction_items i ON i.transaction_id = t.id
      $where
      ORDER BY t.transaction_date DESC, t.created_at DESC
    ''', args);

    final grouped = <String, _TransactionBuilder>{};
    for (final row in rows) {
      final id = row['id'] as String;
      final builder = grouped.putIfAbsent(
        id,
        () => _TransactionBuilder(
          id: id,
          customerId: row['customer_id'] as String,
          type: BottleMovementType.fromValue(row['movement_type'] as String),
          transactionDate: DateTime.parse(row['transaction_date'] as String),
          createdAt: DateTime.parse(row['created_at'] as String),
          notes: row['notes'] as String?,
        ),
      );
      if (row['bottle_class'] != null) {
        builder.items.add(BottleTransactionItem(
          bottleClass: BottleClass.fromValue(row['bottle_class'] as String),
          quantity: (row['quantity'] as num).toInt(),
        ));
      }
    }
    return grouped.values.map((builder) => builder.build()).toList();
  }

  Future<void> recordMovement({
    required String customerId,
    required BottleMovementType type,
    required DateTime transactionDate,
    required List<BottleTransactionItem> items,
    String? notes,
  }) async {
    if (items.isEmpty || items.any((item) => item.quantity <= 0)) {
      throw ArgumentError('Every bottle quantity must be greater than zero.');
    }
    final db = await _db;
    final transactionId = _uuid.v4();
    final createdAt = DateTime.now();

    await db.transaction((txn) async {
      final customerRows = await txn.query(
        'customers',
        columns: ['id'],
        where: 'id = ? AND is_archived = 0',
        whereArgs: [customerId],
        limit: 1,
      );
      if (customerRows.isEmpty) {
        throw StateError('The selected customer is no longer available.');
      }

      if (type == BottleMovementType.returned) {
        final requested = <BottleClass, int>{};
        for (final item in items) {
          requested.update(
            item.bottleClass,
            (quantity) => quantity + item.quantity,
            ifAbsent: () => item.quantity,
          );
        }
        for (final entry in requested.entries) {
          final rows = await txn.rawQuery(
            '''
            SELECT COALESCE(SUM(
              CASE WHEN t.movement_type = 'given' THEN i.quantity ELSE -i.quantity END
            ), 0) AS outstanding
            FROM bottle_transactions t
            JOIN bottle_transaction_items i ON i.transaction_id = t.id
            WHERE t.customer_id = ? AND i.bottle_class = ?
            ''',
            [customerId, entry.key.value],
          );
          final outstanding = (rows.first['outstanding'] as num).toInt();
          if (entry.value > outstanding) {
            throw StateError(
              'Cannot return ${entry.value} ${entry.key.label} bottles; '
              'only $outstanding are outstanding.',
            );
          }
        }
      }

      await txn.insert('bottle_transactions', {
        'id': transactionId,
        'customer_id': customerId,
        'movement_type': type.value,
        'transaction_date': transactionDate.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
        'notes': notes,
      });
      for (final item in items) {
        await txn.insert('bottle_transaction_items', {
          'id': _uuid.v4(),
          'transaction_id': transactionId,
          'bottle_class': item.bottleClass.value,
          'quantity': item.quantity,
        });
      }
    });
  }
}

class _TransactionBuilder {
  final String id;
  final String customerId;
  final BottleMovementType type;
  final DateTime transactionDate;
  final DateTime createdAt;
  final String? notes;
  final List<BottleTransactionItem> items = [];

  _TransactionBuilder({
    required this.id,
    required this.customerId,
    required this.type,
    required this.transactionDate,
    required this.createdAt,
    this.notes,
  });

  BottleTransaction build() => BottleTransaction(
        id: id,
        customerId: customerId,
        type: type,
        transactionDate: transactionDate,
        createdAt: createdAt,
        notes: notes,
        items: List.unmodifiable(items),
      );
}
