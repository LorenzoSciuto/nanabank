import 'package:sqflite/sqflite.dart';

class SettingsRepository {
  SettingsRepository(this._db);
  final Database _db;

  Future<String?> read(String key) async {
    final rows = await _db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.single['value'] as String;
  }

  Future<void> write(String key, String? value) => value == null
      ? _db.delete('settings', where: 'key = ?', whereArgs: [key])
      : _db.insert('settings', {
          'key': key,
          'value': value,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
}
