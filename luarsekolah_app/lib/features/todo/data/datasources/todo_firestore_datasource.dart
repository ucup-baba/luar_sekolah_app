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
  Future<List<TaskModel>> getTasks({
    int limit = 10,
    TaskModel? lastTask, // Tugas terakhir yang dimuat (sebagai penanda)
  }) async {
    // 1. Mulai Query: Urutkan berdasarkan waktu mulai agar rapi
    Query query = _userTodosRef.orderBy('startTime', descending: false);

    // 2. Jika ada lastTask, mulai SETELAH tugas tersebut
    if (lastTask != null) {
      query = query.startAfter([Timestamp.fromDate(lastTask.startTime)]);
    }

    // 3. Batasi jumlah pengambilan
    query = query.limit(limit);

    // 4. Eksekusi
    final snapshot = await query.get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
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

  // 5. Hapus Semua Tugas
  Future<void> deleteAllTasks() async {
    final snapshot = await _userTodosRef.get();
    final batch = _db.batch(); // Gunakan batch agar cepat

    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}
