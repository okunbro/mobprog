import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskStorageService _taskStorageService = TaskStorageService();

  List<Task> _tasks = [];
  bool _isLoading = true;

  String _selectedFilter = 'all';
  String _selectedSort = 'newest';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await _taskStorageService.getTasks();

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  List<Task> _getProcessedTasks() {
    List<Task> result = List.from(_tasks);

    if (_selectedFilter == 'completed') {
      result = result.where((task) => task.isCompleted).toList();
    } else if (_selectedFilter == 'active') {
      result = result.where((task) => !task.isCompleted).toList();
    }

    if (_selectedSort == 'newest') {
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (_selectedSort == 'oldest') {
      result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    } else if (_selectedSort == 'priority') {
      result.sort((a, b) => b.priority.compareTo(a.priority));
    }

    return result;
  }

  Future<void> _addTask({
    required String title,
    required String description,
    required String category,
    required int priority,
    required List<String> tags,
  }) async {
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      isCompleted: false,
      createdAt: DateTime.now(),
      completedAt: null,
      category: category,
      priority: priority,
      tags: tags,
    );

    final result = await _taskStorageService.addTask(newTask);

    if (!mounted) return;

    if (result) {
      _loadTasks();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося додати задачу')),
      );
    }
  }

  Future<void> _toggleTask(Task task, bool? value) async {
    final updatedTask = task.copyWith(
      isCompleted: value ?? false,
      completedAt: (value ?? false) ? DateTime.now() : null,
    );

    final result = await _taskStorageService.updateTask(updatedTask);

    if (!mounted) return;

    if (result) {
      _loadTasks();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося оновити задачу')),
      );
    }
  }

  Future<void> _deleteTask(Task task) async {
    final result = await _taskStorageService.deleteTask(task.id);

    if (!mounted) return;

    if (result) {
      _loadTasks();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Задачу "${task.title}" видалено'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () async {
              await _taskStorageService.addTask(task);
              if (!mounted) return;
              _loadTasks();
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося видалити задачу')),
      );
    }
  }

  Future<void> _clearCompletedTasks() async {
    final result = await _taskStorageService.clearCompletedTasks();

    if (!mounted) return;

    if (result) {
      _loadTasks();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося видалити виконані задачі')),
      );
    }
  }

  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final tagsController = TextEditingController();

    String selectedCategory = 'Study';
    int selectedPriority = 1;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Нова задача'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Назва',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Опис',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Категорія',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Study', child: Text('Study')),
                        DropdownMenuItem(value: 'Home', child: Text('Home')),
                        DropdownMenuItem(value: 'Work', child: Text('Work')),
                        DropdownMenuItem(
                          value: 'Personal',
                          child: Text('Personal'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: selectedPriority,
                      decoration: const InputDecoration(
                        labelText: 'Пріоритет',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1')),
                        DropdownMenuItem(value: 2, child: Text('2')),
                        DropdownMenuItem(value: 3, child: Text('3')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedPriority = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Теги через кому',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Скасувати'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final description = descriptionController.text.trim();

                    if (title.isEmpty) {
                      return;
                    }

                    final tags = tagsController.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toList();

                    Navigator.pop(context);

                    await _addTask(
                      title: title,
                      description: description,
                      category: selectedCategory,
                      priority: selectedPriority,
                      tags: tags,
                    );
                  },
                  child: const Text('Додати'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();

    return '$day.$month.$year';
  }

  @override
  Widget build(BuildContext context) {
    final processedTasks = _getProcessedTasks();

    final totalCount = _tasks.length;
    final completedCount = _tasks.where((task) => task.isCompleted).length;
    final activeCount = totalCount - completedCount;
    final highPriorityCount = _tasks.where((task) => task.priority == 3).length;
    final completionPercent =
        totalCount == 0 ? 0 : ((completedCount / totalCount) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo App'),
        actions: [
          IconButton(
            onPressed: _clearCompletedTasks,
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Видалити виконані',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: Colors.blue.shade50,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Всього задач: $totalCount'),
                      Text('Виконано: $completedCount'),
                      Text('Невиконано: $activeCount'),
                      Text('Високий пріоритет: $highPriorityCount'),
                      Text('Відсоток виконання: $completionPercent%'),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: _selectedFilter,
                        decoration: const InputDecoration(
                          labelText: 'Фільтрація',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text('Усі задачі'),
                          ),
                          DropdownMenuItem(
                            value: 'completed',
                            child: Text('Виконані'),
                          ),
                          DropdownMenuItem(
                            value: 'active',
                            child: Text('Невиконані'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedFilter = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedSort,
                        decoration: const InputDecoration(
                          labelText: 'Сортування',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'newest',
                            child: Text('Спочатку новіші'),
                          ),
                          DropdownMenuItem(
                            value: 'oldest',
                            child: Text('Спочатку старіші'),
                          ),
                          DropdownMenuItem(
                            value: 'priority',
                            child: Text('За пріоритетом'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedSort = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: processedTasks.isEmpty
                      ? const Center(
                          child: Text('Немає задач за вибраними умовами'),
                        )
                      : ListView.builder(
                          itemCount: processedTasks.length,
                          itemBuilder: (context, index) {
                            final task = processedTasks[index];

                            return Dismissible(
                              key: Key(task.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (_) {
                                _deleteTask(task);
                              },
                              child: Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: ListTile(
                                  leading: Checkbox(
                                    value: task.isCompleted,
                                    onChanged: (value) {
                                      _toggleTask(task, value);
                                    },
                                  ),
                                  title: Text(
                                    task.title,
                                    style: TextStyle(
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (task.description.isNotEmpty)
                                        Text(task.description),
                                      const SizedBox(height: 4),
                                      Text('Категорія: ${task.category}'),
                                      Text('Пріоритет: ${task.priority}'),
                                      Text(
                                        'Створено: ${_formatDate(task.createdAt)}',
                                      ),
                                      if (task.tags.isNotEmpty)
                                        Text('Теги: ${task.tags.join(', ')}'),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    onPressed: () {
                                      _deleteTask(task);
                                    },
                                    icon: const Icon(Icons.delete),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}