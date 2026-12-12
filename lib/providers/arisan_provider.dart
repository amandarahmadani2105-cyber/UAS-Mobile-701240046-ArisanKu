import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/arisan.dart';

class ArisanProvider with ChangeNotifier {
  List<Arisan> _list = [];
  List<Arisan> get list => _list;

  // LOAD - Ambil dari SQLite pas awal buka app
  Future<void> loadArisan() async {
    try {
      _list = await DatabaseHelper().getAllArisan();
    } catch (_) {}
    notifyListeners();
  }

  // ADD - Cepet + Tetep SQLite
  Future<void> addArisan(
    String nama,
    String owner,
    int nominal,
    String tanggal,
    String cara,
  ) async {
    final baru = Arisan(
      id: DateTime.now().millisecondsSinceEpoch,
      nama: nama,
      owner: owner,
      nominal: nominal,
      tanggalBayar: tanggal,
      caraBayar: cara,
      isPaid: false,
    );

    // 1. Langsung munculin di layar biar cepet!
    _list.add(baru);
    notifyListeners();

    // 2. Baru simpan ke SQLite di belakang (tetep SQLite!)
    try {
      await DatabaseHelper().insertArisan(baru);
    } catch (_) {}
  }

  // UPDATE - Edit arisan
  Future<void> updateArisan(
    int id,
    String nama,
    String owner,
    int nominal,
    String tanggal,
    String cara,
  ) async {
    final lama = _list.firstWhere(
      (e) => e.id == id,
      orElse: () => Arisan(
        id: id,
        nama: nama,
        owner: owner,
        nominal: nominal,
        tanggalBayar: tanggal,
        caraBayar: cara,
      ),
    );

    final updated = Arisan(
      id: id,
      nama: nama,
      owner: owner,
      nominal: nominal,
      tanggalBayar: tanggal,
      caraBayar: cara,
      isPaid: lama.isPaid,
    );

    // 1. Update di layar dulu biar cepet!
    final idx = _list.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _list[idx] = updated;
      notifyListeners();
    }

    // 2. Baru simpan ke SQLite
    try {
      await DatabaseHelper().updateArisan(updated);
    } catch (_) {}
  }

  // DELETE - Hapus arisan
  Future<void> deleteArisan(int id) async {
    // 1. Hapus di layar dulu biar cepet!
    _list.removeWhere((e) => e.id == id);
    notifyListeners();

    // 2. Baru hapus di SQLite
    try {
      await DatabaseHelper().deleteArisan(id);
    } catch (_) {}
  }

  // TOGGLE - Ceklis Sudah / Belum Bayar + Coret
  Future<void> togglePaid(Arisan a) async {
    final updated = Arisan(
      id: a.id,
      nama: a.nama,
      owner: a.owner,
      nominal: a.nominal,
      tanggalBayar: a.tanggalBayar,
      caraBayar: a.caraBayar,
      isPaid: !a.isPaid,
    );

    // 1. Langsung ke-coret di layar!
    final idx = _list.indexWhere((e) => e.id == a.id);
    if (idx != -1) {
      _list[idx] = updated;
      notifyListeners();
    }

    // 2. Baru simpan ke SQLite
    try {
      await DatabaseHelper().updateArisan(updated);
    } catch (_) {}
  }

  // HELPER - Buat Dashboard
  int get totalArisan => _list.length;

  int get totalNominal => _list.fold<int>(0, (sum, e) => sum + e.nominal);

  int get totalBelumBayar => _list.where((e) => !e.isPaid).length;

  int get totalSudahBayar => _list.where((e) => e.isPaid).length;
}