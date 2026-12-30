import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/tariff.dart';

class TariffRepository {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<List<TariffVersion>> getAllVersions() async {
    final db = await _db;
    final rows = await db.query(
      'tariff_versions',
      orderBy: 'version_number DESC',
    );
    return rows.map(TariffVersion.fromMap).toList();
  }

  Future<TariffVersion?> getActiveVersion() async {
    final db = await _db;
    final rows = await db.query(
      'tariff_versions',
      where: 'is_active = 1',
      limit: 1,
    );
    return rows.isEmpty ? null : TariffVersion.fromMap(rows.first);
  }

  Future<TariffVersion?> getVersionById(String id) async {
    final db = await _db;
    final rows = await db.query(
      'tariff_versions',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : TariffVersion.fromMap(rows.first);
  }

  Future<void> insertVersion(TariffVersion version) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.update('tariff_versions', {'is_active': 0});
      await txn.insert('tariff_versions', version.toMap());
    });
  }

  Future<void> insertVersionWithProducts(
    TariffVersion version,
    List<Product> products,
  ) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.update('tariff_versions', {'is_active': 0});
      await txn.insert('tariff_versions', version.toMap());
      for (final product in products) {
        await txn.insert('products', product.toMap());
      }
    });
  }

  Future<List<Product>> getProductsByVersion(String versionId) async {
    final db = await _db;
    final rows = await db.query(
      'products',
      where: 'tariff_version_id = ?',
      whereArgs: [versionId],
      orderBy: 'name ASC',
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<void> insertProduct(Product product) async {
    final db = await _db;
    await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateProduct(Product product) async {
    final db = await _db;
    await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    final db = await _db;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getNextVersionNumber() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT MAX(version_number) as max_v FROM tariff_versions',
    );
    final max = result.first['max_v'];
    return max == null ? 1 : (max as int) + 1;
  }
}
