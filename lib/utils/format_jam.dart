import 'package:flutter/material.dart';

// Jam SELALU disimpan di database dalam format 24 jam 'HH:mm', karena itu yang
// dibaca NotifikasiService.pecahJam(). Yang diubah di sini cuma tampilannya,
// biar di layar kebacanya 12 jam pakai AM/PM. Jadi data lama tetap aman.

/// '17:19' -> '5:19 PM'. Kalau formatnya rusak, dianggap 08:00.
String formatJam12(String jam24) {
  final bagian = jam24.split(':');
  final jam = int.tryParse(bagian.isNotEmpty ? bagian[0] : '') ?? 8;
  final menit = int.tryParse(bagian.length > 1 ? bagian[1] : '') ?? 0;
  return _rakit(jam, menit);
}

/// TimeOfDay(17, 19) -> '5:19 PM', buat yang baru dipilih di time picker.
String formatJam12Dari(TimeOfDay t) => _rakit(t.hour, t.minute);

/// TimeOfDay(17, 19) -> '17:19', bentuk yang disimpan ke database.
String jam24Dari(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _rakit(int jam, int menit) {
  final periode = jam < 12 ? 'AM' : 'PM';
  // Jam 0 dan 12 sama-sama ditulis '12' (00:30 -> 12:30 AM, 12:30 -> 12:30 PM)
  var jam12 = jam % 12;
  if (jam12 == 0) jam12 = 12;
  return '$jam12:${menit.toString().padLeft(2, '0')} $periode';
}
