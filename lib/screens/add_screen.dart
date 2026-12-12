import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/arisan_provider.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});
  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _nama = TextEditingController();
  final _owner = TextEditingController();
  final _nominal = TextEditingController();
  String _tanggal = '12/12/2026';
  String _cara = 'Transfer';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Arisan'), backgroundColor: Colors.pink, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nama, decoration: const InputDecoration(labelText: 'Nama Arisan', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _owner, decoration: const InputDecoration(labelText: 'Owner', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _nominal, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nominal - angka aja, contoh: 100000', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Text('Tanggal: $_tanggal')),
              TextButton(
                onPressed: () async {
                  final p = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
                  if (p != null) setState(() => _tanggal = '${p.day}/${p.month}/${p.year}');
                },
                child: const Text('Pilih Tanggal'),
              ),
            ]),
            DropdownButtonFormField<String>(
              value: _cara,
              items: ['Transfer', 'Cash', 'QRIS'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _cara = v!),
              decoration: const InputDecoration(labelText: 'Cara Bayar', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
                onPressed: () async {
                  // Bersihin nominal - buang titik, koma, Rp, spasi!
                  String bersih = _nominal.text.replaceAll(RegExp(r'[^0-9]'), '');
                  int nominalAngka = int.tryParse(bersih) ?? 0;

                  await context.read<ArisanProvider>().addArisan(_nama.text, _owner.text, nominalAngka, _tanggal, _cara);

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('BERHASIL DISIMPAN!')));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Simpan', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}