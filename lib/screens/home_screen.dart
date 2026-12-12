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
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ArisanProvider>().loadArisan());
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<ArisanProvider>().list;
    return Scaffold(
      appBar: AppBar(title: const Text('ArisanKu'), backgroundColor: Colors.pink, foregroundColor: Colors.white),
      body: list.isEmpty
          ? const Center(child: Text('Belum ada arisan. Klik + untuk tambah!'))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final a = list[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(a.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${a.owner} • Rp ${a.nominal} • ${a.tanggalBayar} • ${a.caraBayar}'),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(arisan: a))),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => context.read<ArisanProvider>().deleteArisan(a.id!),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddScreen())),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}