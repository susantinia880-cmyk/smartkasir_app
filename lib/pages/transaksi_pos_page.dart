// Layar Transaksi Kasir POS (Point of Sale) & Keranjang Belanja Dinamis SmartKasir
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/database_helper.dart';
import '../models/produk.dart';
import '../models/pelanggan.dart';
import '../models/cart_item.dart';
import '../models/transaksi.dart';

class TransaksiPosPage extends StatefulWidget {
  const TransaksiPosPage({super.key});

  @override
  State<TransaksiPosPage> createState() => TransaksiPosPageState();
}

// State dibuat publik agar bisa dipanggil muatUlang() dari MainNavigationPage
class TransaksiPosPageState extends State<TransaksiPosPage> {
  // Format mata uang Rupiah
  final _currency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  // Data Sesi Kasir & Pelanggan
  int _activeCashierId = 1;
  String _activeCashierName = 'Ahmad Kasir';
  List<Pelanggan> _daftarPelanggan = [];
  Pelanggan? _pelangganTerpilih;

  // Filter Kategori & Pencarian
  int _kategoriTerpilih = 0;
  final List<String> _kategoriList = ['Semua', 'Makanan', 'Minuman', 'Snack'];
  final _searchController = TextEditingController();
  String _keywordPencarian = '';

  // Data Produk dari SQLite
  late Future<List<Produk>> _produkFuture;

  // State Keranjang Belanja Dinamis (In-Memory Cart State)
  final Map<int, CartItem> _cart = {};

  // Perhitungan Akumulasi Keranjang
  int get _totalItemCart =>
      _cart.values.fold(0, (sum, item) => sum + item.kuantiti);
  double get _totalBelanjaCart =>
      _cart.values.fold(0.0, (sum, item) => sum + item.subtotal);

