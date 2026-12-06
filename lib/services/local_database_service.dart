import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/health_entry.dart';

class LocalDatabaseService {
  LocalDatabaseService._();
  static final instance = LocalDatabaseService._();
  Database? _db;
  bool _useMemory = false;
  int _nextId = 1;
  final List<HealthEntry> _memEntries = [];
  final List<Map<String, Object?>> _memBookings = [];
  final Map<String, String> _memPhotos = {};
  int _memWaterTarget = 2000;
  int _memWorkoutTarget = 30;

  Future<Database?> get database async {
    if (_useMemory) return null;
    if (_db != null) return _db;
    if (kIsWeb) {
      _useMemory = true;
      return null;
    }
    try {
      final path = p.join(await getDatabasesPath(), 'sehatku.db');
      _db = await openDatabase(path, version: 1, onCreate: (db, version) async {
        await db.execute('''CREATE TABLE health_entries (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type TEXT NOT NULL, title TEXT NOT NULL, amount REAL NOT NULL,
          unit TEXT NOT NULL, created_at TEXT NOT NULL
        )''');
        await db.execute('''CREATE TABLE bookings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          consultant TEXT NOT NULL, date TEXT NOT NULL, note TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT 'Menunggu'
        )''');
        await db.execute('''CREATE TABLE goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT, water_target INTEGER NOT NULL,
          workout_target INTEGER NOT NULL
        )''');
        await db.execute('''CREATE TABLE IF NOT EXISTS profile_photo (
          uid TEXT PRIMARY KEY, photo_base64 TEXT NOT NULL
        )''');
        await db.insert('goals', {'water_target': 2000, 'workout_target': 30});
      }, onOpen: (db) async {
        await db.execute('''CREATE TABLE IF NOT EXISTS profile_photo (
          uid TEXT PRIMARY KEY, photo_base64 TEXT NOT NULL
        )''');
      });
      return _db;
    } catch (e) {
      debugPrint('SQLite tidak tersedia pada platform ini, memakai penyimpanan sementara: $e');
      _useMemory = true;
      return null;
    }
  }

  Future<int> addEntry(HealthEntry entry) async {
    final db = await database;
    if (db == null) {
      final id = _nextId++;
      _memEntries.insert(
        0,
        HealthEntry(
          id: id,
          type: entry.type,
          title: entry.title,
          amount: entry.amount,
          unit: entry.unit,
          createdAt: entry.createdAt,
        ),
      );
      return id;
    }
    return db.insert('health_entries', entry.toMap());
  }

  Future<List<HealthEntry>> getEntries({String? type}) async {
    final db = await database;
    if (db == null) {
      final list = type == null
          ? List<HealthEntry>.from(_memEntries)
          : _memEntries.where((e) => e.type == type).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }
    final rows = await db.query('health_entries', where: type == null ? null : 'type = ?', whereArgs: type == null ? null : [type], orderBy: 'created_at DESC');
    return rows.map(HealthEntry.fromMap).toList();
  }

  Future<int> deleteEntry(int id) async {
    final db = await database;
    if (db == null) {
      _memEntries.removeWhere((e) => e.id == id);
      return 1;
    }
    return db.delete('health_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, Object?>> getGoals() async {
    final db = await database;
    if (db == null) {
      return {'water_target': _memWaterTarget, 'workout_target': _memWorkoutTarget};
    }
    final rows = await db.query('goals', limit: 1);
    return rows.first;
  }

  Future<void> updateGoals({required int water, required int workout}) async {
    final db = await database;
    if (db == null) {
      _memWaterTarget = water;
      _memWorkoutTarget = workout;
      return;
    }
    await db.update('goals', {'water_target': water, 'workout_target': workout}, where: 'id = 1');
  }

  Future<int> addBooking({required String consultant, required String date, required String note}) async {
    final db = await database;
    if (db == null) {
      final id = _nextId++;
      _memBookings.insert(0, {'id': id, 'consultant': consultant, 'date': date, 'note': note, 'status': 'Menunggu'});
      return id;
    }
    return db.insert('bookings', {'consultant': consultant, 'date': date, 'note': note, 'status': 'Menunggu'});
  }

  Future<List<Map<String, Object?>>> getBookings() async {
    final db = await database;
    if (db == null) {
      return List<Map<String, Object?>>.from(_memBookings);
    }
    return db.query('bookings', orderBy: 'date DESC');
  }

  Future<void> saveProfilePhoto(String uid, String? base64Photo) async {
    final db = await database;
    if (db == null) {
      if (base64Photo == null || base64Photo.isEmpty) {
        _memPhotos.remove(uid);
      } else {
        _memPhotos[uid] = base64Photo;
      }
      return;
    }
    if (base64Photo == null || base64Photo.isEmpty) {
      await db.delete('profile_photo', where: 'uid = ?', whereArgs: [uid]);
    } else {
      await db.insert(
        'profile_photo',
        {'uid': uid, 'photo_base64': base64Photo},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<String?> getProfilePhoto(String uid) async {
    final db = await database;
    if (db == null) return _memPhotos[uid];
    final rows = await db.query('profile_photo', where: 'uid = ?', whereArgs: [uid], limit: 1);
    if (rows.isEmpty) return null;
    final val = rows.first['photo_base64'] as String?;
    return (val == null || val.isEmpty) ? null : val;
  }
}
