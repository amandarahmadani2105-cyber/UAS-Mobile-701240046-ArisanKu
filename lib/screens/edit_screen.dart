import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/arisan.dart';
import '../providers/arisan_provider.dart';

class EditScreen extends StatefulWidget {
  final Arisan arisan;
  const EditScreen({super.key, required this.arisan});
  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nama;
  late TextEditingController _owner;
  late TextEditingController _nominal;
  // Harus sama persis dengan pilihan di halaman Tambah
  static const _pilihanCara = ['Transfer', 'Cash', 'QRIS'];
  late String _cara;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.arisan.nama);
    _owner = TextEditingController(text: widget.arisan.owner);
    _nominal = TextEditingController(text: widget.arisan.nominal.toString());
    // Cara bayar yang tidak ada di daftar bikin DropdownButton error,
    // jadi dibalikin ke Transfer dulu.
    _cara = _pilihanCara.contains(widget.arisan.caraBayar) ? widget.arisan.caraBayar : 'Transfer';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Arisan'), backgroundColor: Colors.pink, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nama, decoration: const InputDecoration(labelText: 'Nama Arisan', border: OutlineInputBorder()), validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _owner, decoration: const InputDecoration(labelText: 'Owner', border: OutlineInputBorder()), validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _nominal, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nominal', border: OutlineInputBorder()), validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(value: _cara, items: _pilihanCara.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => _cara = v!), decoration: const InputDecoration(labelText: 'Cara Bayar', border: OutlineInputBorder())),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await context.read<ArisanProvider>().updateArisan(widget.arisan.id!, _nama.text, _owner.text, int.parse(_nominal.text), widget.arisan.tanggalBayar, _cara);
                      if (mounted) Navigator.pop(context);
                      if (mounted) Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}