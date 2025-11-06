// lib/models/class_model.dart

class ClassModel {
  String id;
  String name;
  String price;
  List<String> categoryIds; // <-- HANYA PERLU INI
  String thumbnailPath;
  double rating;

  ClassModel({
    required this.id,
    required this.name,
    required this.price,
    required this.categoryIds, // <-- HANYA PERLU INI
    required this.thumbnailPath,
    required this.rating,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'categoryIds': categoryIds, // <-- HANYA SIMPAN INI
    'thumbnailPath': thumbnailPath,
    'rating': rating,
  };

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    List<String> categoryIds = []; // Buat list kosong

    // Cek 1: Apakah data BARU (plural 'categoryIds') ada?
    if (json['categoryIds'] != null && json['categoryIds'] is List) {
      categoryIds = List<String>.from(json['categoryIds']);
    }
    // Cek 2: Apakah data LAMA (singular 'categoryId') ada?
    else if (json['categoryId'] != null && json['categoryId'] is String) {
      categoryIds = [
        json['categoryId'] as String,
      ]; // Masukkan data string lama ke list
    }

    return ClassModel(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      categoryIds: categoryIds, // <-- Gunakan list yang sudah aman
      thumbnailPath: json['thumbnailPath'],
      // Hapus 'categoryId: json['categoryId']' karena sudah tidak ada
      rating: (json['rating'] as num? ?? 0.0).toDouble(),
    );
  }
}
