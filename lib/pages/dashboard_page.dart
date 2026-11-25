import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/produk.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Produk> _listProduk = [];
  bool _isLoading = true;
  String _kategoriAktif = 'Semua';
  final List<String> _daftarKategori = ['Semua', 'Makanan', 'Minuman', 'Snack'];

  @override
  void initState() {
    super.initState();
    _muatDataProduk(_kategoriAktif);
  }

  Future<void> _muatDataProduk(String kategori) async {
    setState(() {
      _isLoading = true;
      _kategoriAktif = kategori;
    });

    try {
      // Memanggil fungsi berdasarkan kategori dari DatabaseHelper
      final produkList = await DatabaseHelper.instance.getProdukByKategori(kategori);
      setState(() {
        _listProduk = produkList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint("Error memuat produk: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard SmartKasir'),
      ),
      body: Column(
        children: [
          // Bagian Tombol Kategori Horizontal
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _daftarKategori.length,
              itemBuilder: (context, index) {
                final kategori = _daftarKategori[index];
                final isSelected = _kategoriAktif == kategori;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(kategori),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        _muatDataProduk(kategori);
                      }
                    },
                  ),
                );
              },
            ),
          ),
          
          // Bagian Daftar Produk (Grid)
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _listProduk.isEmpty
                    ? const Center(
                        child: Text('Belum ada produk pada kategori ini.'),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: _listProduk.length,
                        itemBuilder: (context, index) {
                          final produk = _listProduk[index];
                          return Card(
                            elevation: 3,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: Icon(Icons.fastfood, size: 50, color: Colors.grey),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    produk.namaProduk,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Rp ${produk.hargaJual.toStringAsFixed(0)}',
                                    style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    'Stok: ${produk.stok}',
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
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
    );
  }
}