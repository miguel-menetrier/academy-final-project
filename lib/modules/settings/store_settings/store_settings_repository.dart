import 'package:sqflite/sqflite.dart';

import '../../../../entities/store_settings.dart';
import '../../../database/database_helper.dart';
import 'store_settings_spec.dart';

/// SQLite-backed implementation of [StoreSettingsRepository] managing the
/// singleton store configuration record.
class StoreSettingsSqliteRepository implements StoreSettingsRepository {
  /// Database provider used to read and persist store settings.
  final DatabaseHelper databaseHelper;

  /// Creates a [StoreSettingsSqliteRepository] with the given [databaseHelper].
  StoreSettingsSqliteRepository({required this.databaseHelper});

  @override
  Future<void> save(StoreSettings storeSettings) async {
    final db = await databaseHelper.database;
    final map = storeSettings.toMap();

    await db.transaction((txn) async {
      final result = await txn.query('store_settings', limit: 1);

      if (result.isEmpty) {
        await txn.insert(
          'store_settings',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } else {
        final existingId = result.first['id'];
        if (existingId != null) {
          map['id'] = existingId;
        }

        await txn.update(
          'store_settings',
          map,
          where: 'id = ?',
          whereArgs: [existingId],
        );
      }
    });
  }

  @override
  Future<StoreSettings?> loadStoreSettings() async {
    final db = await databaseHelper.database;

    final result = await db.query('store_settings', limit: 1);

    if (result.isEmpty) {
      return null;
    }

    return StoreSettings.fromMap(result.first);
  }
}