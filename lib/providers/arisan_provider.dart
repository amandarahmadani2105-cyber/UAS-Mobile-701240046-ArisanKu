import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/arisan.dart';
import '../services/notifikasi_service.dart';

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

  // Samakan notifikasi dengan data arisan sekarang.
  // Jadwal lama selalu dibatalkan dulu, baru dijadwalkan ulang kalau memang
  // masih perlu, biar tidak ada notif nyasar dari data yang sudah berubah.
  /// Mengembalikan true kalau setelah disinkron ada notifikasi yang benar-benar
  /// terpasang. False berarti memang tidak ada yang dipasang: sudah dibayar,
  /// tanggalnya rusak, atau jatuh temponya sudah lewat.
  Future<bool> _sinkronNotif(Arisan a) async {
    if (a.id == null) return false;
    try {
      await NotifikasiService.batalkan(a.id!);
      if (a.isPaid) return false; // sudah bayar, tidak usah diingatkan
      final tgl = _parseTanggal(a.tanggalBayar);
      if (tgl.year == 2100) return false; // format tanggalnya rusak
      final terpasang = await NotifikasiService.jadwalkan(
        id: a.id!,
        namaArisan: a.nama,
        owner: a.owner,
        nominal: a.nominal,
        tanggalBayar: tgl,
        jamBayar: a.jamBayar,
      );
      return terpasang > 0;
    } catch (e) {
      debugPrint('Notif gagal: $e');
      return false;
    }
  }

  /// Pasang ulang SEMUA jadwal notifikasi.
  ///
  /// Ini penting: jadwal notifikasi tidak ikut tersimpan di database, dia
  /// disimpan oleh sistem HP. Jadi jadwalnya hilang kalau app di-install ulang
  /// (termasuk tiap kali `flutter run`), HP di-restore, atau sistem
  /// membersihkannya. Tanpa dipasang ulang di sini, notifikasinya tidak pernah
  /// kembali walau datanya masih ada, dan kelihatannya seperti notif rusak.
  Future<void> sinkronSemuaNotif() async {
    for (final a in _list) {
      await _sinkronNotif(a);
    }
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
    // Pasang ulang jadwalnya, karena jadwal lama bisa hilang di luar app
    await sinkronSemuaNotif();
  }

  void addArisan(String nama, String owner, int nominal, String tanggal, String cara, {String jam = '08:00'}) {
    final baru = Arisan(
      id: DateTime.now().millisecondsSinceEpoch,
      nama: nama,
      owner: owner,
      nominal: nominal,
      tanggalBayar: tanggal,
      jamBayar: jam,
      caraBayar: cara,
      isPaid: false,
    );

    _list.add(baru);
    _urutkan(); // <-- URUTIN PAS TAMBAH
    notifyListeners();

    DatabaseHelper().insertArisan(baru);
    _sinkronNotif(baru);
  }

  Future<void> updateArisan(int id, String nama, String owner, int nominal, String tanggal, String cara, {String? jam}) async {
    final lama = _list.firstWhere((e) => e.id == id, orElse: () => Arisan(id: id, nama: nama, owner: owner, nominal: nominal, tanggalBayar: tanggal, caraBayar: cara));
    // Jam tidak dikirim berarti tetap pakai jam yang lama
    final updated = Arisan(id: id, nama: nama, owner: owner, nominal: nominal, tanggalBayar: tanggal, jamBayar: jam ?? lama.jamBayar, caraBayar: cara, isPaid: lama.isPaid);
    final idx = _list.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _list[idx] = updated;
      _urutkan(); // <-- URUTIN PAS EDIT
      notifyListeners();
    }
    DatabaseHelper().updateArisan(updated);
    await _sinkronNotif(updated);
  }

  Future<void> deleteArisan(int id) async {
    _list.removeWhere((e) => e.id == id);
    notifyListeners();
    DatabaseHelper().deleteArisan(id);
    try {
      await NotifikasiService.batalkan(id);
    } catch (e) {
      debugPrint('Notif gagal: $e');
    }
  }

  Future<void> togglePaid(Arisan a) async {
    final updated = Arisan(id: a.id, nama: a.nama, owner: a.owner, nominal: a.nominal, tanggalBayar: a.tanggalBayar, jamBayar: a.jamBayar, caraBayar: a.caraBayar, isPaid: !a.isPaid);
    final idx = _list.indexWhere((e) => e.id == a.id);
    if (idx != -1) {
      _list[idx] = updated;
      notifyListeners();
    }
    DatabaseHelper().updateArisan(updated);
    await _sinkronNotif(updated);
  }

  /// true kalau arisan ini masih punya notifikasi yang akan bunyi.
  /// Dipakai layar Edit buat memberi tahu kalau jadwalnya tidak terpasang,
  /// biar tidak dikira notifnya yang rusak.
  bool notifAkanBunyi(Arisan a) {
    if (a.isPaid) return false;
    final tgl = _parseTanggal(a.tanggalBayar);
    if (tgl.year == 2100) return false;
    final (jam, menit) = NotifikasiService.pecahJam(a.jamBayar);
    // Hari-H adalah yang paling akhir. Kalau ini pun sudah lewat,
    // H-1 pasti sudah lewat juga.
    return DateTime(tgl.year, tgl.month, tgl.day, jam, menit).isAfter(DateTime.now());
  }

  int get totalArisan => _list.length;
  int get totalNominal => _list.fold<int>(0, (sum, e) => sum + e.nominal);
  int get totalBelumBayar => _list.where((e) => !e.isPaid).length;
  int get totalSudahBayar => _list.where((e) => e.isPaid).length;
}