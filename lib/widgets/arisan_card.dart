import 'package:flutter/material.dart';
import '../utils/format_jam.dart';

class ArisanCard extends StatelessWidget {
  final dynamic arisan;
  final String Function(int) formatRp;
  final VoidCallback onTap;
  final VoidCallback onTogglePaid;
  final VoidCallback onDetail;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ArisanCard({
    super.key,
    required this.arisan,
    required this.formatRp,
    required this.onTap,
    required this.onTogglePaid,
    required this.onDetail,
    required this.onEdit,
    required this.onDelete,
  });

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
    final isPaid = arisan.isPaid;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))]),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Expanded(child: Text(arisan.nama, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, decoration: isPaid ? TextDecoration.lineThrough : null, color: isPaid ? Colors.grey : Colors.black))), Checkbox(value: isPaid, activeColor: const Color(0xFFF76C8A), onChanged: (_) => onTogglePaid())]),
                  Text('Owner • ${arisan.owner}', style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 10),
                  Text(formatRp(arisan.nominal), style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: isPaid ? Colors.grey : const Color(0xFFC62828), decoration: isPaid ? TextDecoration.lineThrough : null)),
                  const SizedBox(height: 4),
                  Text('Tiap tgl ${arisan.tanggalBayar} jam ${formatJam12(arisan.jamBayar)} • ${arisan.caraBayar}'),
                  const SizedBox(height: 10),
                  isPaid ? const Text('✓ Sudah Bayar', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)) : Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFFFCDD2), borderRadius: BorderRadius.circular(10)), child: const Text('⚠️ Belum Bayar', style: TextStyle(color: Color(0xFF8E0000), fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                _tombolTulisan('DETAIL', Colors.teal, onDetail),
                const SizedBox(height: 8),
                _tombolTulisan('EDIT', Colors.blue, onEdit),
                const SizedBox(height: 8),
                _tombolTulisan('HAPUS', Colors.red, onDelete),
              ],
            ),
          ],
        ),
      ),
    );
  }
}