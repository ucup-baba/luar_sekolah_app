// lib/features/home/widgets/akun_tab.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/home/akun_controller.dart';

class AkunTab extends GetView<AkunController> {
  const AkunTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Akun Saya', // Judul AppBar
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Bagian Buka Navigasi ---
            OutlinedButton.icon(
              icon: Icon(Icons.menu),
              label: Text('Buka Navigasi Menu'),
              onPressed: () { /* TODO: Buka Drawer */ },
              style: OutlinedButton.styleFrom(
                minimumSize: Size(double.infinity, 44),
                foregroundColor: Colors.black,
              ),
            ),
            SizedBox(height: 24),

            // --- Judul Edit Profil ---
            Text(
              'Edit Profil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),

            // --- Bagian Upload Foto ---
            _buildUploadFoto(),
            SizedBox(height: 24),

            // --- Judul Informasi Kontak ---
            Text(
              'Informasi Kontak',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            
            // --- Form ---
            _buildTextFormField(
              controller: controller.nameC,
              label: 'Nama Lengkap',
            ),
            SizedBox(height: 16),
            _buildTextFormField(
              controller: controller.tglLahirC,
              label: 'Tanggal Lahir',
              hint: '1 Januari 1945',
            ),
            SizedBox(height: 16),
            
            // Dropdown Jenis Kelamin
            Obx(() => _buildDropdown(
              label: 'Jenis Kelamin',
              hint: 'Pilih jenis kelamin',
              value: controller.jenisKelamin.value,
              items: controller.listJenisKelamin,
              onChanged: controller.onGenderChanged,
            )),
            SizedBox(height: 16),

            // Dropdown Status Pekerjaan
            Obx(() => _buildDropdown(
              label: 'Status Pekerjaan',
              hint: 'Pilih status pekerjaanmu',
              value: controller.statusPekerjaan.value,
              items: controller.listPekerjaan,
              onChanged: controller.onPekerjaanChanged,
            )),
            SizedBox(height: 16),

            _buildTextFormField(
              controller: controller.alamatC,
              label: 'Alamat Lengkap',
              hint: 'Masukkan alamat lengkap',
              maxLines: 3,
            ),
            SizedBox(height: 32),

            // --- Tombol Simpan ---
            Obx(() => SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                // Tombol akan non-aktif saat sedang loading
                onPressed: controller.isLoading.value ? null : controller.saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, // Warna hijau tosca
                  disabledBackgroundColor: Colors.grey,
                ),
                child: controller.isLoading.value
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : Text(
                        'Simpan Perubahan',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  // Helper Widget untuk Upload Foto
  Widget _buildUploadFoto() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.grey[200],
              backgroundImage: NetworkImage('https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTc-iQQykNOYqYaTDZvhrir9LEWGT8Ac2fkxA&s'),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                'Upload foto baru dengan ukuran < 1 MB, dan bertipe JPG atau PNG.',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        OutlinedButton.icon(
          icon: Icon(Icons.upload_file),
          label: Text('Upload Foto'),
          onPressed: () { /* TODO: Logika Upload Foto */ },
          style: OutlinedButton.styleFrom(foregroundColor: Colors.black),
        ),
      ],
    );
  }

  // Helper Widget untuk Form
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
    );
  }

  // Helper Widget untuk Dropdown
  Widget _buildDropdown({
    required String label,
    required String hint,
    String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(hint, style: TextStyle(color: Colors.grey[500])),
      onChanged: onChanged,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
    );
  }
}