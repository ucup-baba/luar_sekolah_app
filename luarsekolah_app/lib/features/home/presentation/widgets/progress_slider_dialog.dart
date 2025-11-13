// lib/features/home/widgets/progress_slider_dialog.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
import 'package:luarsekolah_app/service/user_service.dart';

class ProgressSliderDialog extends StatelessWidget {
  final ClassModel kelas;
  // Kita ambil service-nya langsung
  final UserService userService = Get.find();

  ProgressSliderDialog({Key? key, required this.kelas}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(kelas.name, maxLines: 2),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Geser untuk menyesuaikan progres kelas:"),
          SizedBox(height: 20),

          // Gunakan Obx agar slider & teks persen auto-update
          Obx(() {
            // Ambil progres terbaru dari service
            final progress = userService.myClassProgress[kelas.id] ?? 0.0;

            return Column(
              children: [
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Slider(
                  value: progress,
                  min: 0.0,
                  max: 1.0,
                  divisions: 100, // Agar pergerakan 1%
                  label: '${(progress * 100).toStringAsFixed(0)}%',
                  activeColor: Colors.teal,
                  onChanged: (newValue) {
                    // Update progres di service secara real-time
                    userService.updateProgress(kelas.id, newValue);
                  },
                ),
              ],
            );
          }),
        ],
      ),
      actions: [TextButton(onPressed: () => Get.back(), child: Text("Tutup"))],
    );
  }
}
