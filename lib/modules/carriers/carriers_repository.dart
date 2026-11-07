import 'package:sqflite/sqflite.dart';

import '../../../database/database_helper.dart';
import '../../entities/carrier.dart';
import 'carriers_spec.dart';

class CarriersRepositoryImpl implements CarriersRepository {
  final DatabaseHelper databaseHelper;

  CarriersRepositoryImpl({required this.databaseHelper});

  @override
  Future<void> insertCarrier(Carrier carrier) async {
    final db = await databaseHelper.database;
    await db.insert(
      'carriers',
      carrier.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateCarrier(Carrier carrier) async {
    final db = await databaseHelper.database;
    if (carrier.id == null) {
      throw ArgumentError('Cannot update carrier without an ID.');
    }
    await db.update(
      'carriers',
      carrier.toMap(),
      where: 'id = ?',
      whereArgs: [carrier.id],
    );
  }

  @override
  Future<void> deleteCarrier(int id) async {
    final db = await databaseHelper.database;
    // Implements soft delete based on table schema
    await db.update(
      'carriers',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<Carrier> getCarrierById(int id) async {
    final db = await databaseHelper.database;
    final result = await db.query(
      'carriers',
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      throw Exception('Carrier not found.');
    }

    return Carrier.fromMap(result.first);
  }

  @override
  Future<List<Carrier>> listCarriers() async {
    final db = await databaseHelper.database;
    final result = await db.query('carriers', where: 'is_deleted = 0');

    return result.map(Carrier.fromMap).toList();
  }

  @override
  Future<bool> cnpjExists(String cnpj, {int? excludeCarrierId}) async {
    final db = await databaseHelper.database;
    final cleanCnpj = cnpj.replaceAll(RegExp(r'\D'), '');

    String query =
        'SELECT COUNT(*) as count FROM carriers WHERE REPLACE(REPLACE(REPLACE(cnpj, ".", ""), "/", ""), "-", "") = ? AND is_deleted = 0';
    List<dynamic> args = [cleanCnpj];

    if (excludeCarrierId != null) {
      query += ' AND id != ?';
      args.add(excludeCarrierId);
    }

    final result = await db.rawQuery(query, args);
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }
}
