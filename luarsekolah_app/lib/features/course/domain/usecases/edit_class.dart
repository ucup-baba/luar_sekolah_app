import 'dart:io';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

class EditClassUseCase {
  final CourseRepository repository;
  EditClassUseCase(this.repository);

  Future<void> call({
    required String id,
    required String name,
    required String price,
    required List<String> categoryIds,
    File? imageFile,
    required double rating,
  }) {
    return repository.editClass(
      id: id,
      name: name,
      price: price,
      categoryIds: categoryIds,
      imageFile: imageFile,
      rating: rating,
    );
  }
}
