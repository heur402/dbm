import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/debt_transaction.dart';

class DebtRepository {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insertDebt(DebtTransaction debt, List<DebtItem> items) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert('debt_transactions', debt.toMap());
      for (final item in items) {
        await txn.insert('debt_items', item.toMap());
      }
    });
  }

  Future<List<DebtTransaction>> getByCustomer(String customerId) async {
    final db = await _db;
    final rows = await db.query(
      'debt_transactions',
      where: 'customer_id = ? AND is_archived = 0',
      whereArgs: [customerId],
      orderBy: 'created_at DESC',
    );
    return rows.map(DebtTransaction.fromMap).toList();
  }

  Future<List<DebtItem>> getItemsByDebt(String debtId) async {
    final db = await _db;
    final rows = await db.query('debt_items', where: 'debt_transaction_id = ?', whereArgs: [debtId]);
    return rows.map(DebtItem.fromMap).toList();
  }

  Future<List<DebtTransaction>> getArchived() async {
    final db = await _db;
    final rows = await db.query(
      'debt_transactions',
      where: 'is_archived = 1',
      orderBy: 'created_at DESC',
    );
    return rows.map(DebtTransaction.fromMap).toList();
  }

  Future<void> setArchived(String id, bool archived) async {
    final db = await _db;
    await db.update(
      'debt_transactions',
      {'is_archived': archived ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> permanentlyDelete(String id) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('debt_items',
          where: 'debt_transaction_id = ?', whereArgs: [id]);
      await txn.delete('debt_transactions', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<int> getTotalDebtByCustomer(String customerId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(total_amount), 0) as total FROM debt_transactions WHERE customer_id = ? AND is_archived = 0',
      [customerId],
    );
    return (result.first['total'] as num).toInt();
  }

  Future<int> getTotalDebtAll() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(total_amount), 0) as total FROM debt_transactions WHERE is_archived = 0',
    );
    return (result.first['total'] as num).toInt();
  }

  Future<List<DebtTransaction>> getByDateRange(DateTime from, DateTime to) async {
    final db = await _db;
    final rows = await db.query(
      'debt_transactions',
      where: 'is_archived = 0 AND created_at >= ? AND created_at <= ?',
      whereArgs: [from.toIso8601String(), to.toIso8601String()],
      orderBy: 'created_at DESC',
    );
    return rows.map(DebtTransaction.fromMap).toList();
  }

  Future<List<DebtTransaction>> getByCustomerAndDateRange(String customerId, DateTime from, DateTime to) async {
    final db = await _db;
    final rows = await db.query(
      'debt_transactions',
      where: 'customer_id = ? AND is_archived = 0 AND created_at >= ? AND created_at <= ?',
      whereArgs: [customerId, from.toIso8601String(), to.toIso8601String()],
      orderBy: 'created_at ASC',
    );
    return rows.map(DebtTransaction.fromMap).toList();
  }

  Future<List<DebtTransaction>> getRecentAll({int limit = 10}) async {
    final db = await _db;
    final rows = await db.query(
      'debt_transactions',
      where: 'is_archived = 0',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(DebtTransaction.fromMap).toList();
  }
}
