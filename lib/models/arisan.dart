class Arisan {
  final int? id;
  final String nama;
  final String owner;
  final int nominal;
  final String tanggalBayar;
  final String caraBayar;

  Arisan({this.id, required this.nama, required this.owner, required this.nominal, required this.tanggalBayar, required this.caraBayar});

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nama': nama,
      'owner': owner,
      'nominal': nominal,
      'tanggalBayar': tanggalBayar,
      'caraBayar': caraBayar,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Arisan.fromMap(Map<String, dynamic> map) {
    return Arisan(
      id: map['id'],
      nama: map['nama'] ?? '',
      owner: map['owner'] ?? '',
      nominal: map['nominal'] ?? 0,
      tanggalBayar: map['tanggalBayar'] ?? '',
      caraBayar: map['caraBayar'] ?? '',
    );
  }
}