import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/arisan_provider.dart';
import '../utils/format_jam.dart';

class TambahScreen extends StatefulWidget {
  final VoidCallback? onSaved;
  const TambahScreen({super.key, this.onSaved});
  @override
  State<TambahScreen> createState() => _TambahScreenState();
}

class _TambahScreenState extends State<TambahScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _owner = TextEditingController();
  final _nominal = TextEditingController();
  // Default tanggal hari ini, biar tidak pernah kedaluwarsa
  String _tanggal = DateTime.now().toIso8601String().substring(0, 10);
  // Jam pengingat arisan ini
  TimeOfDay _jam = const TimeOfDay(hour: 8, minute: 0);
  String _cara = 'Transfer';

  // Notif dikirim pada detik ke-00 menit itu. Jadi memilih menit yang sedang
  // berjalan sudah terlambat, sedetik pun.
  bool _sudahLewat() {
    final d = DateTime.tryParse(_tanggal);
    if (d == null) return false;
    final waktuNotif = DateTime(d.year, d.month, d.day, _jam.hour, _jam.minute);
    return !waktuNotif.isAfter(DateTime.now());
  }

  Future<bool> _konfirmasiLewat() async {
    final jawab = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Jam Sudah Lewat'),
        content: Text(
          'Pengingat jam $_jamTampil pada $_tanggal sudah terlewat, '
          'jadi notifikasinya tidak akan dipasang.\n\n'
          'Pilih jam minimal 2 menit dari sekarang.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Ubah Jam')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan Tanpa Notif')),
        ],
      ),
    );
    return jawab ?? false;
  }

  // Bentuk yang disimpan ke database, tetap 24 jam biar notif tetap jalan
  String get _jamTeks => jam24Dari(_jam);

  // Bentuk yang dibaca user di layar, 12 jam pakai AM/PM
  String get _jamTampil => formatJam12Dari(_jam);

  // Jam sekarang, buat dibandingkan di pesan peringatan
  String get _jamSekarang {
    final n = DateTime.now();
    return formatJam12(jam24Dari(TimeOfDay(hour: n.hour, minute: n.minute)));
  }

  @override
  void dispose() {
    _nama.dispose();
    _owner.dispose();
    _nominal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Arisan'), backgroundColor: Colors.pink),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama Arisan', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _owner,
                decoration: const InputDecoration(labelText: 'Nama Owner', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Owner wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nominal,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nominal', border: OutlineInputBorder()),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Nominal wajib diisi';
                  if (int.tryParse(v) == null) return 'Harus angka';
                  if (int.parse(v) <= 0) return 'Harus > 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _cara,
                items: ['Transfer', 'Cash', 'QRIS'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _cara = v!),
                decoration: const InputDecoration(labelText: 'Cara Bayar', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text('Tanggal Bayar: $_tanggal'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
                  if (d != null) setState(() => _tanggal = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');
                },
              ),
              ListTile(
                title: Text('Jam Pengingat: $_jamTampil'),
                subtitle: _sudahLewat()
                    ? Text(
                        '⚠ Jam $_jamTampil sudah lewat (sekarang $_jamSekarang), '
                        'notif tidak akan dipasang.',
                        style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
                      )
                    : const Text('Notif H-1 dan hari-H dikirim jam ini', style: TextStyle(fontSize: 12)),
                trailing: Icon(Icons.alarm, color: _sudahLewat() ? Colors.red : null),
                onTap: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: _jam,
                    helpText: 'Jam Pengingat Arisan',
                    // Paksa 12 jam AM/PM, biar tidak tertukar pagi dan sore.
                    // Yang disimpan tetap 24 jam lewat jam24Dari().
                    builder: (ctx, child) => MediaQuery(
                      data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
                      child: child!,
                    ),
                  );
                  if (t != null) setState(() => _jam = t);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final arisanProvider = context.read<ArisanProvider>();
                      final namaArisan = _nama.text;
                      final ownerArisan = _owner.text;
                      final nominal = int.parse(_nominal.text);
                      final caraBayar = _cara;

                      // Jam yang sudah lewat tidak bisa dijadwalkan. Ditahan dulu
                      // dengan dialog, biar tidak dikira notifnya yang rusak.
                      if (_sudahLewat() && !await _konfirmasiLewat()) return;

                      // Notifikasinya diurus provider, biar ID-nya nyambung ke arisan
                      arisanProvider.addArisan(namaArisan, ownerArisan, nominal, _tanggal, caraBayar, jam: _jamTeks);

                      if (context.mounted) {
                        if (widget.onSaved != null) {
                          widget.onSaved!();
                        } else {
                          Navigator.pop(context);
                        }
                      }
                    }
                  },
                  child: const Text('Simpan', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
