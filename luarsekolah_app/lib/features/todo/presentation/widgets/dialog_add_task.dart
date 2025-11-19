// lib/features/home/widgets/dialog_add_task.dart
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/add_todo_category.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_todo_categories.dart';
import '../../domain/entities/task_model.dart';

// KODE YANG BENAR:
class AddTaskDialog extends StatefulWidget {
  final Function(
    String? id,
    String title,
    DateTime startTime,
    DateTime endTime,
    String categoryId,
  )
  onTaskSaved;
  final TaskModel? taskToEdit;
  // ...c

  const AddTaskDialog({Key? key, required this.onTaskSaved, this.taskToEdit})
    : super(key: key);

  @override
  _AddTaskDialogState createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final GetTodoCategoriesUseCase getCategoriesUseCase = Get.find();
  final AddTodoCategoryUseCase addCategoryUseCase = Get.find();
  final _formKey = GlobalKey<FormState>();

  // Form Controllers
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();

  // Form Data
  DateTime? _selectedDate;
  TimeOfDay? _selectedStartTime;
  TimeOfDay? _selectedEndTime;
  CategoryModel? _selectedCategory;

  bool get isEditMode => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();

    // --- Logika pre-fill untuk Mode Edit ---
    if (isEditMode) {
      final task = widget.taskToEdit!;
      _titleController.text = task.title;

      _selectedDate = task.startTime;
      _dateController.text = DateFormat(
        'd MMMM yyyy',
        'id_ID',
      ).format(_selectedDate!);

      _selectedStartTime = TimeOfDay.fromDateTime(task.startTime);

      _selectedEndTime = TimeOfDay.fromDateTime(task.endTime); // <-- BARU

      _selectedCategory =
          getCategoriesUseCase() // Ganti
              .firstWhere((c) => c.id == widget.taskToEdit!.categoryId);
    } else {
      if (getCategoriesUseCase().isNotEmpty) {
        // Ganti
        _selectedCategory = getCategoriesUseCase().first; // Ganti
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  // --- Pickers ---
  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(), // Gunakan tanggal yg ada
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _dateController.text = DateFormat('d MMMM yyyy', 'id_ID').format(date);
      });
    }
  }

  Future<void> _pickStartTime() async {
    // Ganti nama
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedStartTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        _selectedStartTime = time;
        _startTimeController.text = time.format(context);
      });
    }
  }

  // --- BARU: Pick End Time ---
  Future<void> _pickEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedEndTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        _selectedEndTime = time;
        _endTimeController.text = time.format(context);
      });
    }
  }

  // --- UI Tambah Kategori ---
  void _showAddCategoryDialog() {
    final _categoryNameController = TextEditingController();
    Color _newCategoryColor = Colors.blue;

    // FIX OVERLAY
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.dialog(
        AlertDialog(
          title: Text('Buat Kategori Baru'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _categoryNameController,
                decoration: InputDecoration(labelText: 'Nama Kategori'),
              ),
              SizedBox(height: 20),
              Text('Pilih Warna Kategori:'),
              SizedBox(height: 10),
              SingleChildScrollView(
                child: ColorPicker(
                  pickerColor: _newCategoryColor,
                  onColorChanged: (color) => _newCategoryColor = color,
                  pickerAreaHeightPercent: 0.8,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (_categoryNameController.text.isNotEmpty) {
                  addCategoryUseCase(
                    name: _categoryNameController.text,
                    color: _newCategoryColor,
                  );
                  Get.back();
                  setState(() {
                    _selectedCategory = getCategoriesUseCase().last;
                  });
                }
              },
              child: Text('Simpan'),
            ),
          ],
        ),
      );
    });
  }

  // --- Aksi Simpan Tugas ---
  void _submitTask() {
    if (_formKey.currentState!.validate() &&
        _selectedDate != null &&
        _selectedStartTime != null &&
        _selectedEndTime != null &&
        _selectedCategory != null) {
      final finalStartTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedStartTime!.hour,
        _selectedStartTime!.minute,
      );

      final finalEndTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedEndTime!.hour,
        _selectedEndTime!.minute,
      );

      widget.onTaskSaved(
        widget.taskToEdit?.id,
        _titleController.text,
        finalStartTime,
        finalEndTime,
        _selectedCategory!.id,
      );
      Get.back(); // Tutup dialog tambah tugas
    } else {
      Get.snackbar(
        'Error',
        'Harap lengkapi semua field.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Tugas Baru'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'Keterangan'),
                validator: (value) =>
                    value!.isEmpty ? 'Keterangan tidak boleh kosong' : null,
              ),
              SizedBox(height: 16),
              // --- Pemilih Tanggal ---
              TextFormField(
                controller: _dateController,
                decoration: InputDecoration(
                  labelText: 'Tanggal',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: _pickDate,
                validator: (value) =>
                    value!.isEmpty ? 'Tanggal wajib diisi' : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startTimeController,
                      decoration: InputDecoration(
                        labelText: 'Jam Mulai',
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      readOnly: true,
                      onTap: _pickStartTime,
                      validator: (value) => value!.isEmpty ? 'Wajib' : null,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _endTimeController,
                      decoration: InputDecoration(
                        labelText: 'Jam Selesai',
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      readOnly: true,
                      onTap: _pickEndTime,
                      validator: (value) => value!.isEmpty ? 'Wajib' : null,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              // --- Pemilih Kategori ---
              Row(
                children: [
                  Expanded(
                    // Obx diperlukan agar dropdown update saat kategori baru ditambah
                    child: Obx(
                      () => DropdownButtonFormField<CategoryModel>(
                        value: _selectedCategory,
                        items: getCategoriesUseCase().map((category) {
                          // Ganti
                          return DropdownMenuItem(
                            value: category,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  color: category.color,
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Text(category.name),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedCategory = value);
                        },
                        decoration: InputDecoration(labelText: 'Kategori'),
                      ),
                    ),
                  ),
                  // Tombol Tambah Kategori
                  IconButton(
                    icon: Icon(Icons.add, color: Colors.blue),
                    onPressed: _showAddCategoryDialog,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: Text('Batal')),
        ElevatedButton(
          onPressed: _submitTask,
          child: Text(isEditMode ? 'Update Tugas' : 'Simpan Tugas'),
        ),
      ],
    );
  }
}
