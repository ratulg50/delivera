import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../features/orders/models/offline_order_draft.dart';

class OfflineQueueStore {
  static const _databaseName = 'delivera_offline_queue.db';
  static const _tableName = 'order_drafts';

  Future<Database> get _db async {
    final databasePath = await getDatabasesPath();
    return openDatabase(
      p.join(databasePath, _databaseName),
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            idempotency_key TEXT UNIQUE,
            amount REAL,
            latitude REAL,
            longitude REAL,
            image_path TEXT,
            assigned_to INTEGER NULL,
            synced INTEGER DEFAULT 0,
            attempts INTEGER DEFAULT 0,
            created_at TEXT
          )
        ''');
      },
    );
  }

  Future<void> enqueue(OfflineOrderDraft draft) async {
    final db = await _db;
    await db.insert(_tableName, draft.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<OfflineOrderDraft>> pendingDrafts() async {
    final db = await _db;
    final rows = await db.query(_tableName, where: 'synced = 0', orderBy: 'created_at ASC');
    return rows.map(OfflineOrderDraft.fromMap).toList();
  }

  Future<void> markSynced(String idempotencyKey) async {
    final db = await _db;
    await db.update(_tableName, {'synced': 1}, where: 'idempotency_key = ?', whereArgs: [idempotencyKey]);
  }

  Future<void> incrementAttempts(String idempotencyKey) async {
    final db = await _db;
    await db.rawUpdate(
      'UPDATE $_tableName SET attempts = attempts + 1 WHERE idempotency_key = ?',
      [idempotencyKey],
    );
  }
}