import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/arisan_provider.dart';
import '../services/notifikasi_service.dart';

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
  String _tanggal = '2026-12-16';
  String _cara = 'Transfer';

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
                      final tanggalBayar = DateTime.parse(_tanggal);
                      final caraBayar = _cara;

                      arisanProvider.addArisan(namaArisan, ownerArisan, nominal, _tanggal, caraBayar);

                      try {
                        // ID DIBENERIN - PAKE % 100000 BIAR KECIL, GAK ERROR LAGI
                        final idNotif = DateTime.now().millisecondsSinceEpoch % 100000;
                        await NotifikasiService.jadwalkan(
                          id: idNotif,
                          namaArisan: namaArisan,
                          owner: ownerArisan,
                          nominal: nominal,
                          tanggalBayar: tanggalBayar,
                        );
                      } catch (e) {
                        debugPrint('Notif gagal: $e');
                      }

                      if (mounted) {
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