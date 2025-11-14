// lib/features/home/presentation/widgets/progress_slider_dialog.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// Import model dari 'course'
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
// Import Use Case dari 'profile'
import 'package:luarsekolah_app/features/profile/domain/usecases/get_enrolled_courses.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_course_progress.dart';

class ProgressSliderDialog extends StatelessWidget {
  final ClassModel kelas;

  // --- 1. GANTI SERVICE DENGAN USE CASE ---
  final GetEnrolledCoursesUseCase getEnrolledCourses = Get.find();
  final UpdateCourseProgressUseCase updateCourseProgress = Get.find();
  // ---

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
          Obx(() {
            // --- 2. GANTI CARA AMBIL DATA ---
            final enrolledMap = getEnrolledCourses();
            final progress = enrolledMap[kelas.id] ?? 0.0;
            // ---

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
                  divisions: 100,
                  label: '${(progress * 100).toStringAsFixed(0)}%',
                  activeColor: Colors.teal,
                  onChanged: (newValue) {
                    // --- 3. GANTI CARA UPDATE DATA ---
                    updateCourseProgress(kelas.id, newValue);
                    // ---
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
