import 'package:flutter/material.dart';
import '../models/arisan.dart';

class ArisanProvider with ChangeNotifier {
  List<Arisan> _list = [];
  List<Arisan> get list => _list;

  Future<void> loadArisan() async {
    // Gak pake database dulu, biar gak error!
    notifyListeners();
  }

  Future<void> addArisan(String nama, String owner, int nominal, String tanggal, String cara) async {
    // Langsung masukin ke list, pasti muncul!
    final baru = Arisan(
      id: DateTime.now().millisecondsSinceEpoch,
      nama: nama,
      owner: owner,
      nominal: nominal,
      tanggalBayar: tanggal,
      caraBayar: cara,
    );
    _list.add(baru);
    notifyListeners();
    print('DISIMPAN: $nama - Total: ${_list.length}');
  }

  Future<void> updateArisan(int id, String nama, String owner, int nominal, String tanggal, String cara) async {
    final idx = _list.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _list[idx] = Arisan(id: id, nama: nama, owner: owner, nominal: nominal, tanggalBayar: tanggal, caraBayar: cara);
      notifyListeners();
    }
  }

  Future<void> deleteArisan(int id) async {
    _list.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}