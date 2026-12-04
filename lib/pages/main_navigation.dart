// Mengimpor pustaka dasar antarmuka Flutter Material 3
import 'package:flutter/material.dart';

// Tab 0: Beranda & Katalog Produk (Modul M11)
import 'dashboard_page.dart';
// Tab 1: Transaksi Kasir POS & Keranjang Belanja (Modul M14)
import 'transaksi_pos_page.dart';
// Tab 2: Riwayat Penjualan & Laporan Omzet (Modul M14)
import 'riwayat_transaksi_page.dart';
// Tab 3: Profil Toko & Kelola Staf Karyawan (Modul M12)
import 'profil_toko_page.dart';

// Widget berstatus untuk mengelola kerangka navigasi bawah (BottomNavigationBar)
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  // Indeks tab yang sedang aktif (default: 0 = Beranda)
  int _currentIndex = 0;

  // Kunci untuk memanggil muatUlang() pada halaman Beranda, POS, dan Riwayat
  final GlobalKey<DashboardPageState> _berandaKey =
      GlobalKey<DashboardPageState>();
  final GlobalKey<TransaksiPosPageState> _posKey =
      GlobalKey<TransaksiPosPageState>();
  final GlobalKey<RiwayatTransaksiPageState> _riwayatKey =
      GlobalKey<RiwayatTransaksiPageState>();

  late final List<Widget> _pages = [
    // Indeks 0: Beranda
    DashboardPage(key: _berandaKey),
    // Indeks 1: Kasir POS
    TransaksiPosPage(key: _posKey),
    // Indeks 2: Riwayat
    RiwayatTransaksiPage(key: _riwayatKey),
    // Indeks 3: Toko
    const ProfilTokoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga state setiap tab, sehingga isi keranjang
      // tidak hilang saat pengguna berpindah tab
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
            // Segarkan data saat tab dipilih (stok produk & laporan omzet)
            if (index == 0) _berandaKey.currentState?.muatUlang();
            if (index == 1) _posKey.currentState?.muatUlang();
            if (index == 2) _riwayatKey.currentState?.muatUlang();
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1E3A8A),
          unselectedItemColor: Colors.grey.shade500,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              activeIcon: Icon(Icons.shopping_cart),
              label: 'Kasir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.store_outlined),
              activeIcon: Icon(Icons.store),
              label: 'Toko',
            ),
          ],
        ),
      ),
    );
  }
}