import 'package:get/get.dart';

class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs; // Untuk melacak tab yang aktif

  void changePage(int index) {
    currentIndex.value = index;
  }
}
