class Arisan {
  final int? id;
  final String nama;
  final String owner;
  final int nominal;
  final String tanggalBayar;
  // Jam pengingat arisan ini, format 'HH:mm'. Data lama tanpa jam dianggap 08:00.
  final String jamBayar;
  final String caraBayar;
  final bool isPaid;

  Arisan({this.id, required this.nama, required this.owner, required this.nominal, required this.tanggalBayar, this.jamBayar = '08:00', required this.caraBayar, this.isPaid = false});

  Map<String, dynamic> toMap() => {'id': id, 'nama': nama, 'owner': owner, 'nominal': nominal, 'tanggalBayar': tanggalBayar, 'jamBayar': jamBayar, 'caraBayar': caraBayar, 'isPaid': isPaid ? 1 : 0};

  factory Arisan.fromMap(Map<String, dynamic> m) => Arisan(
    id: m['id'] as int?,
    nama: m['nama'] ?? '',
    owner: m['owner'] ?? '',
    nominal: (m['nominal'] is int) ? m['nominal'] : int.tryParse('${m['nominal']}') ?? 0,
    tanggalBayar: m['tanggalBayar'] ?? '',
    jamBayar: (m['jamBayar'] == null || '${m['jamBayar']}'.isEmpty) ? '08:00' : '${m['jamBayar']}',
    caraBayar: m['caraBayar'] ?? '',
    isPaid: m['isPaid'] == 1 || m['isPaid'] == true,
  );
}