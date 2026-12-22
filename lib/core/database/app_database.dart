import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

/// Overridden in main() with the opened database.
final databaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError('database'),
);

Future<Database> openAppDatabase() async {
  // Desktop (testing on the PC) has no sqflite plugin: use the FFI factory.
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final path = join(await getDatabasesPath(), 'nanabank.db');
  return openDatabase(
    path,
    version: 1,
    onConfigure: configureDatabase,
    onCreate: (db, _) => createSchema(db),
  );
}

Future<void> configureDatabase(Database db) =>
    db.execute('PRAGMA foreign_keys = ON');

Future<void> createSchema(Database db) async {
  await db.execute('''
    CREATE TABLE wallets(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      annual_rate REAL NOT NULL,
      balance_cents INTEGER NOT NULL DEFAULT 0,
      next_interest_at INTEGER NOT NULL)''');
  await db.execute('''
    CREATE TABLE transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      wallet_id INTEGER NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
      amount_cents INTEGER NOT NULL,
      reason TEXT NOT NULL,
      kind TEXT NOT NULL,
      created_at INTEGER NOT NULL)''');
  await db.execute(
    'CREATE INDEX transactions_wallet ON transactions(wallet_id, created_at)',
  );
  await db.execute('''
    CREATE TABLE recurring_rules(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      wallet_id INTEGER NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
      amount_cents INTEGER NOT NULL,
      reason TEXT NOT NULL,
      period TEXT NOT NULL,
      next_run_at INTEGER NOT NULL)''');
  await db.execute(
    'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
  );
}
