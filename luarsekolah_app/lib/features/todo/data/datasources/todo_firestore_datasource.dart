import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';

class TodoFirestoreDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Helper untuk mendapatkan "Kotak" (Collection) Todo milik user yang sedang login
  // Struktur: users -> [USER_UID] -> todos -> [TASK_DOCUMENTS]
  CollectionReference get _userTodosRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception("User belum login");
    return _db.collection('users').doc(uid).collection('todos');
  }

  // 1. Ambil Semua Tugas
  Future<List<TaskModel>> getTasks() async {
    final snapshot = await _userTodosRef.get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      // Pastikan ID dari Firestore masuk ke model
      data['id'] = doc.id;
      return TaskModel.fromJson(data);
    }).toList();
  }

  // 2. Tambah Tugas Baru
  Future<void> addTask(TaskModel task) async {
    // Kita gunakan task.id sebagai nama dokumen agar konsisten
    // Atau biarkan Firestore yang generate ID, tapi kita update modelnya
    await _userTodosRef.doc(task.id).set(task.toJson());
  }

  // 3. Update Tugas (Edit / Toggle Complete)
  Future<void> updateTask(TaskModel task) async {
    await _userTodosRef.doc(task.id).update(task.toJson());
  }

  // 4. Hapus Tugas
  Future<void> deleteTask(String id) async {
    await _userTodosRef.doc(id).delete();
  }
}
