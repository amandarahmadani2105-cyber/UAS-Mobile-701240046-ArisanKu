import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import '../models/arisan.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<void> _buatTabel(Database db, int v) async {
    await db.execute('CREATE TABLE arisan(id INTEGER PRIMARY KEY, nama TEXT, owner TEXT, nominal INTEGER, tanggalBayar TEXT, jamBayar TEXT DEFAULT \'08:00\', caraBayar TEXT, isPaid INTEGER DEFAULT 0)');
  }

  // Database lama (versi 1) belum punya kolom jamBayar. Ditambahkan di sini
  // supaya arisan yang sudah tersimpan tidak ikut terhapus.
  static Future<void> _upgrade(Database db, int lama, int baru) async {
    if (lama < 2) {
      await db.execute('ALTER TABLE arisan ADD COLUMN jamBayar TEXT DEFAULT \'08:00\'');
    }
  }

  Future<Database?> _getDb() async {
    if (_db != null) return _db;
    try {
      if (kIsWeb) {
        // CHROME - pake IndexedDB biar permanen
        var factory = databaseFactoryFfiWeb;
        _db = await factory.openDatabase(
          'arisan.db',
          options: OpenDatabaseOptions(
            version: 2,
            onCreate: _buatTabel,
            onUpgrade: _upgrade,
          ),
        );
      } else {
        // HP - pake SQLite HP, permanen di file
        final path = await getDatabasesPath();
        _db = await openDatabase(
          '$path/arisan.db',
          version: 2,
          onCreate: _buatTabel,
          onUpgrade: _upgrade,
        );
      }
    } catch (_) {}
    return _db;
  }

  Future<void> _saveBackup(List<Arisan> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('arisan_backup', list.map((e) => jsonEncode(e.toMap())).toList());
    } catch (_) {}
  }

  Future<List<Arisan>> _getBackup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getStringList('arisan_backup') ?? [];
      return data.map((e) => Arisan.fromMap(jsonDecode(e))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<int> insertArisan(Arisan a) async {
    final backup = await _getBackup();
    backup.add(a);
    await _saveBackup(backup);
    try {
      final db = await _getDb();
      if (db != null) await db.insert('arisan', a.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {}
    return a.id ?? 0;
  }

  Future<List<Arisan>> getAllArisan() async {
    // Coba SQLite dulu (utama)
    try {
      final db = await _getDb();
      if (db != null) {
        final maps = await db.query('arisan');
        if (maps.isNotEmpty) return maps.map((e) => Arisan.fromMap(e)).toList();
      }
    } catch (_) {}
    // Kalo kosong, ambil backup (buat Chrome)
    return await _getBackup();
  }

  Future<int> updateArisan(Arisan a) async {
    final backup = await _getBackup();
    final idx = backup.indexWhere((e) => e.id == a.id);
    if (idx != -1) {
      backup[idx] = a;
      await _saveBackup(backup);
    }
    try {
      final db = await _getDb();
      if (db != null) await db.update('arisan', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
    } catch (_) {}
    return 1;
  }

  Future<int> deleteArisan(int id) async {
    final backup = await _getBackup();
    backup.removeWhere((e) => e.id == id);
    await _saveBackup(backup);
    try {
      final db = await _getDb();
      if (db != null) await db.delete('arisan', where: 'id = ?', whereArgs: [id]);
    } catch (_) {}
    return 1;
  }
}