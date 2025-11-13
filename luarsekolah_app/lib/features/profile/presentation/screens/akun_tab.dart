// lib/features/home/widgets/akun_tab.dart
import 'dart:io'; // Import File
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/profile/presentation/controllers/akun_controller.dart';

class AkunTab extends GetView<AkunController> {
  const AkunTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 32),
            // --- Header Akun (Sesuai Desain Baru) ---
            Obx(() {
              // Ambil user dari controller
              final user = controller.currentUser.value;
              final imagePath = user?.profileImagePath ?? '';

              return Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: imagePath.isNotEmpty
                        ? FileImage(File(imagePath))
                        : NetworkImage(
                                'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s',
                              )
                              as ImageProvider,
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Semangat Belajarnya,',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      Text(
                        user?.name ?? 'User', // Ambil nama dari model user
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
            SizedBox(height: 24),

            OutlinedButton.icon(
              icon: Icon(Icons.menu),
              label: Text('Buka Navigasi Menu'),
              onPressed: () {
                Get.snackbar(
                  "Info",
                  "Fitur navigasi menu belum diimplementasikan.",
                );
              },
              style: OutlinedButton.styleFrom(
                minimumSize: Size(double.infinity, 44),
                foregroundColor: Colors.black,
              ),
            ),
            SizedBox(height: 24),

            // --- Judul Edit Profil (Tombol pindah ke bawah) ---
            Text(
              'Edit Profil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),

            // --- Bagian Upload Foto (Dengan Logic Edit) ---
            _buildUploadFoto(),
            SizedBox(height: 24),

            // --- Judul Informasi Kontak ---
            Text(
              'Informasi Kontak',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),

            // --- Form (Dengan Logic Edit) ---
            Obx(
              () => _buildTextFormField(
                controller: controller.nameC,
                label: 'Nama Lengkap',
                enabled: controller.isEditing.value, // <-- Dinamis
              ),
            ),
            SizedBox(height: 16),

            // --- FIX: Form Tanggal Lahir (Request 2) ---
            Obx(
              () => _buildTextFormField(
                controller: controller.tglLahirC,
                label: 'Tanggal Lahir',
                hint: 'Pilih tanggal...',
                enabled: controller.isEditing.value, // <-- Kunci #1
                readOnly: true, // <-- Kunci #2 (Selalu true)
                onTap:
                    controller
                        .isEditing
                        .value // <-- Kunci #3
                    ? () => controller.selectDate(context)
                    : null,
              ),
            ),
            SizedBox(height: 16),

            Obx(
              () => _buildDropdown(
                label: 'Jenis Kelamin',
                hint: 'Pilih jenis kelamin',
                value: controller.jenisKelamin.value,
                items: controller.listJenisKelamin,
                onChanged: controller.isEditing.value
                    ? controller.onGenderChanged
                    : null, // <-- Dinamis
              ),
            ),
            SizedBox(height: 16),

            Obx(
              () => _buildDropdown(
                label: 'Status Pekerjaan',
                hint: 'Pilih status pekerjaanmu',
                value: controller.statusPekerjaan.value,
                items: controller.listPekerjaan,
                onChanged: controller.isEditing.value
                    ? controller.onPekerjaanChanged
                    : null, // <-- Dinamis
              ),
            ),
            SizedBox(height: 16),

            Obx(
              () => _buildTextFormField(
                controller: controller.alamatC,
                label: 'Alamat Lengkap',
                hint: 'Masukkan alamat lengkap',
                maxLines: 3,
                enabled: controller.isEditing.value, // <-- Dinamis
              ),
            ),
            SizedBox(height: 32),

            // --- Tombol Edit/Simpan (Request 3) ---
            Obx(() {
              if (controller.isEditing.value) {
                // Tampilkan Tombol "Simpan Perubahan" (Hijau)
                return SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal, // Warna Hijau
                      foregroundColor: Colors.white,
                    ),
                    child: controller.isLoading.value
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Simpan Perubahan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                );
              } else {
                // Tampilkan Tombol "Edit" (Biru Outline)
                return SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: controller.toggleEditMode,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue[700], // Warna Biru
                      side: BorderSide(color: Colors.blue[700]!),
                    ),
                    child: Text(
                      'Edit',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }
            }),
          ],
        ),
      ),
    );
  }

  // Helper Widget untuk Upload Foto (Modifikasi)
  Widget _buildUploadFoto() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          // Ambil user dari controller
          final user = controller.currentUser.value;
          final imagePath = user?.profileImagePath ?? '';

          return Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: imagePath.isNotEmpty
                        ? FileImage(File(imagePath))
                        : NetworkImage(
                                'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s',
                              )
                              as ImageProvider,
                  ),
                  if (controller.isEditing.value && imagePath.isNotEmpty)
                    Positioned(
                      top: -5,
                      right: -5,
                      child: GestureDetector(
                        onTap: controller.deleteImage,
                        child: Container(
                          padding: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              // ... (sisa kode helper)
            ],
          );
        }),
        // ... (tombol upload)
      ],
    );
  }

  // (Helper _buildTextFormField dan _buildDropdown sudah di-update di atas)
  // Helper Widget untuk Form
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    bool enabled = true,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[200]!),

          // --- FIX: Beri warna latar abu-abu saat disabled ---
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  // Helper Widget untuk Dropdown
  Widget _buildDropdown({
    required String label,
    required String hint,
    String? value,
    required List<String> items,
    required void Function(String?)? onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(hint, style: TextStyle(color: Colors.grey[500])),
      onChanged: onChanged,
      items: items.map((String item) {
        return DropdownMenuItem<String>(value: item, child: Text(item));
      }).toList(),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[200]!),

          // --- FIX: Beri warna latar abu-abu saat disabled ---
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }
}
