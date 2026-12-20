import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/arisan.dart';
import '../providers/arisan_provider.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_jam.dart';

// Warna dipakai bareng dengan home & card biar nuansanya sama.
const _pink = Color(0xFFF76C8A);
const _bgPink = Color(0xFFFFE4EC);
const _merah = Color(0xFFC62828);

class DetailScreen extends StatefulWidget {
  final Arisan arisan;
  final bool isEditing;
  const DetailScreen({super.key, required this.arisan, this.isEditing = false});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // Harus sama persis dengan pilihan di halaman Tambah. Kalau ada cara bayar
  // yang tidak ada di daftar ini, DropdownButton langsung error.
  static const _pilihanCara = ['Transfer', 'Cash', 'QRIS'];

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
    isEdit = widget.isEditing;
    _namaController = TextEditingController(text: _current.nama);
    _ownerController = TextEditingController(text: _current.owner);
    _nominalController = TextEditingController(text: _current.nominal.toString());
    _tanggalController = TextEditingController(text: _current.tanggalBayar);
    // Data lama bisa berisi cara bayar yang sudah tidak ada di daftar (atau
    // kosong). Dibalikin ke Transfer biar dropdown-nya tidak error.
    _caraBayar = _pilihanCara.contains(_current.caraBayar) ? _current.caraBayar : 'Transfer';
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
      backgroundColor: _bgPink,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Arisan' : 'Detail Arisan'),
        backgroundColor: _pink,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          if (!isEdit)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => isEdit = true),
            ),
        ],
      ),
      body: isEdit ? _buildEditForm() : _buildDetailView(),
    );
  }

  // ---------- MODE DETAIL ----------

  Widget _buildDetailView() {
    final sudah = _current.isPaid;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        // Kartu utama: nama, owner, status, lalu nominalnya
        _kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _current.nama,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Owner • ${_current.owner}',
                          style: const TextStyle(fontSize: 15, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _chipStatus(sudah),
                ],
              ),
              const SizedBox(height: 18),
              const Text('Nominal Arisan', style: TextStyle(fontSize: 13, color: Colors.black54)),
              const SizedBox(height: 2),
              Text(
                formatRp(_current.nominal),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: sudah ? Colors.grey : _merah,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Kartu rincian jadwal & cara bayar
        _kartu(
          child: Column(
            children: [
              _baris(Icons.event, 'Tanggal Bayar', 'Tiap tanggal ${_current.tanggalBayar}'),
              const Divider(height: 24),
              _baris(Icons.access_time, 'Jam Pengingat', formatJam12(_current.jamBayar)),
              const Divider(height: 24),
              _baris(
                _ikonCara(_current.caraBayar),
                'Cara Bayar',
                _current.caraBayar,
              ),
              const Divider(height: 24),
              _baris(
                sudah ? Icons.check_circle : Icons.warning_amber_rounded,
                'Status Pembayaran',
                sudah ? 'Sudah dibayar' : 'Belum dibayar',
                warnaNilai: sudah ? Colors.teal : const Color(0xFF8E0000),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: _pink,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => setState(() => isEdit = true),
          icon: const Icon(Icons.edit),
          label: const Text('Edit Arisan Ini', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        const Text(
          'Halaman ini cuma buat melihat. Klik Edit kalau mau mengubah datanya.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black45, fontSize: 12, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  IconData _ikonCara(String cara) {
    switch (cara) {
      case 'Cash':
        return Icons.payments;
      case 'QRIS':
        return Icons.qr_code_2;
      default:
        return Icons.account_balance;
    }
  }

  Widget _kartu({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: child,
    );
  }

  Widget _chipStatus(bool sudah) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: sudah ? const Color(0xFFD7F2EC) : const Color(0xFFFFCDD2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        sudah ? '✓ Sudah Bayar' : '⚠️ Belum Bayar',
        style: TextStyle(
          color: sudah ? Colors.teal.shade800 : const Color(0xFF8E0000),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _baris(IconData ikon, String label, String nilai, {Color? warnaNilai}) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: _bgPink, borderRadius: BorderRadius.circular(12)),
          child: Icon(ikon, size: 20, color: _pink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 2),
              Text(
                nilai,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: warnaNilai ?? Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- MODE EDIT ----------

  Widget _buildEditForm() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        _kartu(
          child: Column(
            children: [
              TextField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Arisan', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ownerController,
                decoration: const InputDecoration(labelText: 'Nama Owner', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nominalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _tanggalController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Bayar',
                  suffixIcon: Icon(Icons.event),
                  border: OutlineInputBorder(),
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  // Formatnya harus sama dengan halaman Tambah (d/M/yyyy),
                  // kalau beda, urutan daftar dan notifikasinya jadi kacau.
                  if (picked != null) {
                    _tanggalController.text = '${picked.day}/${picked.month}/${picked.year}';
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _caraBayar,
                decoration: const InputDecoration(labelText: 'Cara Bayar', border: OutlineInputBorder()),
                items: _pilihanCara
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _caraBayar = v ?? 'Transfer'),
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: _pink,
                title: const Text('Sudah Bayar?'),
                value: _isPaid,
                onChanged: (v) => setState(() => _isPaid = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _pink,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _simpan,
          child: const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => isEdit = false),
          child: const Text('Batal', style: TextStyle(color: Colors.black54)),
        ),
      ],
    );
  }

  Future<void> _simpan() async {
    final provider = context.read<ArisanProvider>();
    final nominal = int.tryParse(_nominalController.text) ?? 0;

    await provider.updateArisan(
      _current.id!,
      _namaController.text,
      _ownerController.text,
      nominal,
      _tanggalController.text,
      _caraBayar,
    );

    if (_isPaid != _current.isPaid) {
      final temp = Arisan(
        id: _current.id,
        nama: _namaController.text,
        owner: _ownerController.text,
        nominal: nominal,
        tanggalBayar: _tanggalController.text,
        jamBayar: _current.jamBayar,
        caraBayar: _caraBayar,
        isPaid: _current.isPaid,
      );
      await provider.togglePaid(temp);
    }

    final updated = Arisan(
      id: _current.id,
      nama: _namaController.text,
      owner: _ownerController.text,
      nominal: nominal,
      tanggalBayar: _tanggalController.text,
      jamBayar: _current.jamBayar, // jam pengingat tidak diubah di sini
      caraBayar: _caraBayar,
      isPaid: _isPaid,
    );
    setState(() {
      _current = updated;
      isEdit = false;
    });
    if (!mounted) return;
    // Kalau jatuh temponya sudah lewat, notifikasinya memang tidak dipasang.
    // Dikasih tahu di sini, biar tidak dikira notifnya yang rusak.
    final adaNotif = provider.notifAkanBunyi(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          adaNotif
              ? 'Berhasil diedit!'
              : 'Berhasil diedit, tapi pengingatnya tidak dipasang karena '
                  'jadwalnya sudah lewat atau sudah ditandai lunas.',
        ),
        backgroundColor: adaNotif ? null : Colors.orange.shade800,
        duration: Duration(seconds: adaNotif ? 2 : 5),
      ),
    );
  }
}
