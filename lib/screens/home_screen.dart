import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/arisan_provider.dart';
import '../widgets/arisan_card.dart';
import 'detail_screen.dart';
import '../utils/format_rupiah.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String search = '';
  String filter = 'Semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ArisanProvider>().loadArisan());
  }

  void _showNotif() {
    final all = context.read<ArisanProvider>().list;
    final belum = all.where((e) => !e.isPaid).toList();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pengingat 💕'),
        content: belum.isEmpty
            ? const Text('Semua arisan sudah dibayar 🎉\nKamu hebat!')
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ada ${belum.length} arisan belum bayar:'),
                  const SizedBox(height: 10),
                  ...belum.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• ${e.nama} - ${formatRp(e.nominal)} • Tiap tgl ${e.tanggalBayar}'),
                      )),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Oke, Siap!'),
          ),
        ],
      ),
    );
  }

  void _hapusArisan(BuildContext context, dynamic a) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Arisan?'),
        content: Text('Yakin hapus ${a.nama}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (a.id != null) context.read<ArisanProvider>().deleteArisan(a.id!);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Berhasil dihapus!'), backgroundColor: Colors.red),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ArisanProvider>();
    final all = provider.list;

    var filtered = all.where((e) => e.nama.toLowerCase().contains(search.toLowerCase())).toList();
    if (filter == 'Belum Bayar') filtered = filtered.where((e) => !e.isPaid).toList();
    if (filter == 'Sudah Bayar') filtered = filtered.where((e) => e.isPaid).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFE4EC),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              decoration: const BoxDecoration(color: Color(0xFFF76C8A), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
              child: Row(
                children: [
                  const Expanded(child: Text('ArisanKu', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))),
                  IconButton(
                    onPressed: _showNotif,
                    icon: const Icon(Icons.notifications, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFFFFF0F3), borderRadius: BorderRadius.circular(20)),
                child: TextField(
                  onChanged: (v) => setState(() => search = v),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search, color: Colors.grey), hintText: 'Cari nama arisan', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 14)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [_filterBtn('Semua'), const SizedBox(width: 8), _filterBtn('Belum Bayar'), const SizedBox(width: 8), _filterBtn('Sudah Bayar')]),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('Belum ada arisan 💕'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final a = filtered[i];
                        return ArisanCard(
                          arisan: a,
                          formatRp: formatRp,
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(arisan: a, isEditing: false)));
                          },
                          onTogglePaid: () => context.read<ArisanProvider>().togglePaid(a),
                          onDetail: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(arisan: a, isEditing: false)));
                          },
                          onEdit: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(arisan: a, isEditing: true)));
                          },
                          onDelete: () => _hapusArisan(context, a),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterBtn(String label) {
    final active = filter == label;
    return GestureDetector(
      onTap: () => setState(() => filter = label),
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: active ? const Color(0xFFF76C8A) : Colors.transparent, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF76C8A))), child: Text(label, style: TextStyle(color: active ? Colors.white : const Color(0xFF8E0000), fontWeight: FontWeight.bold))),
    );
  }
}