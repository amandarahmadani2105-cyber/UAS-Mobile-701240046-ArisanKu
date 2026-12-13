import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/arisan_provider.dart';

class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ArisanProvider>().list;
    final total = all.length;
    final totalNominal = all.fold<int>(0, (sum, e) => sum + e.nominal);
    final sudah = all.where((e) => e.isPaid).length;
    final belum = all.where((e) => !e.isPaid).length;
    final listBelum = all.where((e) => !e.isPaid).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFE4EC),
      appBar: AppBar(
        title: const Text('Laporan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: const Color(0xFFF76C8A),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BARIS 1
            Row(
              children: [
                Expanded(child: _card(Icons.calendar_month, 'Total Arisan', '$total', Colors.pink)),
                const SizedBox(width: 14),
                Expanded(child: _card(Icons.money, 'Total per Bulan', formatRp(totalNominal), Colors.pink)),
              ],
            ),
            const SizedBox(height: 14),
            // BARIS 2
            Row(
              children: [
                Expanded(child: _card(Icons.check_circle, 'Sudah Bayar', '$sudah', Colors.green)),
                const SizedBox(width: 14),
                Expanded(child: _card(Icons.schedule, 'Belum Bayar', '$belum', Colors.pink)),
              ],
            ),
            const SizedBox(height: 26),
            const Text(
              'Yang Belum Bayar',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFC2185B)),
            ),
            const SizedBox(height: 14),
            if (listBelum.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: const Text('Semua sudah bayar! Kamu hebat! 🎉', style: TextStyle(fontSize: 16)),
              )
            else
              ...listBelum.map((e) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(color: Color(0xFFFFD1DC), shape: BoxShape.circle),
                          child: const Icon(Icons.group, color: Color(0xFFF76C8A), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                              Text('Owner • ${e.owner} • Tiap tgl ${e.tanggalBayar}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        Text(
                          formatRp(e.nominal),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _card(IconData icon, String label, String value, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.12), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFFFD1DC), shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
            ],
          ),
          const SizedBox(height: 14),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}