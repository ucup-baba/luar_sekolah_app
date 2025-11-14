// lib/features/home/widgets/beranda_tab.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';
import 'package:luarsekolah_app/features/profile/presentation/controllers/akun_controller.dart';

import 'package:luarsekolah_app/features/course/domain/usecases/get_classes.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_category_by_id.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/enroll_in_course.dart';

// --- 1. UBAH JADI STATEFULWIDGET ---
class BerandaTab extends StatefulWidget {
  const BerandaTab({Key? key}) : super(key: key);

  @override
  State<BerandaTab> createState() => _BerandaTabState();
}

// --- 2. BUAT KELAS STATE ---
class _BerandaTabState extends State<BerandaTab> {
  // --- 3. TAMBAHKAN STATE LOKAL ---
  String? _selectedClassId;

  // Ambil service di sini
  final AkunController akunController = Get.find();
  final EnrollInCourseUseCase enrollInCourse = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            // --- Update Foto Profil ---
            Obx(() {
              final user = akunController.currentUser.value;
              final imagePath = user?.profileImagePath ?? '';

              return CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey[200],
                backgroundImage: imagePath.isNotEmpty
                    ? FileImage(File(imagePath))
                    : NetworkImage(
                            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s',
                          )
                          as ImageProvider,
              );
            }),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hallo,',
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
                // --- Update Nama ---
                Obx(
                  () => Text(
                    '${akunController.currentUser.value?.name ?? 'User'} 👋',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none, color: Colors.grey[600]),
            onPressed: () {
              // TODO: Aksi notifikasi
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Slider
            _buildBannerSlider(),
            SizedBox(height: 20),

            // Program dari Luarsekolah
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Program dari Luarsekolah',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            _buildProgramGrid(),
            SizedBox(height: 20),

            // Redeem Voucher Prakerja
            _buildRedeemVoucherCard(),
            SizedBox(height: 20),

            // Kelas Terpopuler di Prakerja
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Kelas Terpopuler di Prakerja',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            _buildPopularClassList(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- SEMUA FUNGSI HELPER HARUS ADA DI DALAM '_BerandaTabState' ---

  Widget _buildBannerSlider() {
    return CarouselSlider(
      options: CarouselOptions(
        height: 180.0,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.85,
        autoPlayInterval: const Duration(seconds: 5),
      ),
      items:
          [
            'https://luarsekolah.com/_next/image?url=https%3A%2F%2Ffile.luarsekolah.com%2Fstorage%2Flive%2Fblog%2F546-68b7f48747167.png&w=1920&q=75',
            'https://luarsekolah.com/_next/image?url=https%3A%2F%2Ffile.luarsekolah.com%2Fstorage%2Flive%2Fblog%2F533-6878b37423b0b.png&w=1920&q=75',
            'https://luarsekolah.com/_next/image?url=https%3A%2F%2Ffile.luarsekolah.com%2Fstorage%2Flive%2Fblog%2F530-685ba6011bf2f.png&w=1920&q=75',
          ].map((i) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.symmetric(horizontal: 5.0),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage(i),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            );
          }).toList(),
    );
  }

  Widget _buildProgramGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildProgramItem(Icons.work, 'Prakerja'),
          _buildProgramItem(Icons.business_center, 'Magang+'),
          _buildProgramItem(Icons.subscriptions, 'Subs'),
          _buildProgramItem(Icons.apps, 'Lainnya'),
        ],
      ),
    );
  }

  Widget _buildProgramItem(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue[700], size: 28),
        ),
        SizedBox(height: 5),
        Text(label, style: TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildRedeemVoucherCard() {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.redeem, color: Colors.teal, size: 40),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Redeem Voucher Prakerjamu',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Kamu pengguna Prakerja? Segera redeem vouchermu sekarang juga',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        // TODO: Aksi Redeem Voucher
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.teal,
                        side: BorderSide(color: Colors.teal),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: Text('Masukkan Voucher Prakerja'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularClassList() {
    // Gunakan Use Cases
    final GetClassesUseCase getClasses = Get.find();
    final GetCategoryByIdUseCase getCatById = Get.find();

    return Container(
      height: 360,
      child: Obx(
        () => ListView.builder(
          // ...
          itemCount: getClasses().length, // Panggil use case
          itemBuilder: (context, index) {
            final kelas = getClasses()[index]; // Panggil use case
            final kategoris = kelas.categoryIds
                .map((id) => getCatById(id)) // Panggil use case
                .toList();
            return _buildClassCard(kelas, kategoris);
          },
        ),
      ),
    );
  }

  Widget _buildClassCard(ClassModel kelas, List<ClassCategoryModel> kategoris) {
    // Cek apakah kartu ini yang sedang dipilih
    final bool isSelected = _selectedClassId == kelas.id;

    return GestureDetector(
      onTap: () {
        // Panggil setState agar UI di-build ulang
        setState(() {
          if (isSelected) {
            _selectedClassId = null; // Jika diklik lagi, tutup
          } else {
            _selectedClassId = kelas.id; // Pilih kartu ini
          }
        });
      },
      child: Card(
        elevation: 3,
        shadowColor: Colors.grey.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.file(
                  File(kelas.thumbnailPath),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 140,
                    color: Colors.grey[200],
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: kategoris.map((kat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 5.0),
                          child: _buildTag(kat.name, kat.color),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 8),
                    Text(
                      kelas.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    _buildStarRating(kelas.rating),
                    SizedBox(height: 8),
                    Text(
                      kelas.price,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    SizedBox(height: 10),
                    // Hanya tampilkan tombol jika kartu ini 'isSelected'
                    if (isSelected)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            enrollInCourse(kelas.id);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[700],
                            foregroundColor: Colors.white,
                          ),
                          child: Text('Beli Kelas Ini'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper untuk Tag (Kategori)
  Widget _buildTag(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15), // Latar transparan
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color.withOpacity(1.0), // Teks berwarna
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Helper untuk Rating Bintang
  Widget _buildStarRating(double rating) {
    return Row(
      children: [
        Text(
          rating.toString(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.orange[800],
          ),
        ),
        SizedBox(width: 4),
        ...List.generate(5, (index) {
          return Icon(
            index < rating.floor()
                ? Icons.star
                : index < rating
                ? Icons.star_half
                : Icons.star_border,
            color: Colors.orange[400],
            size: 18,
          );
        }),
      ],
    );
  }
}
