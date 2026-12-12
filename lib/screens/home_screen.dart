import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/arisan_provider.dart';
import 'add_screen.dart';
import 'detail_screen.dart';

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

  String formatRp(int n) {
    String s = n.toString();
    String out = '';
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      out = s[i] + out;
      count++;
      if (count == 3 && i != 0) { out = '.$out'; count = 0; }
    }
    return 'Rp $out';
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

  Widget _tombolTulisan(String label, Color warna, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(10)),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ArisanProvider>();
    final all = provider.list;
    final totalArisan = all.length;
    final totalPerBulan = all.fold<int>(0, (sum, e) => sum + e.nominal);
    final belumBayar = all.where((e) => !e.isPaid).length;

    var filtered = all.where((e) => e.nama.toLowerCase().contains(search.toLowerCase())).toList();
    if (filter == 'Belum Bayar') filtered = filtered.where((e) => !e.isPaid).toList();
    if (filter == 'Sudah Bayar') filtered = filtered.where((e) => e.isPaid).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFE4EC),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 50),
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
            Transform.translate(
              offset: const Offset(0, -35),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(color: const Color(0xFFFFD1DC), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.pink.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6))]),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [_topStat('Total Arisan', '$totalArisan'), _topStat('Total per Bulan', formatRp(totalPerBulan)), _topStat('Belum Bayar', '$belumBayar')],
                ),
              ),
            ),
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
                        final isPaid = a.isPaid;
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(arisan: a)));
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))]),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ===== KIRI: ISI ARISAN =====
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [Expanded(child: Text(a.nama, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, decoration: isPaid ? TextDecoration.lineThrough : null, color: isPaid ? Colors.grey : Colors.black))), Checkbox(value: isPaid, activeColor: const Color(0xFFF76C8A), onChanged: (_) => context.read<ArisanProvider>().togglePaid(a))]),
                                      Text('Owner • ${a.owner}', style: const TextStyle(fontSize: 15)),
                                      const SizedBox(height: 10),
                                      Text(formatRp(a.nominal), style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: isPaid ? Colors.grey : const Color(0xFFC62828), decoration: isPaid ? TextDecoration.lineThrough : null)),
                                      const SizedBox(height: 4),
                                      Text('Tiap tgl ${a.tanggalBayar} • ${a.caraBayar}'),
                                      const SizedBox(height: 10),
                                      isPaid ? const Text('✓ Sudah Bayar', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)) : Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFFFCDD2), borderRadius: BorderRadius.circular(10)), child: const Text('⚠️ Belum Bayar', style: TextStyle(color: Color(0xFF8E0000), fontWeight: FontWeight.bold))),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // ===== KANAN: 3 TOMBOL TULISAN AJA, KE BAWAH! =====
                                Column(
                                  children: [
                                    _tombolTulisan('DETAIL', Colors.teal, () {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(arisan: a)));
                                    }),
                                    const SizedBox(height: 8),
                                    _tombolTulisan('EDIT', Colors.blue, () {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(arisan: a)));
                                    }),
                                    const SizedBox(height: 8),
                                    _tombolTulisan('HAPUS', Colors.red, () => _hapusArisan(context, a)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddScreen())),
        backgroundColor: const Color(0xFFF76C8A),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _topStat(String label, String value) {
    return Column(children: [Text(label, style: const TextStyle(fontSize: 13)), const SizedBox(height: 6), Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF8E0000)))]);
  }

  Widget _filterBtn(String label) {
    final active = filter == label;
    return GestureDetector(
      onTap: () => setState(() => filter = label),
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: active ? const Color(0xFFF76C8A) : Colors.transparent, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF76C8A))), child: Text(label, style: TextStyle(color: active ? Colors.white : const Color(0xFF8E0000), fontWeight: FontWeight.bold))),
    );
  }
}