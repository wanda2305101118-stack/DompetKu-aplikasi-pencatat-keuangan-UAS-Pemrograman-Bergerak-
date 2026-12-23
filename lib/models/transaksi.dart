class Transaksi {
  final int? id;
  final String jenis; // 'pemasukan' | 'pengeluaran'
  final double nominal;
  final int kategoriId;
  final String? kategoriNama;
  final DateTime tanggal;
  final String? catatan;
  final String? fotoPath;
  final double? latitude;
  final double? longitude;

  const Transaksi({
    this.id,
    required this.jenis,
    required this.nominal,
    required this.kategoriId,
    this.kategoriNama,
    required this.tanggal,
    this.catatan,
    this.fotoPath,
    this.latitude,
    this.longitude,
  });

  bool get isPemasukan => jenis == 'pemasukan';

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'jenis': jenis,
        'nominal': nominal,
        'kategori_id': kategoriId,
        'tanggal': tanggal.toIso8601String().substring(0, 10),
        'catatan': catatan,
        'foto_path': fotoPath,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Transaksi.fromMap(Map<String, dynamic> m) => Transaksi(
        id: m['id'] as int?,
        jenis: m['jenis'] as String,
        nominal: (m['nominal'] as num).toDouble(),
        kategoriId: m['kategori_id'] as int,
        kategoriNama: m['kategori_nama'] as String?,
        tanggal: DateTime.parse(m['tanggal'] as String),
        catatan: m['catatan'] as String?,
        fotoPath: m['foto_path'] as String?,
        latitude: (m['latitude'] as num?)?.toDouble(),
        longitude: (m['longitude'] as num?)?.toDouble(),
      );
}
