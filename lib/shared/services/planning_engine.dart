import '../../features/tasks/data/task_model.dart';
import '../../core/constants/app_constants.dart';

/// Rule-based planning engine for daily task scheduling.
///
/// All logic is deterministic and local. No AI, no randomness.
/// Rules:
/// 1. Fit tasks into available time (dayStart → dayEnd).
/// 2. Respect energy levels — high-energy tasks early, low-energy later.
/// 3. Urgent/soon deadlines first.
/// 4. Prevent overload — warn when total exceeds available hours.
/// 5. Reorder when tasks are skipped (postponed tasks go later).
class PlanningEngine {
  PlanningEngine._();

  /// Sort tasks for optimal daily execution order.
  /// Priority: deadline urgency > energy curve > creation order.
  static List<TaskModel> planDay(List<TaskModel> tasks) {
    final sorted = List<TaskModel>.from(tasks);
    sorted.sort((a, b) {
      // 1. Priority (top > high > normal)
      final priorityCompare = b.priority.compareTo(a.priority);
      if (priorityCompare != 0) return priorityCompare;

      // 2. Deadline urgency (urgent > soon > flexible > none)
      final deadlineCompare =
          b.deadlineTypeIndex.compareTo(a.deadlineTypeIndex);
      if (deadlineCompare != 0) return deadlineCompare;

      // 3. Energy level (high first in morning — deterministic curve)
      final energyCompare =
          b.energyLevelIndex.compareTo(a.energyLevelIndex);
      if (energyCompare != 0) return energyCompare;

      // 4. Postponed tasks go later (penalize procrastination)
      final postponeCompare =
          a.postponeCount.compareTo(b.postponeCount);
      if (postponeCompare != 0) return postponeCompare;

      // 5. Earlier created tasks first
      return a.createdAt.compareTo(b.createdAt);
    });
    return sorted;
  }

  /// Calculate remaining available minutes for a day.
  static int availableMinutes(int dayStartHour, int dayEndHour) {
    final totalHours = dayEndHour > dayStartHour
        ? dayEndHour - dayStartHour
        : (24 - dayStartHour) + dayEndHour;
    return totalHours * 60;
  }

  /// Check if adding these tasks would exceed available time.
  static bool isOverloaded(
      List<TaskModel> tasks, int dayStartHour, int dayEndHour) {
    final totalEstimated =
        tasks.fold<int>(0, (sum, t) => sum + t.estimatedDuration);
    return totalEstimated > availableMinutes(dayStartHour, dayEndHour);
  }

  /// Select the next "up next" task based on planning rules.
  /// Returns null if no incomplete tasks remain.
  static TaskModel? selectUpNext(List<TaskModel> incompleteTasks) {
    if (incompleteTasks.isEmpty) return null;
    final planned = planDay(incompleteTasks);
    return planned.first;
  }

  /// Detect tasks that have been postponed too many times.
  static List<TaskModel> procrastinatedTasks(List<TaskModel> tasks) {
    return tasks
        .where((t) =>
            !t.isCompleted &&
            t.postponeCount >= AppConstants.postponeWarningThreshold)
        .toList();
  }
}
