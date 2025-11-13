// lib/features/home/widgets/kelasku_tab.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/home/presentation/controllers/kelasku_controller.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
import 'package:luarsekolah_app/service/user_service.dart';

class KelaskuTab extends GetView<KelaskuController> {
  const KelaskuTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kelasku'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Obx(() {
        if (controller.myClasses.isEmpty) {
          return Center(
            child: Text(
              'Anda belum memiliki kelas.\nSilakan beli kelas terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          );
        }

        // Tampilkan daftar kelas yang dimiliki
        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: controller.myClasses.length,
          itemBuilder: (context, index) {
            final kelas = controller.myClasses[index];
            return _buildProgressCard(kelas, controller);
          },
        );
      }),
    );
  }

  Widget _buildProgressCard(ClassModel kelas, KelaskuController controller) {
    // Kita panggil UserService di sini untuk mendapatkan progres
    final UserService userService = Get.find();

    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Saat di-klik, panggil dialog slider
          controller.showProgressSlider(kelas);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.file(
                File(kelas.thumbnailPath),
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(height: 140, color: Colors.grey[200]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kelas.name,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Progres Kelas:',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 4),
                  // Obx agar progres bar & persen update real-time
                  Obx(() {
                    final progress =
                        userService.myClassProgress[kelas.id] ?? 0.0;
                    return Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.teal,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
