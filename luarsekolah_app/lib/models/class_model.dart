// lib/models/class_model.dart
class ClassModel {
  String id;
  String name;
  String price; // Simpan sebagai String (e.g., "Rp 1.500.000")
  String categoryId;
  String thumbnailPath; // Path gambar di storage

  ClassModel({
    required this.id,
    required this.name,
    required this.price,
    required this.categoryId,
    required this.thumbnailPath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'categoryId': categoryId,
    'thumbnailPath': thumbnailPath,
  };

  factory ClassModel.fromJson(Map<String, dynamic> json) => ClassModel(
    id: json['id'],
    name: json['name'],
    price: json['price'],
    categoryId: json['categoryId'],
    thumbnailPath: json['thumbnailPath'],
  );
}
