// Satu-satunya tempat format rupiah dibuat, dipakai layar dan notifikasi.
// Contoh: 250000 -> 'Rp 250.000'
String formatRp(int n) {
  final s = n.abs().toString();
  var out = '';
  var count = 0;
  for (var i = s.length - 1; i >= 0; i--) {
    out = s[i] + out;
    count++;
    if (count == 3 && i != 0) {
      out = '.$out';
      count = 0;
    }
  }
  return n < 0 ? '-Rp $out' : 'Rp $out';
}
