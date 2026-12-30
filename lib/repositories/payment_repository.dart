import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/payment.dart';

class PaymentRepository {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(Payment payment) async {
    final db = await _db;
    await db.insert('payments', payment.toMap());
  }

  Future<List<Payment>> getArchived() async {
    final db = await _db;
    final rows = await db.query(
      'payments',
      where: 'is_archived = 1',
      orderBy: 'created_at DESC',
    );
    return rows.map(Payment.fromMap).toList();
  }

  Future<void> setArchived(String id, bool archived) async {
    final db = await _db;
    await db.update(
      'payments',
      {'is_archived': archived ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> permanentlyDelete(String id) async {
    final db = await _db;
    await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Payment>> getByCustomer(String customerId) async {
    final db = await _db;
    final rows = await db.query(
      'payments',
      where: 'customer_id = ? AND is_archived = 0',
      whereArgs: [customerId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Payment.fromMap).toList();
  }

  Future<int> getTotalPaidByCustomer(String customerId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM payments WHERE customer_id = ? AND is_archived = 0',
      [customerId],
    );
    return (result.first['total'] as num).toInt();
  }

  Future<int> getTotalPaidAll() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM payments WHERE is_archived = 0',
    );
    return (result.first['total'] as num).toInt();
  }

  Future<List<Payment>> getByDateRange(DateTime from, DateTime to) async {
    final db = await _db;
    final rows = await db.query(
      'payments',
      where: 'is_archived = 0 AND created_at >= ? AND created_at <= ?',
      whereArgs: [from.toIso8601String(), to.toIso8601String()],
      orderBy: 'created_at DESC',
    );
    return rows.map(Payment.fromMap).toList();
  }

  Future<List<Payment>> getByCustomerAndDateRange(String customerId, DateTime from, DateTime to) async {
    final db = await _db;
    final rows = await db.query(
      'payments',
      where: 'customer_id = ? AND is_archived = 0 AND created_at >= ? AND created_at <= ?',
      whereArgs: [customerId, from.toIso8601String(), to.toIso8601String()],
      orderBy: 'created_at ASC',
    );
    return rows.map(Payment.fromMap).toList();
  }

  Future<List<Payment>> getRecentAll({int limit = 10}) async {
    final db = await _db;
    final rows = await db.query(
      'payments',
      where: 'is_archived = 0',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(Payment.fromMap).toList();
  }
}
