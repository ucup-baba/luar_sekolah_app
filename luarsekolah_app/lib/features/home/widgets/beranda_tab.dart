import 'package:flutter/material.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:get/get.dart';
import '../../../service/user_service.dart';
import 'dart:io';
import 'package:luarsekolah_app/models/class_model.dart'; // <-- 2. IMPORT
import 'package:luarsekolah_app/models/class_category_model.dart'; // <-- 2. IMPORT
import 'package:luarsekolah_app/service/class_service.dart';

class BerandaTab extends StatelessWidget {
  const BerandaTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final UserService userService = Get.find<UserService>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Obx(
              () => CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey[200],
                backgroundImage: userService.profileImagePath.value.isNotEmpty
                    ? FileImage(File(userService.profileImagePath.value))
                    : NetworkImage(
                            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s',
                          )
                          as ImageProvider,
              ),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hallo,',
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
                Obx(
                  () => Text(
                    '${userService.name.value} 👋', // Ambil nama dari service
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
            // sambung lagi biar gak monoton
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
    final ClassService classService = Get.find();

    return Container(
      height: 220, // Sesuaikan tinggi
      child: Obx(
        () => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          itemCount: classService.classes.length, // Ambil dari service
          itemBuilder: (context, index) {
            final kelas = classService.classes[index];
            final kategori = classService.getCategoryById(kelas.categoryId);
            return _buildClassCard(kelas, kategori); // Kirim model
          },
        ),
      ),
    );
  }

  Widget _buildClassCard(ClassModel kelas, ClassCategoryModel kategori) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Image.file(
                File(kelas.thumbnailPath), // Ambil path dari model
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(height: 100, color: Colors.grey[200]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kelas.name, // Ambil nama dari model
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 5),
                  Row(children: [_buildTag(kategori.name, kategori.color)]),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      // (Kita belum punya rating di model, bisa ditambah nanti)
                      // Icon(Icons.star, color: Colors.amber, size: 16),
                      // Text(rating, style: TextStyle(fontSize: 12)),
                      Spacer(),
                      Text(
                        kelas.price, // Ambil harga dari model
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
