import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart'; // Tambahkan dependency ini
import 'package:luarsekolah_app/features/home/home_controller.dart';
// Import halaman-halaman placeholder (akan dibuat di langkah berikutnya)
import 'package:luarsekolah_app/features/home/widgets/beranda_tab.dart';
import 'package:luarsekolah_app/features/home/widgets/kelas_tab.dart';
import 'package:luarsekolah_app/features/home/widgets/kelasku_tab.dart';
import 'package:luarsekolah_app/features/home/widgets/todo_tab.dart';
import 'package:luarsekolah_app/features/home/widgets/akun_tab.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => IndexedStack(
          // Untuk menjaga state setiap tab
          index: controller.currentIndex.value,
          children: [
            BerandaTab(),
            KelasTab(),
            KelaskuTab(),
            TodoTab(), // Mengganti 'KoinLS' menjadi 'Todo'
            AkunTab(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changePage,
          type:
              BottomNavigationBarType.fixed, // Penting agar semua item terlihat
          selectedItemColor: Colors.teal, // Warna hijau tosca
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), // Atau Icons.view_list
              label: 'Kelas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.play_circle_outline), // Atau Icons.video_library
              label: 'Kelasku',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_box), // Mengganti Icons.monetization_on
              label: 'ToDo', // Mengganti 'KoinLS'
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Akun'),
          ],
        ),
      ),
    );
  }
}

// =======================================================================
// === Widget untuk Tab Beranda (Sesuai Gambar 1) ===
// =======================================================================

// Buat ini di lib/features/home/widgets/beranda_tab.dart
// (Detail kode ada di bagian "5. Membuat Halaman Placeholder")
