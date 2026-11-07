import 'package:sqflite/sqflite.dart';

import '../../../../entities/store_settings.dart';
import '../../../database/database_helper.dart';
import 'store_settings_spec.dart';

class StoreSettingsSqliteRepository implements StoreSettingsRepository {
  final DatabaseHelper databaseHelper;

  StoreSettingsSqliteRepository({required this.databaseHelper});

  @override
  Future<void> save(StoreSettings storeSettings) async {
    final db = await databaseHelper.database;

    final map = storeSettings.toMap();

    final existing = await loadStoreSettings();

    if (existing == null) {
      await db.insert(
        'store_settings',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      map['id'] = existing.id;

      await db.update(
        'store_settings',
        map,
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    }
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
