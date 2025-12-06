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
import 'package:luarsekolah_app/features/profile/domain/usecases/get_enrolled_courses.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/get_unread_count.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/get_notifications.dart';
import 'package:luarsekolah_app/app_pages.dart';

// --- 1. UBAH JADI STATEFULWIDGET ---
class BerandaTab extends StatefulWidget {
  const BerandaTab({super.key});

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
  final GetEnrolledCoursesUseCase getEnrolledCourses = Get.find();
  final GetUnreadCountUseCase getUnreadCount = Get.find();
  final GetNotificationsUseCase getNotifications = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                shape: BoxShape.circle,
              ),
              child: Obx(() {
                final user = akunController.currentUser.value;
                final imagePath = user?.profileImagePath ?? '';

                return CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  backgroundImage: imagePath.isNotEmpty
                      ? FileImage(File(imagePath))
                      : NetworkImage(
                              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s',
                            )
                            as ImageProvider,
                );
              }),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat datang kembali!',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Obx(
                    () => Text(
                      akunController.currentUser.value?.name ?? 'Pengguna',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Obx(() {
              final unreadCount = getUnreadCount();
              return Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.notifications_outlined, color: Colors.grey[700]),
                    onPressed: () {
                      Get.toNamed(AppRoutes.notifications);
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            }),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            _buildWelcomeSection(),
            SizedBox(height: 24),

            // Banner Slider
            _buildBannerSlider(),
            SizedBox(height: 32),

            // Program dari Luarsekolah
            _buildSectionHeader(
              'Program Unggulan',
              'Temukan program terbaik untuk karirmu',
            ),
            SizedBox(height: 16),
            _buildProgramGrid(),
            SizedBox(height: 32),

            // Redeem Voucher Prakerja
            _buildRedeemVoucherCard(),
            SizedBox(height: 32),

            // Kelas Terpopuler
            _buildSectionHeader(
              'Kelas Terpopuler',
              'Pelajari skill terbaru dari expert',
            ),
            SizedBox(height: 16),
            _buildPopularClassList(),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: EdgeInsets.all(24),
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667EEA).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.waving_hand, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo!',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 16,
                      ),
                    ),
                    Obx(
                      () => Text(
                        akunController.currentUser.value?.name ?? 'Pengguna',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'Siap untuk belajar hari ini?',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // --- SEMUA FUNGSI HELPER HARUS ADA DI DALAM '_BerandaTabState' ---

  Widget _buildBannerSlider() {
    return SizedBox(
      height: 200,
      child: CarouselSlider(
        options: CarouselOptions(
          height: 200.0,
          autoPlay: true,
          enlargeCenterPage: true,
          viewportFraction: 0.9,
          autoPlayInterval: const Duration(seconds: 6),
          enlargeFactor: 0.1,
        ),
        items:
            [
              'https://luarsekolah.com/_next/image?url=https%3A%2F%2Ffile.luarsekolah.com%2Fstorage%2Flive%2Fblog%2F546-68b7f48747167.png&w=1920&q=75',
              'https://luarsekolah.com/_next/image?url=https%3A%2F%2Ffile.luarsekolah.com%2Fstorage%2Flive%2Fblog%2F533-6878b37423b0b.png&w=1920&q=75',
              'https://luarsekolah.com/_next/image?url=https%3A%2F%2Ffile.luarsekolah.com%2Fstorage%2Flive%2Fblog%2F530-685ba6011bf2f.png&w=1920&q=75',
            ].map((imageUrl) {
              return Builder(
                builder: (BuildContext context) {
                  return Container(
                    width: MediaQuery.of(context).size.width,
                    margin: EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey[200],
                                child: Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF667EEA),
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Color(0xFF667EEA).withValues(alpha: 0.1),
                                child: Center(
                                  child: Icon(
                                    Icons.school,
                                    size: 60,
                                    color: Color(0xFF667EEA),
                                  ),
                                ),
                              );
                            },
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.4),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }).toList(),
      ),
    );
  }

  Widget _buildProgramGrid() {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildProgramItem(
            Icons.work_outline,
            'Prakerja',
            LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
          ),
          _buildProgramItem(
            Icons.business_center_outlined,
            'Magang+',
            LinearGradient(colors: [Color(0xFFF093FB), Color(0xFFF5576C)]),
          ),
          _buildProgramItem(
            Icons.subscriptions_outlined,
            'Subs',
            LinearGradient(colors: [Color(0xFF4FACFE), Color(0xFF00F2FE)]),
          ),
          _buildProgramItem(
            Icons.apps_outlined,
            'Lainnya',
            LinearGradient(colors: [Color(0xFF43E97B), Color(0xFF38F9D7)]),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramItem(IconData icon, String label, Gradient gradient) {
    return GestureDetector(
      onTap: () {
        _showSafeSnackbar(
          'Program $label',
          'Fitur $label akan segera hadir.',
          backgroundColor: gradient.colors[0],
          icon: Icon(icon, color: Colors.white),
        );
      },
      child: Container(
        width: 100,
        margin: EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: gradient.colors[0].withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Helper method untuk menampilkan snackbar dengan aman
  void _showSafeSnackbar(
    String title,
    String message, {
    Color backgroundColor = Colors.blue,
    Widget? icon,
  }) {
    try {
      if (Get.context != null && Get.overlayContext != null) {
        Get.snackbar(
          title,
          message,
          backgroundColor: backgroundColor,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 2),
          icon: icon,
        );
      }
    } catch (e) {
      debugPrint('Error showing snackbar: $e');
    }
  }

  void _showRedeemVoucherDialog() {
    final voucherController = TextEditingController();
    
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFF667EEA).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.redeem, color: Color(0xFF667EEA)),
            ),
            SizedBox(width: 12),
            Text(
              'Redeem Voucher',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Masukkan kode voucher Prakerja Anda untuk mendapatkan akses kelas.',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            SizedBox(height: 16),
            TextField(
              controller: voucherController,
              decoration: InputDecoration(
                hintText: 'Masukkan kode voucher',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFF667EEA), width: 2),
                ),
                prefixIcon: Icon(Icons.confirmation_number_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal'),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton(
              onPressed: () async {
                final voucherText = voucherController.text.trim();
                Get.back();
                // Tunggu dialog tertutup sepenuhnya
                await Future.delayed(Duration(milliseconds: 300));
                if (voucherText.isNotEmpty) {
                  _showSafeSnackbar(
                    'Info',
                    'Fitur redeem voucher akan segera aktif.',
                    backgroundColor: Colors.orange,
                  );
                } else {
                  _showSafeSnackbar(
                    'Error',
                    'Silakan masukkan kode voucher.',
                    backgroundColor: Colors.red,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Redeem',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRedeemVoucherCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667EEA).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.redeem, color: Colors.white, size: 32),
            ),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Redeem Voucher Prakerja',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Kamu pengguna Prakerja? Segera redeem vouchermu sekarang juga',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        _showRedeemVoucherDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Color(0xFF667EEA),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Masukkan Voucher Prakerja',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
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

    return SizedBox(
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
    final bool isSelected = _selectedClassId == kelas.id;

    return Obx(() {
      // Cek apakah kelas sudah dibeli
      final bool isAlreadyPurchased = getEnrolledCourses().containsKey(kelas.id);

      return GestureDetector(
        onTap: () {
          setState(() {
            if (isSelected) {
              _selectedClassId = null;
            } else {
              _selectedClassId = kelas.id;
            }
          });
        },
        child: Container(
          width: 280,
          margin: EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Image.file(
                      File(kelas.thumbnailPath),
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 160,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.school,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Rating Badge
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.star, color: Colors.orange, size: 16),
                          SizedBox(width: 4),
                          Text(
                            kelas.rating.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Purchased Badge
                  if (isAlreadyPurchased)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Dimiliki',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              // Content Section
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Categories
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: kategoris.map((kat) {
                        return _buildTag(kat.name, kat.color);
                      }).toList(),
                    ),

                    SizedBox(height: 12),

                    // Title
                    Text(
                      kelas.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),

                    SizedBox(height: 8),

                    // Price
                    Text(
                      kelas.price,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF667EEA),
                      ),
                    ),

                    SizedBox(height: 16),

                    // Action Button (shown when selected)
                    if (isSelected)
                      Container(
                        width: double.infinity,
                        height: 45,
                        decoration: BoxDecoration(
                          gradient: isAlreadyPurchased
                              ? LinearGradient(
                                  colors: [Colors.grey[400]!, Colors.grey[500]!],
                                )
                              : LinearGradient(
                                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                                ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ElevatedButton(
                          onPressed: isAlreadyPurchased
                              ? null
                              : () {
                                  enrollInCourse(kelas.id);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isAlreadyPurchased) ...[
                                Icon(Icons.check_circle, color: Colors.white, size: 18),
                                SizedBox(width: 8),
                              ],
                              Text(
                                isAlreadyPurchased
                                    ? 'Anda sudah membeli kelas ini'
                                    : 'Beli Kelas Ini',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: isAlreadyPurchased ? 13 : 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // Helper untuk Tag (Kategori)
  Widget _buildTag(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
