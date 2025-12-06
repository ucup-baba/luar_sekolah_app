// lib/features/home/add_class/add_class_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:luarsekolah_app/features/course/presentation/controllers/add_class_controller.dart';
import 'package:flutter/services.dart';

class AddClassPage extends GetView<AddClassController> {
  const AddClassPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Obx(
            () => Text(
              controller.isEditMode.value ? 'Edit Kelas' : 'Tambah Kelas',
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 1,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Section dengan gradient background
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.school, color: Colors.white, size: 32),
                    SizedBox(height: 8),
                    Text(
                      'Informasi Kelas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Lengkapi informasi kelas Anda',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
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
      ),
    );
  }

  FocusNode _getFocusNode(TextEditingController controller) {
    if (controller == this.controller.nameC) {
      return this.controller.nameFocusNode;
    } else if (controller == this.controller.priceC) {
      return this.controller.priceFocusNode;
    } else if (controller == this.controller.ratingC) {
      return this.controller.ratingFocusNode;
    }
    return FocusNode();
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: TextStyle(fontSize: 16),
        textInputAction: controller == this.controller.ratingC
            ? TextInputAction.done
            : TextInputAction.next,
        focusNode: _getFocusNode(controller),
        onFieldSubmitted: (_) {
          if (controller == this.controller.ratingC) {
            // Dismiss keyboard for last field
            FocusManager.instance.primaryFocus?.unfocus();
          } else {
            // Move to next field - will be handled by textInputAction
            // Just unfocus current and let next field focus
          }
        },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: TextStyle(color: Colors.grey[700]),
          hintStyle: TextStyle(color: Colors.grey[400]),
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Color(0xFF667EEA), width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kategori Kelas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFF667EEA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: Icon(Icons.add, color: Colors.white),
                  onPressed: controller.showAddCategoryDialog,
                  tooltip: 'Tambah Kategori',
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Pilih satu atau lebih kategori',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        SizedBox(height: 12),
        // Gunakan Obx agar me-refresh saat kategori baru ditambah
        Obx(
          () => Wrap(
            spacing: 10.0,
            runSpacing: 10.0,
            children: controller.categories.map((category) {
              // Gunakan Obx lagi agar chip bisa di-update
              return Obx(() {
                final isSelected = controller.selectedCategories.contains(
                  category,
                );
                return FilterChip(
                  label: Text(
                    category.name,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    controller.toggleCategorySelection(category);
                  },
                  backgroundColor: category.color.withValues(alpha: 0.15),
                  selectedColor: category.color,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[800],
                  ),
                  checkmarkColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  elevation: isSelected ? 4 : 0,
                  shadowColor: category.color.withValues(alpha: 0.3),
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
        Text(
          'Thumbnail Kelas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 12),
        GestureDetector(
          onTap: controller.pickImage,
          child: Obx(() {
            final hasImage =
                controller.thumbnailImage.value != null ||
                (controller.isEditMode.value &&
                    controller.editingClassThumbnailPath != null);
            return Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: hasImage ? Colors.transparent : Colors.grey[50],
                border: Border.all(
                  color: hasImage ? Colors.transparent : Colors.grey[300]!,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: hasImage
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _buildImageContent(),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildImageContent() {
    return Obx(() {
      // Tampilkan gambar yang dipilih (gambar baru)
      if (controller.thumbnailImage.value != null) {
        return Image.file(controller.thumbnailImage.value!, fit: BoxFit.cover);
      }
      // Tampilkan gambar lama (dari mode edit)
      if (controller.isEditMode.value &&
          controller.editingClassThumbnailPath != null) {
        return Image.file(
          File(controller.editingClassThumbnailPath!),
          fit: BoxFit.cover,
        );
      }
      // Tampilkan placeholder
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF667EEA).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_upload_outlined,
                color: Color(0xFF667EEA),
                size: 48,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Upload Foto',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Tap untuk memilih gambar',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSaveButton() {
    return Obx(
      () => Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: controller.isLoading.value
                ? [Colors.grey[400]!, Colors.grey[500]!]
                : [Color(0xFF667EEA), Color(0xFF764BA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: controller.isLoading.value
              ? null
              : [
                  BoxShadow(
                    color: Color(0xFF667EEA).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.saveClass,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: controller.isLoading.value
              ? SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () {
          // Check if there are unsaved changes
          if (controller.nameC.text.isNotEmpty ||
              controller.priceC.text.isNotEmpty ||
              controller.ratingC.text.isNotEmpty ||
              controller.selectedCategories.isNotEmpty ||
              controller.thumbnailImage.value != null) {
            Get.dialog(
              AlertDialog(
                title: Text('Konfirmasi'),
                content: Text(
                  'Ada perubahan yang belum disimpan. Yakin ingin kembali?',
                ),
                actions: [
                  TextButton(onPressed: () => Get.back(), child: Text('Batal')),
                  ElevatedButton(
                    onPressed: () {
                      Get.back(); // Close dialog
                      Get.back(); // Close page
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: Text('Ya, Kembali'),
                  ),
                ],
              ),
            );
          } else {
            Get.back();
          }
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: Color(0xFF667EEA),
          side: BorderSide(color: Color(0xFF667EEA), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.arrow_back, size: 20),
            SizedBox(width: 8),
            Text(
              'Kembali',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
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