  @override
  void initState() {
    super.initState();
    _produkFuture = DatabaseHelper.instance.getAllProduk();
    _muatSesiKasirDanPelanggan();
    _muatKatalogProduk();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Dipanggil dari luar (saat tab Kasir dipilih) untuk menyegarkan stok & pelanggan
  void muatUlang() {
    _muatSesiKasirDanPelanggan();
    _muatKatalogProduk();
  }

  // Memuat data kasir aktif dari SharedPreferences dan daftar pelanggan dari SQLite
  Future<void> _muatSesiKasirDanPelanggan() async {
    final prefs = await SharedPreferences.getInstance();
    final pelangganList = await DatabaseHelper.instance.getAllPelanggan();
    if (!mounted) return;
    setState(() {
      _activeCashierId = prefs.getInt('id_kasir_aktif') ?? 1;
      _activeCashierName = prefs.getString('nama_kasir_aktif') ?? 'Ahmad Kasir';
      _daftarPelanggan = pelangganList;
      // Pastikan pelanggan terpilih masih ada di daftar terbaru
      if (_pelangganTerpilih != null) {
        final idx =
            pelangganList.indexWhere((p) => p.id == _pelangganTerpilih!.id);
        _pelangganTerpilih = idx == -1 ? null : pelangganList[idx];
      }
    });
  }

  // Memuat katalog produk dari basis data SQLite
  void _muatKatalogProduk() {
    setState(() {
      if (_keywordPencarian.isNotEmpty) {
        _produkFuture = DatabaseHelper.instance.searchProduk(_keywordPencarian);
      } else {
        _produkFuture = DatabaseHelper.instance
            .getProdukByKategori(_kategoriList[_kategoriTerpilih]);
      }
    });
  }

  // Menambahkan produk ke dalam keranjang
  void _tambahKeCart(Produk produk) {
    if (produk.stok <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stok ${produk.nama} habis!'),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      if (_cart.containsKey(produk.id)) {
        final item = _cart[produk.id]!;
        if (!item.tambahKuantiti()) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Stok tidak mencukupi! Sisa stok ${produk.nama}: ${produk.stok}'),
              backgroundColor: Colors.orange.shade800,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      } else {
        _cart[produk.id!] = CartItem(produk: produk, kuantiti: 1);
      }
    });
  }

  // Mengurangi kuantiti atau menghapus item dari keranjang
  void _kurangiDariCart(int idProduk) {
    setState(() {
      if (_cart.containsKey(idProduk)) {
        final item = _cart[idProduk]!;
        if (item.kuantiti > 1) {
          item.kurangiKuantiti();
        } else {
          _cart.remove(idProduk);
        }
      }
    });
  }

  // Menghapus item tertentu dari keranjang
  void _hapusItemCart(int idProduk) {
    setState(() {
      _cart.remove(idProduk);
    });
  }

  // Mengosongkan keranjang belanja
  void _resetCart() {
    setState(() {
      _cart.clear();
      _pelangganTerpilih = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Transaksi Kasir POS'),
        centerTitle: true,
        actions: [
          if (_cart.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Kosongkan Keranjang',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Kosongkan Keranjang?'),
                    content: const Text(
                        'Seluruh barang belanjaan di keranjang akan dihapus.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Batal')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _resetCart();
                        },
                        child: const Text('Kosongkan',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // 1. BILAH INFO SESI KASIR BERTUGAS & PILIHAN MEMBER PELANGGAN
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Row(
              children: [
                // Info Kasir Aktif
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            const Color(0xFF1E3A8A).withValues(alpha: 0.1),
                        child: const Icon(Icons.badge_outlined,
                            size: 18, color: Color(0xFF1E3A8A)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Kasir Bertugas:',
                                style: TextStyle(
                                    fontSize: 10, color: Colors.grey)),
                            Text(
                              _activeCashierName,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E3A8A)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Dropdown Pilihan Pelanggan CRM
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Pelanggan?>(
                        value: _pelangganTerpilih,
                        isExpanded: true,
                        hint: const Text('Pelanggan Umum',
                            style: TextStyle(fontSize: 12)),
                        items: [
                          const DropdownMenuItem<Pelanggan?>(
                            value: null,
                            child: Text('Pelanggan Umum',
                                style: TextStyle(fontSize: 12)),
                          ),
                          ..._daftarPelanggan.map((p) =>
                              DropdownMenuItem<Pelanggan?>(
                                value: p,
                                child: Text(
                                    '${p.namaPelanggan} (${p.kodePelanggan})',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12)),
                              )),
                        ],
                        onChanged: (val) {
                          setState(() => _pelangganTerpilih = val);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. KOTAK PENCARIAN PRODUK
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari barang atau scan SKU...',
                prefixIcon: const Icon(Icons.search,
                    size: 20, color: Color(0xFF1E3A8A)),
                suffixIcon: _keywordPencarian.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _keywordPencarian = '';
                          _muatKatalogProduk();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              onChanged: (val) {
                _keywordPencarian = val;
                _muatKatalogProduk();
              },
            ),
          ),

          // 3. FILTER KATEGORI PRODUK
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _kategoriList.length,
              itemBuilder: (context, index) {
                final isSelected = _kategoriTerpilih == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_kategoriList[index]),
                    selected: isSelected,
                    selectedColor: const Color(0xFF1E3A8A),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        _kategoriTerpilih = index;
                        _searchController.clear();
                        _keywordPencarian = '';
                        _muatKatalogProduk();
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // 4. GRID KATALOG PRODUK DARI SQLITE
          Expanded(
            child: FutureBuilder<List<Produk>>(
              future: _produkFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Terjadi kesalahan: ${snapshot.error}'));
                }
                final produkList = snapshot.data ?? [];
                if (produkList.isEmpty) {
                  return const Center(child: Text('Katalog barang kosong'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 180,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: produkList.length,
                  itemBuilder: (context, index) {
                    final p = produkList[index];
                    final inCartQty = _cart[p.id]?.kuantiti ?? 0;
                    final isOutOfStock = p.stok <= 0;

                    return Card(
                      elevation: 1,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: inCartQty > 0
                              ? const Color(0xFF1E3A8A)
                              : Colors.transparent,
                          width: inCartQty > 0 ? 1.5 : 0,
                        ),
                      ),
                      child: InkWell(
                        onTap: isOutOfStock ? null : () => _tambahKeCart(p),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Badge Kategori
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      p.kategori,
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  // Badge Jumlah di Keranjang
                                  if (inCartQty > 0)
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor:
                                          const Color(0xFF1E3A8A),
                                      child: Text(
                                        '$inCartQty',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // Nama Produk
                              Text(
                                p.nama,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(),
                              // Harga Jual
                              Text(
                                _currency.format(p.hargaJual),
                                style: const TextStyle(
                                    color: Color(0xFF1E3A8A),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              // Indikator Stok
                              Row(
                                children: [
                                  Icon(
                                    isOutOfStock
                                        ? Icons.cancel_outlined
                                        : Icons.inventory_2_outlined,
                                    size: 12,
                                    color: isOutOfStock
                                        ? Colors.red
                                        : (p.stok <= 5
                                            ? Colors.orange
                                            : Colors.green),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isOutOfStock
                                        ? 'Stok Habis'
                                        : 'Stok: ${p.stok}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isOutOfStock
                                          ? Colors.red
                                          : Colors.grey.shade700,
                                      fontWeight: isOutOfStock
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // 5. BILAH KERANJANG BAWAH (STICKY BOTTOM CART BAR)
      bottomSheet: _cart.isEmpty
          ? null
          : Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, -3)),
                ],
              ),
              child: Row(
                children: [
                  // Info Total Kuantiti & Tagihan
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$_totalItemCart item dipilih',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                        Text(
                          _currency.format(_totalBelanjaCart),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A8A)),
                        ),
                      ],
                    ),
                  ),
                  // Tombol Buka Lembar Keranjang Belanja
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.shopping_cart_checkout, size: 20),
                    label: const Text('Bayar',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: _tampilkanLembarKeranjang,
                  ),
                ],
              ),
            ),
    );
  }

  // Menampilkan Bottom Sheet Rincian Keranjang Belanja
  void _tampilkanLembarKeranjang() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 16,
                left: 16,
                right: 16,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Lembar Keranjang
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shopping_cart_outlined,
                                color: Color(0xFF1E3A8A)),
                            const SizedBox(width: 8),
                            Text(
                              'Keranjang Belanja ($_totalItemCart Item)',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const Divider(),

                    // Daftar Item Belanja di Keranjang
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _cart.values.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = _cart.values.elementAt(index);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.produk.nama,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13)),
                                      Text(
                                          '${_currency.format(item.produk.hargaJual)} x ${item.kuantiti}',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey)),
                                      Text(_currency.format(item.subtotal),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1E3A8A),
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                                // Tombol Tambah / Kurang / Hapus
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                          Icons.remove_circle_outline,
                                          color: Colors.red),
                                      onPressed: () {
                                        _kurangiDariCart(item.produk.id!);
                                        setModalState(() {});
                                        if (_cart.isEmpty) {
                                          Navigator.pop(sheetContext);
                                        }
                                      },
                                    ),
                                    Text('${item.kuantiti}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                    IconButton(
                                      icon: const Icon(
                                          Icons.add_circle_outline,
                                          color: Color(0xFF1E3A8A)),
                                      onPressed: () {
                                        _tambahKeCart(item.produk);
                                        setModalState(() {});
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.grey, size: 20),
                                      tooltip: 'Hapus Item',
                                      onPressed: () {
                                        _hapusItemCart(item.produk.id!);
                                        setModalState(() {});
                                        if (_cart.isEmpty) {
                                          Navigator.pop(sheetContext);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(),

                    // Ringkasan Total Belanja
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Tagihan Belanja:',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                        Text(_currency.format(_totalBelanjaCart),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A))),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Tombol Lanjut ke Dialog Pembayaran
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _tampilkanDialogPembayaran();
                        },
                        child: const Text('Lanjutkan Pembayaran',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Menampilkan Dialog Pembayaran Kasir (Hitung Uang Bayar & Kembalian)
  void _tampilkanDialogPembayaran() {
    final bayarController = TextEditingController();
    double nominalBayar = 0.0;
    String metodePembayaran = 'TUNAI';
    final total = _totalBelanjaCart;

    // Pecahan cepat: nominal standar + pembulatan ke atas kelipatan 50.000
    final pembulatan = ((total / 50000).ceil() * 50000).toDouble();
    final pecahanCepat = <double>{20000, 50000, 100000, 200000, pembulatan}
        .where((n) => n >= total && n != total)
        .toList()
      ..sort();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final kembali = nominalBayar - total;
            final isLunas = nominalBayar >= total;
            final isTunai = metodePembayaran == 'TUNAI';

            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Pembayaran Transaksi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Total Tagihan Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Pembayaran:',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(
                            _currency.format(total),
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A)),
                          ),
                          Text(
                              'Pelanggan: ${_pelangganTerpilih?.namaPelanggan ?? "Pelanggan Umum"}',
                              style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Pilihan Metode Bayar
                    Row(
                      children: ['TUNAI', 'QRIS', 'TRANSFER'].map((metode) {
                        final isSel = metodePembayaran == metode;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: ChoiceChip(
                              label: Text(metode,
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: isSel
                                          ? Colors.white
                                          : Colors.black87)),
                              selected: isSel,
                              selectedColor: const Color(0xFF1E3A8A),
                              onSelected: (val) {
                                if (val) {
                                  setDialogState(() {
                                    metodePembayaran = metode;
                                    if (metode != 'TUNAI') {
                                      nominalBayar = total;
                                      bayarController.text =
                                          total.toInt().toString();
                                    } else {
                                      nominalBayar = 0;
                                      bayarController.clear();
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    // Input Field Nominal Bayar (dikunci untuk non-tunai)
                    TextField(
                      controller: bayarController,
                      readOnly: !isTunai,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Nominal Uang Diterima',
                        prefixText: 'Rp ',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: (val) {
                        final parsed = double.tryParse(val) ?? 0.0;
                        setDialogState(() {
                          nominalBayar = parsed;
                        });
                      },
                    ),
                    const SizedBox(height: 8),

                    // Tombol Pecahan Cepat (hanya untuk tunai)
                    if (isTunai)
                      Wrap(
                        spacing: 6,
                        children: [
                          ActionChip(
                            label: const Text('Uang Pas',
                                style: TextStyle(fontSize: 11)),
                            onPressed: () {
                              setDialogState(() {
                                nominalBayar = total;
                                bayarController.text =
                                    total.toInt().toString();
                              });
                            },
                          ),
                          ...pecahanCepat.map((nom) {
                            return ActionChip(
                              label: Text(_currency.format(nom),
                                  style: const TextStyle(fontSize: 11)),
                              onPressed: () {
                                setDialogState(() {
                                  nominalBayar = nom;
                                  bayarController.text =
                                      nom.toInt().toString();
                                });
                              },
                            );
                          }),
                        ],
                      ),
                    const Divider(height: 24),

                    // Tampilan Kembalian
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Uang Kembalian:',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        Text(
                          isLunas
                              ? _currency.format(kembali)
                              : 'Kurang ${_currency.format(kembali.abs())}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color:
                                isLunas ? Colors.green.shade700 : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isLunas ? const Color(0xFF1E3A8A) : Colors.grey,
                  ),
                  onPressed: !isLunas
                      ? null
                      : () async {
                          Navigator.pop(ctx);
                          await _eksekusiSimpanTransaksi(
                              nominalBayar, kembali, metodePembayaran);
                        },
                  child: const Text('Selesaikan Transaksi',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Menyimpan transaksi ke SQLite dan memotong stok otomatis
  Future<void> _eksekusiSimpanTransaksi(
      double nominalBayar, double kembali, String metode) async {
    // Salin isi keranjang & data transaksi SEBELUM keranjang dikosongkan (untuk struk)
    final itemsStruk = _cart.values.toList();
    final totalBelanja = _totalBelanjaCart;
    final totalItem = _totalItemCart;
    final namaPelanggan = _pelangganTerpilih?.namaPelanggan ?? 'Pelanggan Umum';

    try {
      final nomorFaktur = await DatabaseHelper.instance.generateNomorFaktur();
      final nowStr = DateTime.now().toIso8601String();

      // Buat objek Transaksi Induk
      final trx = Transaksi(
        nomorFaktur: nomorFaktur,
        tanggalTransaksi: nowStr,
        idKaryawan: _activeCashierId,
        idPelanggan: _pelangganTerpilih?.id,
        totalItem: totalItem,
        totalBelanja: totalBelanja,
        nominalBayar: nominalBayar,
        nominalKembali: kembali,
        metodePembayaran: metode,
        statusTransaksi: 'SELESAI',
      );

      // Buat list Detail Transaksi
      final details = itemsStruk.map((item) {
        return DetailTransaksi(
          idTransaksi: 0, // Diisi otomatis oleh DatabaseHelper.simpanTransaksi
          idProduk: item.produk.id!,
          namaProduk: item.produk.nama,
          hargaSatuan: item.produk.hargaJual,
          jumlahQty: item.kuantiti,
          subtotal: item.subtotal,
        );
      }).toList();

      // Eksekusi ACID Transaction
      await DatabaseHelper.instance.simpanTransaksi(trx, details);

      // Tampilkan Dialog Struk Digital
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Expanded(child: Text('Pembayaran Berhasil!')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text('TOKO SMARTKASIR POLIBAN',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const Center(
                    child:
                        Text('Banjarmasin', style: TextStyle(fontSize: 12))),
                const SizedBox(height: 8),
                Text('No Faktur: $nomorFaktur',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12)),
                Text(
                    'Waktu: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                    style: const TextStyle(fontSize: 12)),
                Text('Kasir: $_activeCashierName',
                    style: const TextStyle(fontSize: 12)),
                Text('Pelanggan: $namaPelanggan',
                    style: const TextStyle(fontSize: 12)),
                const Divider(),
                // Daftar item belanja
                ...itemsStruk.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.produk.nama,
                                    style: const TextStyle(fontSize: 12)),
                                Text(
                                    '${item.kuantiti} x ${_currency.format(item.produk.hargaJual)}',
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Text(_currency.format(item.subtotal),
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    )),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Belanja:'),
                    Text(_currency.format(totalBelanja),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bayar ($metode):'),
                    Text(_currency.format(nominalBayar)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Kembalian:'),
                    Text(_currency.format(kembali),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A)),
              onPressed: () {
                Navigator.pop(ctx);
                _resetCart();
                _muatKatalogProduk(); // Refresh stok katalog produk
              },
              child: const Text('Selesai & Transaksi Baru',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Gagal menyimpan transaksi: $e'),
            backgroundColor: Colors.red),
      );
      // Segarkan katalog agar stok terbaru terlihat
      _muatKatalogProduk();
    }
  }
}