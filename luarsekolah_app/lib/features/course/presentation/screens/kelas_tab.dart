// lib/features/home/widgets/kelas_tab.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/presentation/controllers/kelas_controller.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';

class KelasTab extends GetView<KelasController> {
  const KelasTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Kita panggil ClassService di sini untuk mendapatkan list-nya

    return DefaultTabController(
      length: 3, // <-- 2. TENTUKAN JUMLAH TAB ANDA (ADA 3)
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          title: Text('Manajemen Kelas', style: TextStyle(color: Colors.black)),
          bottom: TabBar(
            // 3. HAPUS 'controller: null'
            tabs: [
              Tab(text: 'Kelas Terpopuler'),
              Tab(text: 'Kelas SPL'),
              Tab(text: 'Kelas Lainnya'),
            ],
            labelColor: Colors.teal[700],
            indicatorColor: Colors.teal[700],
          ),
        ),
        body: TabBarView(
          children: [
            // Konten untuk Tab 1 (Kelas Terpopuler)
            _buildClassList(), // <-- Panggil fungsi list Anda di sini
            // Konten untuk Tab 2 (Kelas SPL)
            Center(child: Text('Halaman Kelas SPL')),

            // Konten untuk Tab 3 (Kela...)
            Center(child: Text('Halaman Kelas Lainnya')),
          ],
        ),
      ),
    );
  }

  Widget _buildClassList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            icon: Icon(Icons.add, color: Colors.white),
            label: Text('Tambah Kelas', style: TextStyle(color: Colors.white)),
            onPressed: controller.goToTambahKelas,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal[700],
              minimumSize: Size(double.infinity, 44),
            ),
          ),
        ),
        Expanded(
          child: Obx(
            () => ListView.builder(
              itemCount: controller.classes.length,
              itemBuilder: (context, index) {
                final kelas = controller.classes[index];
                final kategoris = kelas.categoryIds
                    .map((id) => controller.getCategoryByIdUseCase(id))
                    .toList();
                return _buildClassCard(kelas, kategoris, context);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClassCard(
    ClassModel kelas,
    List<ClassCategoryModel> kategoris,
    BuildContext context,
  ) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(kelas.thumbnailPath),
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                // Error builder jika file terhapus
                errorBuilder: (context, error, stackTrace) =>
                    Container(width: 80, height: 80, color: Colors.grey[200]),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kelas.name,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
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
                    kelas.price,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            // Tombol More (Edit/Delete)
            PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  controller.goToEditKelas(kelas);
                } else if (value == 'delete') {
                  controller.deleteKelas(kelas.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
