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
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Profil Saya',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: Colors.grey[600]),
            onPressed: () {
              Get.snackbar(
                "Info",
                "Pengaturan belum diimplementasikan.",
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header Card
            _buildProfileHeader(),
            SizedBox(height: 24),

            // Menu Options
            _buildMenuOptions(),
            SizedBox(height: 24),

            // Edit Profile Section
            _buildEditProfileSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667EEA).withOpacity(0.3),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Picture
          Obx(() {
            final user = controller.currentUser.value;
            final imagePath = user?.profileImagePath ?? '';

            return Stack(
              children: [
                Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white.withOpacity(0.9),
                    backgroundImage: imagePath.isNotEmpty
                        ? FileImage(File(imagePath))
                        : NetworkImage(
                                'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s',
                              )
                              as ImageProvider,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      color: Color(0xFF667EEA),
                      size: 20,
                    ),
                  ),
                ),
              ],
            );
          }),

          SizedBox(height: 16),

          // User Info
          Obx(() {
            final user = controller.currentUser.value;
            return Column(
              children: [
                Text(
                  user?.name ?? 'Pengguna',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Bergabung sejak hari ini',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            );
          }),

          SizedBox(height: 20),

          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('Kelas', '5'),
              _buildStatItem('Sertifikat', '3'),
              _buildStatItem('Poin', '1.2k'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuOptions() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            Icons.book_outlined,
            'Kelas Saya',
            'Lihat kelas yang sedang diikuti',
            () => Get.toNamed('/home', arguments: 2),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.check_circle_outlined,
            'Todo List',
            'Kelola tugas harian Anda',
            () => Get.toNamed('/home', arguments: 3),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.redeem_outlined,
            'Voucher Saya',
            'Lihat voucher dan promo',
            () {
              Get.snackbar("Info", "Fitur voucher belum diimplementasikan.");
            },
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.help_outline,
            'Bantuan',
            'Pusat bantuan dan FAQ',
            () {
              Get.snackbar("Info", "Pusat bantuan belum diimplementasikan.");
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFF667EEA).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Color(0xFF667EEA)),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
        ),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: Colors.grey[100],
    );
  }

  Widget _buildEditProfileSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Pribadi',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Kelola informasi profil Anda',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 24),

          // Form Fields
          Obx(
            () => _buildTextFormField(
              controller: controller.nameC,
              label: 'Nama Lengkap',
              enabled: controller.isEditing.value,
            ),
          ),
          SizedBox(height: 16),

          Obx(
            () => _buildTextFormField(
              controller: controller.tglLahirC,
              label: 'Tanggal Lahir',
              hint: 'Pilih tanggal...',
              enabled: controller.isEditing.value,
              readOnly: true,
              onTap: controller.isEditing.value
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
                  : null,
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
                  : null,
            ),
          ),
          SizedBox(height: 16),

          Obx(
            () => _buildTextFormField(
              controller: controller.alamatC,
              label: 'Alamat Lengkap',
              hint: 'Masukkan alamat lengkap',
              maxLines: 3,
              enabled: controller.isEditing.value,
            ),
          ),
          SizedBox(height: 32),

          // Action Button
          Obx(() {
            if (controller.isEditing.value) {
              return Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : controller.saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              );
            } else {
              return Container(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  icon: Icon(Icons.edit_outlined),
                  label: Text(
                    'Edit Profil',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  onPressed: controller.toggleEditMode,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Color(0xFF667EEA),
                    side: BorderSide(color: Color(0xFF667EEA)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              );
            }
          }),
        ],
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
          borderSide: BorderSide(color: Color(0xFF667EEA), width: 2.0),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        filled: true,
        fillColor: enabled ? Colors.grey[50] : Colors.grey[100],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            style: TextStyle(color: Colors.black87),
          ),
        );
      }).toList(),
      decoration: InputDecoration(
        labelText: label,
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
          borderSide: BorderSide(color: Color(0xFF667EEA), width: 2.0),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        filled: true,
        fillColor: onChanged != null ? Colors.grey[50] : Colors.grey[100],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
