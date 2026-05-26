import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_item.dart';

class StorageService {
  static const String _todosKey = 'todos';
  static const String _isDarkModeKey = 'isDarkMode';
  static const String _lastSaveTimeKey = 'lastSaveTime';
  
  // Ключі для статистики
  static const String _totalTasksKey = 'totalTasksCreated';
  static const String _completedTodayKey = 'tasksCompletedToday';
  static const String _lastActiveDateKey = 'lastActiveDate';
  static const String _streakKey = 'streak';

  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _updateActivityAndStreak();
  }

  // ==================== TODO OPERATIONS ====================

  Future<void> saveTodos(List<TodoItem> todos) async {
    try {
      final List<Map<String, dynamic>> todosJson =
          todos.map((todo) => todo.toJson()).toList();
      final String jsonString = json.encode(todosJson);
      
      await _prefs?.setString(_todosKey, jsonString);
      await _prefs?.setString(_lastSaveTimeKey, DateTime.now().toIso8601String());
    } catch (e) {
      print('Error saving todos: $e');
    }
  }

  Future<List<TodoItem>> loadTodos() async {
    try {
      final String? jsonString = _prefs?.getString(_todosKey);
      if (jsonString == null) return [];
      
      final List<dynamic> jsonData = json.decode(jsonString);
      return jsonData.map((json) => TodoItem.fromJson(json)).toList();
    } catch (e) {
      print('Error loading todos: $e');
      return [];
    }
  }

  // ==================== THEME OPERATIONS ====================

  Future<void> saveThemeMode(bool isDarkMode) async {
    await _prefs?.setBool(_isDarkModeKey, isDarkMode);
  }

  bool loadThemeMode() {
    return _prefs?.getBool(_isDarkModeKey) ?? false;
  }

  // ==================== HELPER & STATS OPERATIONS ====================

  String? getLastSaveTime() {
    final String? timeString = _prefs?.getString(_lastSaveTimeKey);
    if (timeString == null) return null;

    final DateTime time = DateTime.parse(timeString);
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  // Статистика: Додано нове завдання
  Future<void> incrementTotalTasks() async {
    final current = _prefs?.getInt(_totalTasksKey) ?? 0;
    await _prefs?.setInt(_totalTasksKey, current + 1);
  }

  // Статистика: Виконано завдання сьогодні
  Future<void> incrementCompletedToday() async {
    _checkAndResetDailyStats();
    final current = _prefs?.getInt(_completedTodayKey) ?? 0;
    await _prefs?.setInt(_completedTodayKey, current + 1);
  }

  int getTotalTasks() => _prefs?.getInt(_totalTasksKey) ?? 0;
  
  int getCompletedToday() {
    _checkAndResetDailyStats();
    return _prefs?.getInt(_completedTodayKey) ?? 0;
  }
  
  int getStreak() => _prefs?.getInt(_streakKey) ?? 1;

  // Логіка оновлення стріку та активності
  void _updateActivityAndStreak() {
    final now = DateTime.now();
    final lastActiveStr = _prefs?.getString(_lastActiveDateKey);
    
    if (lastActiveStr != null) {
      final lastActive = DateTime.parse(lastActiveStr);
      final difference = DateTime(now.year, now.month, now.day)
          .difference(DateTime(lastActive.year, lastActive.month, lastActive.day))
          .inDays;

      if (difference == 1) {
        // Зайшли на наступний день - збільшуємо стрік
        final currentStreak = _prefs?.getInt(_streakKey) ?? 1;
        _prefs?.setInt(_streakKey, currentStreak + 1);
      } else if (difference > 1) {
        // Пропустили день - скидаємо стрік
        _prefs?.setInt(_streakKey, 1);
      }
    } else {
      _prefs?.setInt(_streakKey, 1);
    }
    
    _prefs?.setString(_lastActiveDateKey, now.toIso8601String());
  }

  // Скидання денної статистики, якщо почався новий день
  void _checkAndResetDailyStats() {
    final lastActiveStr = _prefs?.getString(_lastActiveDateKey);
    if (lastActiveStr != null) {
      final lastActive = DateTime.parse(lastActiveStr);
      final now = DateTime.now();
      if (lastActive.day != now.day || lastActive.month != now.month || lastActive.year != now.year) {
        _prefs?.setInt(_completedTodayKey, 0);
      }
    }
  }

  Future<void> clearAll() async {
    await _prefs?.clear();
  }
}