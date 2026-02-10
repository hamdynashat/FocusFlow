import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../features/tasks/data/task_model.dart';
import '../../features/tasks/data/task_model.g.dart';
import '../../features/habits/data/habit_model.dart';
import '../../features/habits/data/habit_model.g.dart';
import '../../features/focus/data/focus_session_model.dart';
import '../../features/focus/data/focus_session_model.g.dart';
import '../../features/settings/data/app_settings_model.dart';
import '../../features/settings/data/app_settings_model.g.dart';

/// Central database service wrapping Hive boxes for all models.
class DatabaseService {
  late Box<TaskModel> _tasksBox;
  late Box<HabitModel> _habitsBox;
  late Box<FocusSessionModel> _sessionsBox;
  late Box<AppSettingsModel> _settingsBox;

  /// Initialize Hive and open all boxes. Must be called before app start.
  Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(TaskModelAdapter());
    Hive.registerAdapter(HabitModelAdapter());
    Hive.registerAdapter(FocusSessionModelAdapter());
    Hive.registerAdapter(AppSettingsModelAdapter());

    // Open boxes
    _tasksBox = await Hive.openBox<TaskModel>(AppConstants.tasksBox);
    _habitsBox = await Hive.openBox<HabitModel>(AppConstants.habitsBox);
    _sessionsBox = await Hive.openBox<FocusSessionModel>(AppConstants.focusSessionsBox);
    _settingsBox = await Hive.openBox<AppSettingsModel>(AppConstants.settingsBox);

    // Ensure default settings exist
    if (_settingsBox.get(AppConstants.settingsKey) == null) {
      await _settingsBox.put(AppConstants.settingsKey, AppSettingsModel());
    }
  }

  // ── Tasks ──

  List<TaskModel> getAllTasks() => _tasksBox.values.toList();

  TaskModel? getTask(String id) {
    try {
      return _tasksBox.values.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTask(TaskModel task) async {
    await _tasksBox.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await _tasksBox.delete(id);
  }

  // ── Habits ──

  List<HabitModel> getAllHabits() => _habitsBox.values.toList();

  Future<void> saveHabit(HabitModel habit) async {
    await _habitsBox.put(habit.id, habit);
  }

  Future<void> deleteHabit(String id) async {
    await _habitsBox.delete(id);
  }

  // ── Focus Sessions ──

  List<FocusSessionModel> getAllSessions() => _sessionsBox.values.toList();

  Future<void> saveSession(FocusSessionModel session) async {
    await _sessionsBox.put(session.id, session);
  }

  // ── Settings ──

  AppSettingsModel getSettings() {
    return _settingsBox.get(AppConstants.settingsKey) ?? AppSettingsModel();
  }

  Future<void> saveSettings(AppSettingsModel settings) async {
    await _settingsBox.put(AppConstants.settingsKey, settings);
  }

  // ── Data Management ──

  Future<void> clearAllData() async {
    await _tasksBox.clear();
    await _habitsBox.clear();
    await _sessionsBox.clear();
    // Reset settings to defaults
    await _settingsBox.put(AppConstants.settingsKey, AppSettingsModel());
  }

  /// Export all data as a JSON-compatible map.
  Map<String, dynamic> exportAllData() {
    return {
      'exportedAt': DateTime.now().toIso8601String(),
      'appVersion': AppConstants.appVersion,
      'tasks': getAllTasks().map((t) => {
        'id': t.id,
        'title': t.title,
        'description': t.description,
        'estimatedDuration': t.estimatedDuration,
        'energyLevel': t.energyLevel.label,
        'taskType': t.taskType.label,
        'deadlineType': t.deadlineType.label,
        'lifeArea': t.lifeArea.label,
        'createdAt': t.createdAt.toIso8601String(),
        'completedAt': t.completedAt?.toIso8601String(),
        'postponeCount': t.postponeCount,
      }).toList(),
      'habits': getAllHabits().map((h) => {
        'id': h.id,
        'name': h.name,
        'frequency': h.frequencyIndex,
        'streak': h.streak,
        'completedDates': h.completedDates,
        'createdAt': h.createdAt.toIso8601String(),
      }).toList(),
      'sessions': getAllSessions().map((s) => {
        'id': s.id,
        'taskId': s.taskId,
        'startTime': s.startTime.toIso8601String(),
        'endTime': s.endTime?.toIso8601String(),
        'plannedDurationSeconds': s.plannedDurationSeconds,
        'actualDurationSeconds': s.actualDurationSeconds,
        'completed': s.completed,
      }).toList(),
    };
  }
}

/// Global provider for the database service.
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});
