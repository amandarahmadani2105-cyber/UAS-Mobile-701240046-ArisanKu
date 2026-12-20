import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/arisan_provider.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});
  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  String nama = '';
  Uint8List? fotoBytes;
  final namaC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      nama = p.getString('nama') ?? '';
      final f = p.getString('foto');
      if (f != null) fotoBytes = base64Decode(f);
    });
  }

  Future<void> _gantiFoto() async {
    final foto = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (foto != null) {
      final bytes = await foto.readAsBytes();
      final p = await SharedPreferences.getInstance();
      await p.setString('foto', base64Encode(bytes));
      setState(() => fotoBytes = bytes);
    }
  }

  void _editNama() {
    namaC.text = nama;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Nama'),
        content: TextField(controller: namaC, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final p = await SharedPreferences.getInstance();
              await p.setString('nama', namaC.text);
              Navigator.pop(context);
              _load();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF76C8A)),
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ArisanProvider>().list;
    final sudah = all.where((e) => e.isPaid).length;
    final belum = all.where((e) => !e.isPaid).length;

    return Scaffold(
      backgroundColor: const Color(0xFFFFE4EC),
      body: SingleChildScrollView(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10, bottom: 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFFF76C8A), Color(0xFFFF8FA3)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                  ),
                  child: Column(
                    children: [
                      const Text('Profil', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: CircleAvatar(
                              radius: 60,
                              backgroundImage: fotoBytes != null ? MemoryImage(fotoBytes!) : null,
                              child: fotoBytes == null ? const Icon(Icons.person, size: 70, color: Color(0xFFF76C8A)) : null,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _gantiFoto,
                              child: Container(
                                padding: const EdgeInsets.all(9),
                                decoration: const BoxDecoration(color: Color(0xFFF76C8A), shape: BoxShape.circle, border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 3))),
                                child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(child: Text(nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          GestureDetector(onTap: _editNama, child: const Icon(Icons.edit, size: 18, color: Color(0xFFF76C8A))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Member ArisanKu • since 2026', style: TextStyle(color: Colors.grey)),
                          const SizedBox(width: 8),
                          Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFFFD1DC), borderRadius: BorderRadius.circular(20)),
                              child: const Text('Member', style: TextStyle(color: Color(0xFFC2185B), fontSize: 12, fontWeight: FontWeight.bold))),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                            color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4))]),
                        child: Row(
                          children: [
                            Expanded(child: _stat(Icons.account_balance_wallet, 'Total Arisan', '${all.length}')),
                            _divider(),
                            Expanded(child: _stat(Icons.check_circle, 'Sudah Bayar', '$sudah')),
                            _divider(),
                            Expanded(child: _stat(Icons.schedule, 'Belum Bayar', '$belum')),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(IconData icon, String label, String value) {
    return Column(
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Color(0xFFFFD1DC), shape: BoxShape.circle), child: Icon(icon, color: const Color(0xFFF76C8A), size: 20)),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 13)),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _divider() => Container(width: 1, height: 50, color: Colors.grey.shade200);
}
