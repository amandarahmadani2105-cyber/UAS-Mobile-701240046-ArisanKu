import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/arisan.dart';
import '../providers/arisan_provider.dart';

class DetailScreen extends StatefulWidget {
  final Arisan arisan;
  const DetailScreen({super.key, required this.arisan});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isEdit = false;
  late TextEditingController _namaController;
  late TextEditingController _ownerController;
  late TextEditingController _nominalController;
  late TextEditingController _tanggalController;
  String _caraBayar = 'Transfer';
  bool _isPaid = false;
  late Arisan _current;

  @override
  void initState() {
    super.initState();
    _current = widget.arisan;
    _namaController = TextEditingController(text: _current.nama);
    _ownerController = TextEditingController(text: _current.owner);
    _nominalController = TextEditingController(text: _current.nominal.toString());
    _tanggalController = TextEditingController(text: _current.tanggalBayar);
    _caraBayar = _current.caraBayar;
    _isPaid = _current.isPaid;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _ownerController.dispose();
    _nominalController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Arisan' : 'Detail Arisan'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        actions: [
          if (!isEdit)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => isEdit = true),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isEdit ? _buildEditForm() : _buildDetailView(),
      ),
    );
  }

  Widget _buildDetailView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Nama: ${_current.nama}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Owner: ${_current.owner}', style: const TextStyle(fontSize: 16)),
        Text('Nominal: Rp ${_current.nominal}', style: const TextStyle(fontSize: 16)),
        Text('Tanggal: ${_current.tanggalBayar}', style: const TextStyle(fontSize: 16)),
        Text('Cara Bayar: ${_current.caraBayar}', style: const TextStyle(fontSize: 16)),
        Text('Status: ${_current.isPaid ? 'Sudah Bayar ✅' : 'Belum Bayar ❌'}', style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
            onPressed: () => setState(() => isEdit = true),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            icon: const Icon(Icons.delete),
            label: const Text('Hapus'),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Hapus Arisan?'),
                  content: Text('Yakin mau hapus ${_current.nama}?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                    TextButton(
                      onPressed: () {
                        if (_current.id != null) context.read<ArisanProvider>().deleteArisan(_current.id!);
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm() {
    return ListView(
      children: [
        TextField(controller: _namaController, decoration: const InputDecoration(labelText: 'Nama Arisan', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _ownerController, decoration: const InputDecoration(labelText: 'Nama Owner', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _nominalController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nominal', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(
          controller: _tanggalController,
          readOnly: true,
          decoration: const InputDecoration(labelText: 'Tanggal Bayar', border: OutlineInputBorder()),
          onTap: () async {
            DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
            if (picked != null) _tanggalController.text = '${picked.day}-${picked.month}-${picked.year}';
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _caraBayar,
          decoration: const InputDecoration(labelText: 'Cara Bayar', border: OutlineInputBorder()),
          items: const [DropdownMenuItem(value: 'Transfer', child: Text('Transfer')), DropdownMenuItem(value: 'Cash', child: Text('Cash'))],
          onChanged: (v) => setState(() => _caraBayar = v ?? 'Transfer'),
        ),
        const SizedBox(height: 12),
        SwitchListTile(title: const Text('Sudah Bayar?'), value: _isPaid, onChanged: (v) => setState(() => _isPaid = v)),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
          onPressed: () async {
            final provider = context.read<ArisanProvider>();

            // 1. Update data utama pake fungsi lama kamu (tanpa isPaid)
            await provider.updateArisan(
              _current.id!,
              _namaController.text,
              _ownerController.text,
              int.tryParse(_nominalController.text) ?? 0,
              _tanggalController.text,
              _caraBayar,
            );

            // 2. Kalo status bayar-nya berubah, baru pake togglePaid
            if (_isPaid != _current.isPaid) {
              final temp = Arisan(
                id: _current.id,
                nama: _namaController.text,
                owner: _ownerController.text,
                nominal: int.tryParse(_nominalController.text) ?? 0,
                tanggalBayar: _tanggalController.text,
                caraBayar: _caraBayar,
                isPaid: _current.isPaid,
              );
              await provider.togglePaid(temp);
            }

            final updated = Arisan(
              id: _current.id,
              nama: _namaController.text,
              owner: _ownerController.text,
              nominal: int.tryParse(_nominalController.text) ?? 0,
              tanggalBayar: _tanggalController.text,
              caraBayar: _caraBayar,
              isPaid: _isPaid,
            );
            setState(() {
              _current = updated;
              isEdit = false;
            });
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil diedit!')));
          },
          child: const Text('Simpan Perubahan'),
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: () => setState(() => isEdit = false), child: const Text('Batal')),
      ],
    );
  }
}