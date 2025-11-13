// lib/features/home/add_class/add_class_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:luarsekolah_app/features/course/presentation/controllers/add_class_controller.dart';
import 'package:flutter/services.dart';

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
              inputFormatters: [CurrencyInputFormatter()],
            ),
            SizedBox(height: 16),
            _buildTextFormField(
              // <-- TAMBAHKAN FIELD INI
              controller: controller.ratingC,
              label: 'Rating Kelas',
              hint: 'e.g 4.5',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            SizedBox(height: 16),
            _buildCategorySelector(),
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
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Kategori Kelas (Bisa > 1)', style: TextStyle(fontSize: 16)),
            IconButton(
              icon: Icon(Icons.add, color: Colors.blue),
              onPressed: controller.showAddCategoryDialog,
            ),
          ],
        ),
        SizedBox(height: 8),
        // Gunakan Obx agar me-refresh saat kategori baru ditambah
        Obx(
          () => Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            children: controller.categories.map((category) {
              // Gunakan Obx lagi agar chip bisa di-update
              return Obx(() {
                final isSelected = controller.selectedCategories.contains(
                  category,
                );
                return FilterChip(
                  label: Text(category.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    controller.toggleCategorySelection(category);
                  },
                  backgroundColor: category.color.withOpacity(0.2),
                  selectedColor: category.color.withOpacity(0.8),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                  checkmarkColor: Colors.white,
                );
              });
            }).toList(),
          ),
        ),
      ],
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

// --- CLASS UNTUK FORMATTER MATA UANG ---
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // 1. Hapus semua karakter non-digit
    String newText = newValue.text.replaceAll(RegExp(r'[\D]'), '');

    if (newText.isEmpty) {
      return TextEditingValue.empty;
    }

    // 2. Ubah ke angka
    double value = double.parse(newText);

    // 3. Format pakai 'intl'
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0, // Tidak pakai desimal
    );
    String formattedText = formatter.format(value);

    // 4. Setel posisi kursor ke akhir
    return newValue.copyWith(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
