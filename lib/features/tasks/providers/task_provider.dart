import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import '../data/task_model.dart';
import '../../../shared/services/database_service.dart';
import '../../../shared/services/notification_service.dart';
import '../../../core/utils/date_utils.dart';

const _uuid = Uuid();
final _rng = Random();

/// Manages the task list state with persistence via Hive and Notifications.
class TaskNotifier extends StateNotifier<List<TaskModel>> {
  final DatabaseService _db;
  final NotificationService _notifications;

  TaskNotifier(this._db, this._notifications) : super([]) {
    _loadTasks();
  }

  void _loadTasks() {
    state = _db.getAllTasks();
  }

  /// Add a new task.
  Future<void> addTask({
    required String title,
    String description = '',
    int estimatedDuration = 45,
    int energyLevelIndex = 1,
    int taskTypeIndex = 0,
    int deadlineTypeIndex = 0,
    int lifeAreaIndex = 0,
    DateTime? scheduledDate,
    int? scheduledTimeMinutes,
    int priority = 0,
    String? notificationTitle,
  }) async {
    // Schedule notification if valid time provided
    int? notificationId;
    if (scheduledDate != null && scheduledTimeMinutes != null) {
      final scheduledDateTime = DateTime(
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        scheduledTimeMinutes ~/ 60,
        scheduledTimeMinutes % 60,
      );
      
      if (scheduledDateTime.isAfter(DateTime.now())) {
        notificationId = _rng.nextInt(0x7FFFFFFF); // Random 32-bit int
        await _notifications.scheduleNotification(
          id: notificationId,
          title: notificationTitle ?? 'Task Reminder',
          body: title,
          scheduledDate: scheduledDateTime,
        );
      }
    }

    final task = TaskModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      estimatedDuration: estimatedDuration,
      energyLevelIndex: energyLevelIndex,
      taskTypeIndex: taskTypeIndex,
      deadlineTypeIndex: deadlineTypeIndex,
      lifeAreaIndex: lifeAreaIndex,
      createdAt: DateTime.now(),
      scheduledDate: scheduledDate ?? DateTime.now(),
      scheduledTimeMinutes: scheduledTimeMinutes,
      priority: priority,
      notificationId: notificationId,
    );
    await _db.saveTask(task);
    state = [...state, task];
  }

  /// Mark task as completed.
  Future<void> completeTask(String id) async {
    final index = state.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = state[index];
    task.completedAt = DateTime.now();
    
    // Cancel notification if completed
    if (task.notificationId != null) {
      await _notifications.cancelNotification(task.notificationId!);
    }
    
    await _db.saveTask(task);
    state = [...state];
  }

  /// Uncomplete a task.
  Future<void> uncompleteTask(String id) async {
    final index = state.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = state[index];
    task.completedAt = null;
    
    // We don't reschedule automatically as the time might have passed. 
    // User needs to edit task to reschedule.
    
    await _db.saveTask(task);
    state = [...state];
  }

  /// Toggle completion state.
  Future<void> toggleComplete(String id) async {
    final task = state.firstWhere((t) => t.id == id);
    if (task.isCompleted) {
      await uncompleteTask(id);
    } else {
      await completeTask(id);
    }
  }

  /// Postpone a task (increment postpone count, reschedule for tomorrow).
  Future<void> postponeTask(String id) async {
    final index = state.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = state[index];
    task.postponeCount += 1;
    
    // Cancel old notification
    if (task.notificationId != null) {
      await _notifications.cancelNotification(task.notificationId!);
    }
    
    // Reschedule to tomorrow, preserve time if exists
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    task.scheduledDate = tomorrow;
    
    // Schedule new notification for tomorrow if time exists
    int? newNotificationId;
    if (task.scheduledTimeMinutes != null) {
      final scheduledDateTime = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        task.scheduledTimeMinutes! ~/ 60,
        task.scheduledTimeMinutes! % 60,
      );
      
      // Only schedule if it's tomorrow (which it is)
      newNotificationId = _rng.nextInt(0x7FFFFFFF);
      await _notifications.scheduleNotification(
        id: newNotificationId,
        title: 'Task Reminder',
        body: task.title,
        scheduledDate: scheduledDateTime,
      );
    }
    
    // Update task with new notification ID (create copy with hidden field update or direct assignment)
    // Direct assignment works because HiveObject, but for state immutability we rely on refetching or list update
    // But since TaskModel fields are final except a few... wait, TaskModel fields are finals.
    // I need to use copyWith but copyWith doesn't expose notificationId in the previous version... 
    // Wait, I updated copyWith in step 692. Yes I did.
    
    final updatedTask = task.copyWith(
       scheduledDate: tomorrow,
       notificationId: newNotificationId,
       postponeCount: task.postponeCount // explicitly passed or kept
    );
    
    await _db.saveTask(updatedTask);
    state = state.map((t) => t.id == id ? updatedTask : t).toList();
  }

  /// Delete a task.
  Future<void> deleteTask(String id) async {
    final task = state.firstWhere((t) => t.id == id, orElse: () => 
        TaskModel(id: '', title: '', createdAt: DateTime.now()));
    
    if (task.id.isNotEmpty && task.notificationId != null) {
      await _notifications.cancelNotification(task.notificationId!);
    }

    await _db.deleteTask(id);
    state = state.where((t) => t.id != id).toList();
  }

  /// Update an existing task.
  Future<void> updateTask(TaskModel updated) async {
    // Note: If schedule changed, caller should handle notification update or we handle here
    // Current UI doesn't allow editing task details deeply yet, but if it did:
    // Ideally we cancel old notification and schedule new one if changed.
    // For now, simple update.
    await _db.saveTask(updated);
    state = state.map((t) => t.id == updated.id ? updated : t).toList();
  }

  /// Get tasks for a specific date.
  List<TaskModel> tasksForDate(DateTime date) {
    return state.where((t) {
      if (t.scheduledDate == null) return false;
      return AppDateUtils.isSameDay(t.scheduledDate!, date);
    }).toList();
  }

  /// Get incomplete tasks for today.
  List<TaskModel> get todayIncompleteTasks {
    final now = DateTime.now();
    return state.where((t) {
      if (t.isCompleted) return false;
      if (t.scheduledDate == null) return true;
      return AppDateUtils.isSameDay(t.scheduledDate!, now) ||
          t.scheduledDate!.isBefore(now);
    }).toList();
  }

  /// Get completed tasks for today.
  List<TaskModel> get todayCompletedTasks {
    final now = DateTime.now();
    return state.where((t) {
      if (!t.isCompleted) return false;
      return t.completedAt != null && AppDateUtils.isSameDay(t.completedAt!, now);
    }).toList();
  }
}

/// Provider for the task list state.
final taskProvider = StateNotifierProvider<TaskNotifier, List<TaskModel>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  final notifications = ref.watch(notificationServiceProvider);
  return TaskNotifier(db, notifications);
});
