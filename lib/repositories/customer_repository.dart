import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/customer.dart';

class CustomerRepository {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<List<Customer>> getAll({bool includeArchived = false}) async {
    final db = await _db;
    final rows = await db.query(
      'customers',
      where: includeArchived ? null : 'is_archived = ?',
      whereArgs: includeArchived ? null : [0],
      orderBy: 'name ASC',
    );
    return rows.map(Customer.fromMap).toList();
  }

  Future<Customer?> getById(String id) async {
    final db = await _db;
    final rows = await db.query('customers', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Customer.fromMap(rows.first);
  }

  Future<void> insert(Customer customer) async {
    final db = await _db;
    await db.insert(
      'customers',
      customer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Customer customer) async {
    final db = await _db;
    await db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<void> archive(String id) async {
    final db = await _db;
    await db.update(
      'customers',
      {'is_archived': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> restore(String id) async {
    final db = await _db;
    await db.update(
      'customers',
      {'is_archived': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> permanentlyDelete(String id) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        'bottle_transaction_items',
        where: 'transaction_id IN (SELECT id FROM bottle_transactions WHERE customer_id = ?)',
        whereArgs: [id],
      );
      await txn.delete(
        'bottle_transactions',
        where: 'customer_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'debt_items',
        where: 'debt_transaction_id IN (SELECT id FROM debt_transactions WHERE customer_id = ?)',
        whereArgs: [id],
      );
      await txn.delete(
        'debt_transactions',
        where: 'customer_id = ?',
        whereArgs: [id],
      );
      await txn.delete('payments', where: 'customer_id = ?', whereArgs: [id]);
      await txn.delete('customers', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<Customer>> search(String query) async {
    final db = await _db;
    final q = '%$query%';
    final rows = await db.query(
      'customers',
      where: 'is_archived = 0 AND (name LIKE ? OR phone LIKE ?)',
      whereArgs: [q, q],
      orderBy: 'name ASC',
    );
    return rows.map(Customer.fromMap).toList();
  }
}
