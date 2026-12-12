import 'package:flutter/material.dart';
import '../models/arisan.dart';
import 'edit_screen.dart';

class DetailScreen extends StatelessWidget {
  final Arisan arisan;
  const DetailScreen({super.key, required this.arisan});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(arisan.nama), backgroundColor: Colors.pink, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${arisan.nama}', style: const TextStyle(fontSize: 18)),
            Text('Owner: ${arisan.owner}', style: const TextStyle(fontSize: 18)),
            Text('Nominal: Rp ${arisan.nominal}', style: const TextStyle(fontSize: 18)),
            Text('Tanggal: ${arisan.tanggalBayar}', style: const TextStyle(fontSize: 18)),
            Text('Cara Bayar: ${arisan.caraBayar}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditScreen(arisan: arisan))),
              child: const Text('Edit'),
            ),
          ],
        ),
      ),
    );
  }
}