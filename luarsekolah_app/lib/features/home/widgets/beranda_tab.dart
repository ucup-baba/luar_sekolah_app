import 'package:flutter/material.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:get/get.dart';
import '../../../service/user_service.dart';
import 'dart:io';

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
            Obx(() => CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey[200],
              backgroundImage: userService.profileImagePath.value.isNotEmpty
                  ? FileImage(File(userService.profileImagePath.value))
                  : NetworkImage('https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s') as ImageProvider,
            )),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hallo,',
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
                Obx(() => Text(
                  '${userService.name.value} 👋', // Ambil nama dari service
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                )),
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
    return Container(
      height: 220, // Sesuaikan tinggi sesuai kebutuhan
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          _buildClassCard(
            'http://1.bp.blogspot.com/-jin44yY2jgk/UPSN8FJ66JI/AAAAAAAADHA/f5CO66P4xr4/s1600/mokup-sampah.png',
            'Teknik Pemilahan dan Pengolahan Sampah',
            'Prakerja',
            'SPL',
            '4.5',
            'Rp 1.500.000',
          ),
          SizedBox(width: 15),
          _buildClassCard(
            'https://i.pinimg.com/564x/54/70/a0/5470a0863ecb88e7961b489264a2d6b4.jpg',
            'Meningkatkan Produktivitas Budidaya Tanaman Jagung untuk Petani Y',
            'Prakerja',
            'Digital', // Contoh
            '4.5',
            'Rp 1.500.000',
          ),
          SizedBox(width: 15),
          _buildClassCard(
            'https://storage.googleapis.com/tprt0ezsggqjornc7nf1wwluvgulhr/BlogImageUrl/6qHVRKykHygRq0dg.png',
            'Membuka Toko Online',
            'UMKM',
            'Digital', // Contoh
            '4.7',
            'Rp 1.200.000',
          ),
        ],
      ),
    );
  }

  Widget _buildClassCard(
    String imageUrl,
    String title,
    String tag1,
    String tag2,
    String rating,
    String price,
  ) {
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
child: Image.network(
imageUrl,
height: 100,
width: double.infinity,
fit: BoxFit.cover,
// --- TAMBAHKAN 'errorBuilder' INI ---
errorBuilder: (context, error, stackTrace) {
return Container(
height: 100,
color: Colors.grey[200],
child: Icon(
Icons.broken_image_outlined,
 color: Colors.grey[400],
),
);
},
 // --- BATAS PENAMBAHAN ---
),
),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      _buildTag(tag1, Colors.blue[100]!, Colors.blue[800]!),
                      SizedBox(width: 5),
                      _buildTag(tag2, Colors.green[100]!, Colors.green[800]!),
                    ],
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 16),
                      Text(rating, style: TextStyle(fontSize: 12)),
                      Spacer(),
                      Text(
                        price,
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

  Widget _buildTag(String text, Color bgColor, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(fontSize: 10, color: textColor)),
    );
  }
}
