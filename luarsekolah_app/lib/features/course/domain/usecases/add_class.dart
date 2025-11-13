import 'dart:io';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

class AddClassUseCase {
  final CourseRepository repository;
  AddClassUseCase(this.repository);

  Future<void> call({
    required String name,
    required String price,
    required List<String> categoryIds,
    required File imageFile,
    required double rating,
  }) {
    return repository.addClass(
      name: name,
      price: price,
      categoryIds: categoryIds,
      imageFile: imageFile,
      rating: rating,
    );
  }
}
