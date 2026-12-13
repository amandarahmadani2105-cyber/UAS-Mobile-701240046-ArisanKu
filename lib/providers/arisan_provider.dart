import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/arisan.dart';

class ArisanProvider with ChangeNotifier {
  List<Arisan> _list = [];
  List<Arisan> get list => _list;

  // Ubah tanggal jadi DateTime biar bisa diurutin
  // Bisa baca 2 format: 12/12/2026 DAN 2026-12-12
  DateTime _parseTanggal(String tanggal) {
    try {
      // Format 12/12/2026
      if (tanggal.contains('/')) {
        final parts = tanggal.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          return DateTime(year, month, day);
        }
      }
      // Format 2026-12-12
      if (tanggal.contains('-')) {
        return DateTime.parse(tanggal);
      }
    } catch (_) {}
    return DateTime(2100); // kalo formatnya rusak, taro paling bawah
  }

  // Urutkan: yang jatuh temponya paling dekat di atas!
  void _urutkan() {
    _list.sort((a, b) => _parseTanggal(a.tanggalBayar).compareTo(_parseTanggal(b.tanggalBayar)));
  }

  Future<void> loadArisan() async {
    try {
      _list = await DatabaseHelper().getAllArisan();
      _urutkan(); // <-- URUTIN PAS LOAD
    } catch (_) {}
    notifyListeners();
  }

  void addArisan(String nama, String owner, int nominal, String tanggal, String cara) {
    final baru = Arisan(
      id: DateTime.now().millisecondsSinceEpoch,
      nama: nama,
      owner: owner,
      nominal: nominal,
      tanggalBayar: tanggal,
      caraBayar: cara,
      isPaid: false,
    );

    _list.add(baru);
    _urutkan(); // <-- URUTIN PAS TAMBAH
    notifyListeners();

    DatabaseHelper().insertArisan(baru);
  }

  Future<void> updateArisan(int id, String nama, String owner, int nominal, String tanggal, String cara) async {
    final lama = _list.firstWhere((e) => e.id == id, orElse: () => Arisan(id: id, nama: nama, owner: owner, nominal: nominal, tanggalBayar: tanggal, caraBayar: cara));
    final updated = Arisan(id: id, nama: nama, owner: owner, nominal: nominal, tanggalBayar: tanggal, caraBayar: cara, isPaid: lama.isPaid);
    final idx = _list.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _list[idx] = updated;
      _urutkan(); // <-- URUTIN PAS EDIT
      notifyListeners();
    }
    DatabaseHelper().updateArisan(updated);
  }

  Future<void> deleteArisan(int id) async {
    _list.removeWhere((e) => e.id == id);
    notifyListeners();
    DatabaseHelper().deleteArisan(id);
  }

  Future<void> togglePaid(Arisan a) async {
    final updated = Arisan(id: a.id, nama: a.nama, owner: a.owner, nominal: a.nominal, tanggalBayar: a.tanggalBayar, caraBayar: a.caraBayar, isPaid: !a.isPaid);
    final idx = _list.indexWhere((e) => e.id == a.id);
    if (idx != -1) {
      _list[idx] = updated;
      notifyListeners();
    }
    DatabaseHelper().updateArisan(updated);
  }

  int get totalArisan => _list.length;
  int get totalNominal => _list.fold<int>(0, (sum, e) => sum + e.nominal);
  int get totalBelumBayar => _list.where((e) => !e.isPaid).length;
  int get totalSudahBayar => _list.where((e) => e.isPaid).length;
}