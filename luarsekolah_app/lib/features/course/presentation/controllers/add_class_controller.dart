// lib/features/course/presentation/controllers/add_class_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
// Import Entities
import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
// Import Use Cases
import 'package:luarsekolah_app/features/course/domain/usecases/add_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/edit_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_categories.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/add_category.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_category_by_id.dart';

class AddClassController extends GetxController {
  // Inject Use Cases
  final AddClassUseCase addClassUseCase = Get.find();
  final EditClassUseCase editClassUseCase = Get.find();
  final GetCategoriesUseCase getCategoriesUseCase = Get.find();
  final AddCategoryUseCase addCategoryUseCase = Get.find();
  final GetCategoryByIdUseCase getCategoryByIdUseCase = Get.find();

  // Akses kategori lewat Use Case
  RxList<ClassCategoryModel> get categories => getCategoriesUseCase();

  late TextEditingController nameC;
  late TextEditingController priceC;
  late TextEditingController ratingC;
  
  // Focus nodes untuk dismiss keyboard
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode priceFocusNode = FocusNode();
  final FocusNode ratingFocusNode = FocusNode();

  final selectedCategories = <ClassCategoryModel>[].obs;
  final thumbnailImage = Rx<File?>(null);
  final isLoading = false.obs;

  final isEditMode = false.obs;
  ClassModel? _editingClass;

  @override
  void onInit() {
    super.onInit();
    nameC = TextEditingController();
    priceC = TextEditingController();
    ratingC = TextEditingController();

    if (Get.arguments != null && Get.arguments is ClassModel) {
      isEditMode.value = true;
      _editingClass = Get.arguments as ClassModel;

      nameC.text = _editingClass!.name;
      priceC.text = _editingClass!.price;
      ratingC.text = _editingClass!.rating.toString();

      // Load kategori yang terpilih
      selectedCategories.value = _editingClass!.categoryIds
          .map((id) => getCategoryByIdUseCase(id))
          .toList();
    }
  }

  @override
  void onClose() {
    nameC.dispose();
    priceC.dispose();
    ratingC.dispose();
    nameFocusNode.dispose();
    priceFocusNode.dispose();
    ratingFocusNode.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      thumbnailImage.value = File(pickedFile.path);
    }
  }

  // Helper getter untuk UI
  String? get editingClassThumbnailPath => _editingClass?.thumbnailPath;

  void toggleCategorySelection(ClassCategoryModel category) {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
  }

  Future<void> saveClass() async {
    try {
      // Force dismiss keyboard using multiple methods
      // Method 1: Unfocus all focus nodes
      try {
        nameFocusNode.unfocus();
        priceFocusNode.unfocus();
        ratingFocusNode.unfocus();
      } catch (e) {
        debugPrint('Error unfocusing focus nodes: $e');
      }
      
      // Method 2: Unfocus current focus
      try {
        FocusManager.instance.primaryFocus?.unfocus();
      } catch (e) {
        debugPrint('Error unfocusing primary focus: $e');
      }
      
      // Method 3: Use SystemChannels to force hide keyboard
      try {
        await SystemChannels.textInput.invokeMethod('TextInput.hide');
      } catch (e) {
        debugPrint('Error hiding keyboard via SystemChannels: $e');
      }
      
      // Wait longer to ensure keyboard is fully dismissed
      await Future.delayed(Duration(milliseconds: 400));
    } catch (e) {
      debugPrint('Error during keyboard dismissal: $e');
      // Continue anyway - don't block save operation
    }
    
    // Validasi field
    if (nameC.text.trim().isEmpty) {
      try {
        if (Get.context != null && Get.overlayContext != null) {
          Get.snackbar(
            'Error',
            'Nama kelas wajib diisi.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        debugPrint('Error showing validation snackbar: $e');
      }
      return;
    }

    if (priceC.text.trim().isEmpty) {
      try {
        if (Get.context != null && Get.overlayContext != null) {
          Get.snackbar(
            'Error',
            'Harga kelas wajib diisi.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        debugPrint('Error showing validation snackbar: $e');
      }
      return;
    }

    if (ratingC.text.trim().isEmpty) {
      try {
        if (Get.context != null && Get.overlayContext != null) {
          Get.snackbar(
            'Error',
            'Rating kelas wajib diisi.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        debugPrint('Error showing validation snackbar: $e');
      }
      return;
    }

    if (selectedCategories.isEmpty) {
      try {
        if (Get.context != null && Get.overlayContext != null) {
          Get.snackbar(
            'Error',
            'Pilih minimal satu kategori.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        debugPrint('Error showing validation snackbar: $e');
      }
      return;
    }

    if (!isEditMode.value && thumbnailImage.value == null) {
      try {
        if (Get.context != null && Get.overlayContext != null) {
          Get.snackbar(
            'Error',
            'Thumbnail wajib diisi.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        debugPrint('Error showing validation snackbar: $e');
      }
      return;
    }

    isLoading.value = true;
    
    try {
      final double rating = double.tryParse(ratingC.text.trim()) ?? 0.0;
      if (rating < 0 || rating > 5) {
        isLoading.value = false;
        try {
          if (Get.context != null && Get.overlayContext != null) {
            Get.snackbar(
              'Error',
              'Rating harus antara 0-5',
              backgroundColor: Colors.red,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
          }
        } catch (e) {
          debugPrint('Error showing rating validation snackbar: $e');
        }
        return;
      }

      final List<String> categoryIds = selectedCategories
          .map((c) => c.id)
          .toList();

      if (isEditMode.value) {
        // Panggil Use Case Edit
        await editClassUseCase(
          id: _editingClass!.id,
          name: nameC.text.trim(),
          price: priceC.text.trim(),
          categoryIds: categoryIds,
          imageFile: thumbnailImage.value,
          rating: rating,
        );
      } else {
        // Panggil Use Case Add
        await addClassUseCase(
          name: nameC.text.trim(),
          price: priceC.text.trim(),
          categoryIds: categoryIds,
          imageFile: thumbnailImage.value!,
          rating: rating,
        );
      }

      isLoading.value = false;
      
      // Dismiss keyboard
      FocusManager.instance.primaryFocus?.unfocus();
      
      // Navigate back - success snackbar will be shown on previous page
      Get.back(result: true);
    } catch (e, stackTrace) {
      debugPrint('Error saving class: $e');
      debugPrint('Stack trace: $stackTrace');
      isLoading.value = false;
      
      // Dismiss keyboard
      FocusManager.instance.primaryFocus?.unfocus();
      
      // Show error using ScaffoldMessenger which is more reliable
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void showAddCategoryDialog() {
    final categoryNameController = TextEditingController();
    Color newCategoryColor = Colors.blue;

    Get.dialog(
      AlertDialog(
        title: Text('Buat Kategori Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: categoryNameController,
              decoration: InputDecoration(labelText: 'Nama Kategori'),
            ),
            SizedBox(height: 20),
            Text('Pilih Warna Kategori:'),
            ColorPicker(
              pickerColor: newCategoryColor,
              onColorChanged: (color) => newCategoryColor = color,
              pickerAreaHeightPercent: 0.8,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (categoryNameController.text.isNotEmpty) {
                // Panggil Use Case Add Category
                addCategoryUseCase(
                  name: categoryNameController.text,
                  color: newCategoryColor,
                );
                Get.back();
                if (categories.isNotEmpty) {
                  selectedCategories.add(categories.last);
                }
              }
            },
            child: Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
