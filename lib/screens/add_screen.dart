import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/arisan_provider.dart';

class AddScreen extends StatefulWidget {
  final VoidCallback? onSaved; // <- INI YANG BARU! Buat balik ke Beranda kalo dari navbar!
  const AddScreen({super.key, this.onSaved});
  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _ownerController = TextEditingController();
  final _nominalController = TextEditingController();
  final _tanggalController = TextEditingController();
  String _cara = 'Transfer';

  @override
  void dispose() {
    _namaController.dispose();
    _ownerController.dispose();
    _nominalController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  void _simpan() {
    // 1. Cek semua validator dulu
    if (!_formKey.currentState!.validate()) return;

    final nama = _namaController.text.trim();
    final owner = _ownerController.text.trim();
    final nominalText = _nominalController.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
    final tanggal = _tanggalController.text.trim();
    final nominal = int.tryParse(nominalText) ?? 0;

    context.read<ArisanProvider>().addArisan(nama, owner, nominal, tanggal, _cara);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil disimpan! 💕'), backgroundColor: Colors.green),
    );

    // 2. INI YANG DIBENERIN!
    // Kalo dibuka dari navbar, balik ke tab Beranda
    // Kalo dibuka dari tombol +, pop kayak dulu
    if (widget.onSaved != null) {
      widget.onSaved!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE4EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF76C8A),
        foregroundColor: Colors.white,
        title: const Text('Tambah Arisan', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nama Arisan', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _namaController,
                decoration: _decoration('Contoh: Arisan Keluarga'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Nama arisan wajib diisi!';
                  if (value.trim().length < 3) return 'Nama minimal 3 huruf!';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Owner / Nama Ketua', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _ownerController,
                decoration: _decoration('Contoh: Amanda'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Nama ketua wajib diisi!';
                  if (value.trim().length < 3) return 'Nama ketua minimal 3 huruf!';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Nominal (angka aja, contoh: 100000)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nominalController,
                keyboardType: TextInputType.number,
                decoration: _decoration('Contoh: 100000'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Nominal wajib diisi!';
                  final bersih = value.replaceAll(RegExp(r'[^0-9]'), '');
                  final nominal = int.tryParse(bersih);
                  if (nominal == null || nominal <= 0) return 'Nominal harus angka dan lebih dari 0!';
                  if (nominal < 10000) return 'Nominal minimal Rp 10.000!';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Tanggal Bayar', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2030));
                  if (picked != null) {
                    _tanggalController.text = '${picked.day}/${picked.month}/${picked.year}';
                  }
                },
                decoration: _decoration('Pilih tanggal'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Tanggal bayar wajib dipilih!';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Cara Bayar', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: DropdownButton<String>(
                  value: _cara,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'Transfer', child: Text('Transfer')),
                    DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                    DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                  ],
                  onChanged: (v) => setState(() => _cara = v ?? 'Transfer'),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _simpan,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF76C8A), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Simpan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}