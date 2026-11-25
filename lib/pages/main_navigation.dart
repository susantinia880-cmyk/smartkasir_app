import 'package:flutter/material.dart';
// Impor sesuai dengan nama file yang ada di folder pages Anda
import 'dashboard_page.dart';
import 'cart_page.dart';
import 'profil_toko_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // Daftar halaman menggunakan nama kelas yang sesuai dengan project Anda
  final List<Widget> _pages = [
    const DashboardPage(),
    CartPage(
      keranjangAwal: const [], // Berikan list kosong sebagai nilai awal
      onCheckoutSuccess: () {
        // Aksi yang dijalankan ketika checkout berhasil (bisa dikosongkan dulu)
      },
    ),      
    const Placeholder(),   // Atau halaman riwayat Anda
    const ProfilTokoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue.shade800,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.point_of_sale),
            label: 'Kasir',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business),
            label: 'Toko',
          ),
        ],
      ),
    );
  }
}