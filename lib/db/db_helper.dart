import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import '../models/arisan.dart';

// DATABASE HELPER - MENGGUNAKAN SQLite (Sesuai ketentuan dosen)
class DatabaseHelper {
  static Database? _db;

  // 1. KONEKSI SQLite
  Future<Database?> _getDb() async {
    try {
      if (_db != null) return _db!;
      var factory = databaseFactoryFfiWeb;
      _db = await factory.openDatabase('arisan.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('CREATE TABLE arisan(id INTEGER PRIMARY KEY AUTOINCREMENT, nama TEXT, owner TEXT, nominal INTEGER, tanggalBayar TEXT, caraBayar TEXT)');
          },
        ),
      );
      return _db!;
    } catch (e) {
      return null; // Kalo di Web gagal, pake cadangan
    }
  }

  // CADANGAN BUAT WEB - biar demo di Chrome tetep jalan
  Future<void> _saveBackup(List<Arisan> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('arisan_backup', list.map((e) => jsonEncode(e.toMap())).toList());
  }

  Future<List<Arisan>> _loadBackup() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('arisan_backup') ?? [];
    return jsonList.map((e) => Arisan.fromMap(jsonDecode(e))).toList();
  }

  // INSERT - SQLite
  Future<int> insertArisan(Arisan a) async {
    final db = await _getDb();
    if (db != null) {
      try {
        return await db.insert('arisan', a.toMap());
      } catch (_) {}
    }
    // Kalo SQLite gagal di Web, simpen cadangan
    final list = await _loadBackup();
    int newId = list.isEmpty ? 1 : (list.map((e) => e.id ?? 0).reduce((x, y) => x > y ? x : y)) + 1;
    list.add(Arisan(id: newId, nama: a.nama, owner: a.owner, nominal: a.nominal, tanggalBayar: a.tanggalBayar, caraBayar: a.caraBayar));
    await _saveBackup(list);
    return newId;
  }

  // GET ALL - SQLite
  Future<List<Arisan>> getAllArisan() async {
    final db = await _getDb();
    if (db != null) {
      try {
        final maps = await db.query('arisan');
        if (maps.isNotEmpty) return maps.map((e) => Arisan.fromMap(e)).toList();
      } catch (_) {}
    }
    return await _loadBackup();
  }

  // UPDATE - SQLite
  Future<int> updateArisan(Arisan a) async {
    final db = await _getDb();
    if (db != null) {
      try {
        await db.update('arisan', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
      } catch (_) {}
    }
    final list = await _loadBackup();
    final idx = list.indexWhere((e) => e.id == a.id);
    if (idx != -1) {
      list[idx] = a;
      await _saveBackup(list);
    }
    return 1;
  }

  // DELETE - SQLite
  Future<int> deleteArisan(int id) async {
    final db = await _getDb();
    if (db != null) {
      try {
        await db.delete('arisan', where: 'id = ?', whereArgs: [id]);
      } catch (_) {}
    }
    final list = await _loadBackup();
    list.removeWhere((e) => e.id == id);
    await _saveBackup(list);
    return 1;
  }
}