import 'package:firebase_auth/firebase_auth.dart';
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
  final Map<String, Map<String, int>> _memGoals = {};

  /// UID pengguna yang sedang login. Kosong kalau belum login atau
  /// Firebase belum siap. Semua data lokal dipisah per UID.
  String get _uid {
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<Database?> get database async {
    if (_useMemory) return null;
    if (_db != null) return _db;
    if (kIsWeb) {
      _useMemory = true;
      return null;
    }
    try {
      final path = p.join(await getDatabasesPath(), 'sehatku.db');
      _db = await openDatabase(path, version: 2, onCreate: (db, version) async {
        await db.execute('''CREATE TABLE health_entries (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uid TEXT NOT NULL DEFAULT '',
          type TEXT NOT NULL, title TEXT NOT NULL, amount REAL NOT NULL,
          unit TEXT NOT NULL, created_at TEXT NOT NULL
        )''');
        await db.execute('''CREATE TABLE bookings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uid TEXT NOT NULL DEFAULT '',
          consultant TEXT NOT NULL, date TEXT NOT NULL, note TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT 'Menunggu'
        )''');
        await db.execute('''CREATE TABLE goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uid TEXT NOT NULL DEFAULT '',
          water_target INTEGER NOT NULL,
          workout_target INTEGER NOT NULL
        )''');
        await db.execute('''CREATE TABLE IF NOT EXISTS profile_photo (
          uid TEXT PRIMARY KEY, photo_base64 TEXT NOT NULL
        )''');
      }, onUpgrade: (db, oldVersion, newVersion) async {
        debugPrint('Migrasi SQLite: versi $oldVersion -> $newVersion');
        if (oldVersion < 2) {
          // v1 -> v2: tambah kolom uid. Data lama diberi uid kosong,
          // lalu diklaim oleh akun yang pertama login (adoptLegacyData).
          await db.execute("ALTER TABLE health_entries ADD COLUMN uid TEXT NOT NULL DEFAULT ''");
          await db.execute("ALTER TABLE bookings ADD COLUMN uid TEXT NOT NULL DEFAULT ''");
          await db.execute("ALTER TABLE goals ADD COLUMN uid TEXT NOT NULL DEFAULT ''");
        }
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

  /// Data dari versi 1 (uid kosong) diberikan ke akun yang sedang login.
  /// Aman dipanggil berulang: kalau tidak ada data lama, tidak terjadi apa-apa.
  Future<void> adoptLegacyData() async {
    final uid = _uid;
    if (uid.isEmpty) return;
    final db = await database;
    if (db == null) return;
    await db.update('health_entries', {'uid': uid}, where: "uid = ''");
    await db.update('bookings', {'uid': uid}, where: "uid = ''");
    final own = await db.query('goals', where: 'uid = ?', whereArgs: [uid], limit: 1);
    if (own.isEmpty) {
      await db.update('goals', {'uid': uid}, where: "uid = ''");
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
          uid: _uid,
        ),
      );
      return id;
    }
    return db.insert('health_entries', {...entry.toMap(), 'uid': _uid});
  }

  Future<List<HealthEntry>> getEntries({String? type}) async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      final list = _memEntries.where((e) => e.uid == uid && (type == null || e.type == type)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }
    final rows = await db.query(
      'health_entries',
      where: type == null ? 'uid = ?' : 'uid = ? AND type = ?',
      whereArgs: type == null ? [uid] : [uid, type],
      orderBy: 'created_at DESC',
    );
    return rows.map(HealthEntry.fromMap).toList();
  }

  Future<int> deleteEntry(int id) async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      _memEntries.removeWhere((e) => e.id == id && e.uid == uid);
      return 1;
    }
    return db.delete('health_entries', where: 'id = ? AND uid = ?', whereArgs: [id, uid]);
  }

  Future<int> updateEntry(HealthEntry entry) async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      final i = _memEntries.indexWhere((e) => e.id == entry.id && e.uid == uid);
      if (i == -1) return 0;
      _memEntries[i] = HealthEntry(
        id: entry.id,
        type: entry.type,
        title: entry.title,
        amount: entry.amount,
        unit: entry.unit,
        createdAt: entry.createdAt,
        uid: uid,
      );
      return 1;
    }
    return db.update('health_entries', entry.toMap(), where: 'id = ? AND uid = ?', whereArgs: [entry.id, uid]);
  }

  Future<Map<String, Object?>> getGoals() async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      return _memGoals.putIfAbsent(uid, () => {'water_target': 2000, 'workout_target': 30});
    }
    final rows = await db.query('goals', where: 'uid = ?', whereArgs: [uid], limit: 1);
    if (rows.isNotEmpty) return rows.first;
    await db.insert('goals', {'uid': uid, 'water_target': 2000, 'workout_target': 30});
    return {'water_target': 2000, 'workout_target': 30};
  }

  Future<void> updateGoals({required int water, required int workout}) async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      _memGoals[uid] = {'water_target': water, 'workout_target': workout};
      return;
    }
    final n = await db.update('goals', {'water_target': water, 'workout_target': workout}, where: 'uid = ?', whereArgs: [uid]);
    if (n == 0) {
      await db.insert('goals', {'uid': uid, 'water_target': water, 'workout_target': workout});
    }
  }

  Future<int> addBooking({required String consultant, required String date, required String note}) async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      final id = _nextId++;
      _memBookings.insert(0, {'id': id, 'uid': uid, 'consultant': consultant, 'date': date, 'note': note, 'status': 'Menunggu'});
      return id;
    }
    return db.insert('bookings', {'uid': uid, 'consultant': consultant, 'date': date, 'note': note, 'status': 'Menunggu'});
  }

  Future<List<Map<String, Object?>>> getBookings() async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      return _memBookings.where((b) => b['uid'] == uid).toList();
    }
    return db.query('bookings', where: 'uid = ?', whereArgs: [uid], orderBy: 'date DESC');
  }

  Future<int> updateBookingNote(int id, String note) async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      final i = _memBookings.indexWhere((b) => b['id'] == id && b['uid'] == uid);
      if (i == -1) return 0;
      _memBookings[i] = {..._memBookings[i], 'note': note};
      return 1;
    }
    return db.update('bookings', {'note': note}, where: 'id = ? AND uid = ?', whereArgs: [id, uid]);
  }

  Future<int> deleteBooking(int id) async {
    final db = await database;
    final uid = _uid;
    if (db == null) {
      _memBookings.removeWhere((b) => b['id'] == id && b['uid'] == uid);
      return 1;
    }
    return db.delete('bookings', where: 'id = ? AND uid = ?', whereArgs: [id, uid]);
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
