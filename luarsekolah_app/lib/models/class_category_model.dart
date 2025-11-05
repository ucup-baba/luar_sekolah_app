// lib/models/class_category_model.dart
import 'package:flutter/material.dart';

class ClassCategoryModel {
  String id;
  String name;
  int colorValue;

  ClassCategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
  };

  factory ClassCategoryModel.fromJson(Map<String, dynamic> json) =>
      ClassCategoryModel(
        id: json['id'],
        name: json['name'],
        colorValue: json['colorValue'],
      );
}
