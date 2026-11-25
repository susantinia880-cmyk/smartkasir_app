class Produk {
  final int? id;
  final String kodeProduk;
  final String namaProduk;
  final String kategori;
  final double hargaBeli;
  final double hargaJual;
  final int stok;
  final String gambarPath;
  final int diskonPersen;

  const Produk({
    this.id,
    required this.kodeProduk,
    String? namaProduk,
    String? nama,
    required this.kategori,
    required this.hargaBeli,
    required this.hargaJual,
    required this.stok,
    String? gambarPath,
    String? gambarUrl,
    this.diskonPersen = 0,
  }) : namaProduk = namaProduk ?? nama ?? 'Tanpa Nama',
       gambarPath = gambarPath ?? gambarUrl ?? '';

  // Getter kompatibilitas kode lama
  String get nama => namaProduk;
  String get gambarUrl => gambarPath;

  factory Produk.fromMap(Map<String, dynamic> map) {
    return Produk(
      id: map['id'] as int?,
      kodeProduk: map['kode_produk'] as String? ?? '',
      namaProduk: map['nama_produk'] as String? ?? map['nama'] as String? ?? 'Tanpa Nama',
      kategori: map['kategori'] as String? ?? 'Umum',
      hargaBeli: (map['harga_beli'] as num?)?.toDouble() ?? 0.0,
      hargaJual: (map['harga_jual'] as num?)?.toDouble() ?? 0.0,
      stok: map['stok'] as int? ?? 0,
      gambarPath: map['gambar_path'] as String? ?? map['gambar_url'] as String? ?? '',
      diskonPersen: map['diskon_persen'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_produk': kodeProduk,
      'nama_produk': namaProduk,
      'kategori': kategori,
      'harga_beli': hargaBeli,
      'harga_jual': hargaJual,
      'stok': stok,
      'gambar_path': gambarPath,
      'diskon_persen': diskonPersen,
    };
  }
}

// --- DATA SEEDING AWAL PRODUK BAWAAN SMARTKASIR ---
final List<Produk> produkAwalSQLite = [
  const Produk(
    kodeProduk: 'PRD-001',
    namaProduk: 'Kopi Susu Gula Aren 250ml',
    kategori: 'Minuman',
    hargaBeli: 12000,
    hargaJual: 18000,
    stok: 25,
  ),
  const Produk(
    kodeProduk: 'PRD-002',
    namaProduk: 'Nasi Goreng Spesial',
    kategori: 'Makanan',
    hargaBeli: 15000,
    hargaJual: 22000,
    stok: 15,
  ),
  const Produk(
    kodeProduk: 'PRD-003',
    namaProduk: 'Pisang Goreng Keju',
    kategori: 'Snack',
    hargaBeli: 8000,
    hargaJual: 12000,
    stok: 30,
  ),
  const Produk(
    kodeProduk: 'PRD-004',
    namaProduk: 'Es Teh Manis',
    kategori: 'Minuman',
    hargaBeli: 3000,
    hargaJual: 5000,
    stok: 50,
  ),
  const Produk(
    kodeProduk: 'PRD-005',
    namaProduk: 'Mie Ayam Bakso',
    kategori: 'Makanan',
    hargaBeli: 10000,
    hargaJual: 16000,
    stok: 20,
  ),
];