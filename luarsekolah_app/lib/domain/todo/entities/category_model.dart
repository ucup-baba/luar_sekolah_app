// lib/models/category_model.dart
import 'package:flutter/material.dart';

class CategoryModel {
  String id;
  String name;
  int colorValue; // Kita simpan nilai integer dari Color

  CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  // Helper untuk mendapatkan Color
  Color get color => Color(colorValue);

  // Konversi ke Map untuk GetStorage
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
      };

  // Konversi dari Map
  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'],
        name: json['name'],
        colorValue: json['colorValue'],
      );
}