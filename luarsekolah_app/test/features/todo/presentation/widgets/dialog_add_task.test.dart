import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';

// Widget
import 'package:luarsekolah_app/features/todo/presentation/widgets/dialog_add_task.dart';

// Entity
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';

// Usecases
import 'package:luarsekolah_app/features/todo/domain/usecases/add_todo_category.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_todo_categories.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class FakeColor extends Fake implements Color {}

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeColor());
  });

  late MockTodoRepository mockRepo;

  setUp(() {
    mockRepo = MockTodoRepository();

    // Stub method repository
    when(() => mockRepo.getCategories()).thenReturn(
      RxList([
        CategoryModel(
          id: '1',
          name: 'Pendidikan',
          colorValue: Colors.blue.value,
        ),
        CategoryModel(id: '2', name: 'Olahraga', colorValue: Colors.red.value),
      ]),
    );

    when(
      () => mockRepo.addCategory(
        name: any(named: 'name'),
        color: any(named: 'color'),
      ),
    ).thenAnswer((_) async => {});

    // Register ke GetX
    Get.put<TodoRepository>(mockRepo);
    Get.put<GetTodoCategoriesUseCase>(GetTodoCategoriesUseCase(mockRepo));
    Get.put<AddTodoCategoryUseCase>(AddTodoCategoryUseCase(mockRepo));
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Dialog Tambah Tugas harus menampilkan input dan tombol', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AddTaskDialog(
                      onTaskSaved: (id, title, start, end, cat) {},
                    ),
                  );
                },
                child: Text("Buka Dialog"),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text("Buka Dialog"));
    await tester.pumpAndSettle();

    expect(find.text('Tugas Baru'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Keterangan'), findsOneWidget);
    expect(find.text('Pendidikan'), findsOneWidget);
    expect(find.text('Simpan Tugas'), findsOneWidget);
  });
}
