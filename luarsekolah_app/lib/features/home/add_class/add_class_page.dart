// lib/features/home/add_class/add_class_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/home/add_class/add_class_controller.dart';
import 'package:luarsekolah_app/models/class_category_model.dart';

class AddClassPage extends GetView<AddClassController> {
  const AddClassPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () =>
              Text(controller.isEditMode.value ? 'Edit Kelas' : 'Tambah Kelas'),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Informasi Kelas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            _buildTextFormField(
              controller: controller.nameC,
              label: 'Nama Kelas',
              hint: 'e.g Marketing Communication',
            ),
            SizedBox(height: 16),
            _buildTextFormField(
              controller: controller.priceC,
              label: 'Harga Kelas',
              hint: 'e.g 1.000.000',
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            _buildCategoryDropdown(),
            SizedBox(height: 16),
            _buildImagePicker(),
            SizedBox(height: 32),
            _buildSaveButton(),
            SizedBox(height: 16),
            _buildCancelButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kategori Kelas', style: TextStyle(fontSize: 16)),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<ClassCategoryModel>(
                  value: controller.selectedCategory.value,
                  items: controller.classService.categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: category.color, size: 16),
                          SizedBox(width: 8),
                          Text(category.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: controller.onCategoryChanged,
                  decoration: InputDecoration(
                    hintText: 'Pilih Kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.add, color: Colors.blue),
                onPressed: controller.showAddCategoryDialog,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Thumbnail Kelas', style: TextStyle(fontSize: 16)),
        SizedBox(height: 8),
        GestureDetector(
          onTap: controller.pickImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Obx(() {
              // Tampilkan gambar yang dipilih (gambar baru)
              if (controller.thumbnailImage.value != null) {
                return Image.file(
                  controller.thumbnailImage.value!,
                  fit: BoxFit.cover,
                );
              }
              // Tampilkan gambar lama (dari mode edit)
              if (controller.isEditMode.value &&
                  controller.editingClassThumbnailPath != null) {
                // <-- GUNAKAN GETTER BARU
                return Image.file(
                  File(
                    controller.editingClassThumbnailPath!,
                  ), // <-- GUNAKAN GETTER BARU
                  fit: BoxFit.cover,
                );
              }
              // Tampilkan placeholder
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.upload_file, color: Colors.grey, size: 40),
                    Text('Upload Foto', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.saveClass,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal[700],
            foregroundColor: Colors.white,
          ),
          child: controller.isLoading.value
              ? CircularProgressIndicator(color: Colors.white)
              : Text('Simpan Perubahan'),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () => Get.back(),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.teal[700],
          side: BorderSide(color: Colors.teal[700]!),
        ),
        child: Text('Kembali'),
      ),
    );
  }
}
