import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import '../models/arisan.dart';

class DatabaseHelper {
  static Database? _db;
  static bool _isOpening = false;

  Future<Database?> _getDb() async {
    if (_db != null) return _db!;
    if (_isOpening) {
      // Tunggu bentar kalo lagi dibuka
      await Future.delayed(const Duration(milliseconds: 100));
      return _db;
    }
    _isOpening = true;
    try {
      var factory = databaseFactoryFfiWeb;
      _db = await factory.openDatabase(
        'arisan.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE arisan(id INTEGER PRIMARY KEY AUTOINCREMENT, nama TEXT, owner TEXT, nominal INTEGER, tanggalBayar TEXT, caraBayar TEXT, isPaid INTEGER DEFAULT 0)',
            );
          },
        ),
      );
    } catch (_) {
      _db = null;
    }
    _isOpening = false;
    return _db;
  }

  // INSERT - CEPET! Gak load semua lagi!
  Future<int> insertArisan(Arisan a) async {
    // 1. Simpan ke backup dulu (paling cepet, biar gak ilang)
    try {
      final prefs = await SharedPreferences.getInstance();
      final old = prefs.getStringList('arisan_backup') ?? [];
      old.add(jsonEncode(a.toMap()));
      await prefs.setStringList('arisan_backup', old);
    } catch (_) {}

    // 2. Baru simpan ke SQLite, gak usah ditungguin lama-lama
    try {
      final db = await _getDb();
      if (db != null) {
        await db.insert('arisan', a.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (_) {}
    return a.id ?? 0;
  }

  Future<List<Arisan>> getAllArisan() async {
    // Coba SQLite dulu
    try {
      final db = await _getDb();
      if (db != null) {
        final maps = await db.query('arisan');
        if (maps.isNotEmpty) {
          return maps.map((e) => Arisan.fromMap(e)).toList();
        }
      }
    } catch (_) {}
    // Kalo SQLite kosong / error, ambil dari backup
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList('arisan_backup') ?? [];
      return jsonList.map((e) => Arisan.fromMap(jsonDecode(e))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<int> updateArisan(Arisan a) async {
    // Update backup dulu
    try {
      final prefs = await SharedPreferences.getInstance();
      final old = prefs.getStringList('arisan_backup') ?? [];
      final list = old.map((e) => Arisan.fromMap(jsonDecode(e))).toList();
      final idx = list.indexWhere((e) => e.id == a.id);
      if (idx != -1) {
        list[idx] = a;
        await prefs.setStringList('arisan_backup', list.map((e) => jsonEncode(e.toMap())).toList());
      }
    } catch (_) {}
    // Update SQLite
    try {
      final db = await _getDb();
      if (db != null) {
        await db.update('arisan', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
      }
    } catch (_) {}
    return 1;
  }

  Future<int> deleteArisan(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final old = prefs.getStringList('arisan_backup') ?? [];
      final list = old.map((e) => Arisan.fromMap(jsonDecode(e))).toList();
      list.removeWhere((e) => e.id == id);
      await prefs.setStringList('arisan_backup', list.map((e) => jsonEncode(e.toMap())).toList());
    } catch (_) {}
    try {
      final db = await _getDb();
      if (db != null) {
        await db.delete('arisan', where: 'id = ?', whereArgs: [id]);
      }
    } catch (_) {}
    return 1;
  }
}