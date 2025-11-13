// lib/features/home/kelasku_controller.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
import 'package:luarsekolah_app/service/user_service.dart';
// Kita akan buat file dialog ini di langkah 5
import 'package:luarsekolah_app/features/home/presentation/widgets/progress_slider_dialog.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_classes.dart';

class KelaskuController extends GetxController {
  final UserService userService = Get.find();
  final GetClassesUseCase getClassesUseCase = Get.find();

  // State untuk daftar kelas yang dimiliki pengguna
  final RxList<ClassModel> myClasses = <ClassModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    // 'ever' akan mendengarkan perubahan pada 'myClassProgress'
    // Setiap kali pengguna membeli/update progres, _filterMyClasses akan jalan
    ever(userService.myClassProgress, (_) => _filterMyClasses());
    // 'ever' juga mendengarkan jika daftar kelas utama berubah (misal baru ditambah)
    ever(getClassesUseCase(), (_) => _filterMyClasses());

    // Panggil sekali saat inisialisasi
    _filterMyClasses();
  }

  // Fungsi internal untuk memfilter kelas
  void _filterMyClasses() {
    final all = getClassesUseCase();
    final myIds =
        userService.myClassProgress.keys; // Ambil semua ID kelas yg dimiliki

    // Filter 'all' berdasarkan 'myIds'
    myClasses.value = all.where((c) => myIds.contains(c.id)).toList();
  }

  // Fungsi untuk menampilkan dialog slider
  void showProgressSlider(ClassModel kelas) {
    Get.dialog(ProgressSliderDialog(kelas: kelas));
  }
}
