import 'package:sqflite/sqflite.dart';

import '../../../database/database_helper.dart';
import '../../entities/client.dart';
import 'clients_spec.dart';

class ClientsRepositoryImpl implements ClientsRepository {
  final DatabaseHelper databaseHelper;

  ClientsRepositoryImpl({required this.databaseHelper});

  @override
  Future<void> insertClient(Client client) async {
    final db = await databaseHelper.database;
    await db.insert(
      'clients',
      client.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateClient(Client client) async {
    final db = await databaseHelper.database;
    if (client.id == null) {
      throw ArgumentError('Cannot update client without an ID.');
    }
    await db.update(
      'clients',
      client.toMap(),
      where: 'id = ?',
      whereArgs: [client.id],
    );
  }

  @override
  Future<void> deleteClient(int id) async {
    final db = await databaseHelper.database;
    await db.update(
      'clients',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<Client> getClientById(int id) async {
    final db = await databaseHelper.database;
    final result = await db.query(
      'clients',
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      throw Exception('Client not found.');
    }

    return Client.fromMap(result.first);
  }

  @override
  Future<List<Client>> listClients() async {
    final db = await databaseHelper.database;
    final result = await db.query('clients', where: 'is_deleted = 0');

    return result.map(Client.fromMap).toList();
  }

  @override
  Future<bool> cnpjExists(String cnpj, {int? excludeClientId}) async {
    final db = await databaseHelper.database;
    final cleanCnpj = cnpj.replaceAll(RegExp(r'\D'), '');

    // Check against active clients
    String query =
        'SELECT COUNT(*) as count FROM clients WHERE REPLACE(REPLACE(REPLACE(cnpj, ".", ""), "/", ""), "-", "") = ? AND is_deleted = 0';
    List<dynamic> args = [cleanCnpj];

    if (excludeClientId != null) {
      query += ' AND id != ?';
      args.add(excludeClientId);
    }

    final result = await db.rawQuery(query, args);
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }
}
