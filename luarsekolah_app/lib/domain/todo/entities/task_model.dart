// lib/models/task_model.dart
class TaskModel {
  String id;
  String title;
  DateTime startTime;
  DateTime endTime;
  String categoryId;
  bool isCompleted;

  TaskModel({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.categoryId,
    this.isCompleted = false,
  });

  // Konversi ke Map untuk GetStorage
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'startTime': startTime.toIso8601String(), // Simpan sbg string
        'endTime': endTime.toIso8601String(), // Simpan sbg string
        'categoryId': categoryId,
        'isCompleted': isCompleted,
      };

  // Konversi dari Map
  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'],
        title: json['title'],
        startTime: DateTime.parse(json['startTime']), // Konversi kembali ke DateTime
        endTime: DateTime.parse(json['endTime']), // Konversi kembali ke DateTime
        categoryId: json['categoryId'],
        isCompleted: json['isCompleted'],
      );
}