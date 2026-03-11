import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

class TaskStorageService {
  static final TaskStorageService _instance = TaskStorageService._internal();

  factory TaskStorageService() {
    return _instance;
  }

  TaskStorageService._internal();

  static const String _tasksKey = 'tasks';

  Future<List<Task>> getTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? tasksJson = prefs.getString(_tasksKey);

      if (tasksJson == null || tasksJson.isEmpty) {
        return [];
      }

      final List<dynamic> decodedList = jsonDecode(tasksJson);

      return decodedList
          .map((item) => Task.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<Task?> getTaskById(String id) async {
    try {
      final tasks = await getTasks();

      for (final task in tasks) {
        if (task.id == id) {
          return task;
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> _saveTasks(List<Task> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final List<Map<String, dynamic>> tasksMap =
          tasks.map((task) => task.toJson()).toList();

      final String tasksJson = jsonEncode(tasksMap);

      return await prefs.setString(_tasksKey, tasksJson);
    } catch (e) {
      return false;
    }
  }

  Future<bool> addTask(Task task) async {
    try {
      final tasks = await getTasks();
      tasks.add(task);
      return await _saveTasks(tasks);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateTask(Task updatedTask) async {
    try {
      final tasks = await getTasks();

      final index = tasks.indexWhere((task) => task.id == updatedTask.id);

      if (index == -1) {
        return false;
      }

      tasks[index] = updatedTask;
      return await _saveTasks(tasks);
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteTask(String id) async {
    try {
      final tasks = await getTasks();
      tasks.removeWhere((task) => task.id == id);
      return await _saveTasks(tasks);
    } catch (e) {
      return false;
    }
  }

  Future<bool> clearCompletedTasks() async {
    try {
      final tasks = await getTasks();
      tasks.removeWhere((task) => task.isCompleted);
      return await _saveTasks(tasks);
    } catch (e) {
      return false;
    }
  }
}