import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
// Import entity & repository
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_tasks.dart';

// Import mock yang digenerate
import 'get_tasks_test.mocks.dart';

@GenerateMocks([TodoRepository])
void main() {
  late GetTasksUseCase useCase;
  late MockTodoRepository mockTodoRepository;

  setUp(() {
    mockTodoRepository = MockTodoRepository();
    useCase = GetTasksUseCase(mockTodoRepository);
  });

  // --- INI YANG HILANG TADI (DEFINISI tTask) ---
  final tTask = TaskModel(
    id: '1',
    title: 'Test Task',
    startTime: DateTime.now(),
    endTime: DateTime.now().add(const Duration(hours: 1)),
    categoryId: '1',
    isCompleted: false,
  );
  // ---------------------------------------------

  test('Harus mendapatkan list tugas dari repository', () async {
    // arrange
    // Kita setting Mock agar mengembalikan List yang berisi tTask
    when(
      mockTodoRepository.getTasks(limit: 10, lastTask: null),
    ).thenAnswer((_) async => [tTask]);

    // act
    final result = await useCase();

    // assert
    // Kita cek apakah hasilnya sama dengan List yang berisi tTask
    // Note: Kita bungkus tTask dengan kurung siku [] karena hasilnya adalah List
    expect(result.length, 1);
    expect(result[0].id, tTask.id);

    verify(mockTodoRepository.getTasks(limit: 10, lastTask: null)).called(1);
  });
}
