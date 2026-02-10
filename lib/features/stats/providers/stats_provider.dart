import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../tasks/data/task_model.dart';
import '../../tasks/providers/task_provider.dart';
import '../../habits/data/habit_model.dart';
import '../../habits/providers/habit_provider.dart';
import '../../focus/data/focus_session_model.dart';
import '../../../shared/services/database_service.dart';
import '../../../core/utils/date_utils.dart';

/// Aggregated stats data for the Stats screen.
class StatsData {
  final int currentStreak;
  final int bestStreak;
  final int totalFocusMinutes;
  final int totalTasksDone;
  final double completionRate;
  final List<int> weeklyCompletionCounts; // 7 values, Mon-Sun
  final int plannedTimeMinutes;
  final int actualFocusMinutes;
  final double efficiency;
  final Map<String, double> lifeAreaDistribution; // area name → percentage

  const StatsData({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.totalFocusMinutes = 0,
    this.totalTasksDone = 0,
    this.completionRate = 0.0,
    this.weeklyCompletionCounts = const [0, 0, 0, 0, 0, 0, 0],
    this.plannedTimeMinutes = 0,
    this.actualFocusMinutes = 0,
    this.efficiency = 0.0,
    this.lifeAreaDistribution = const {},
  });
}

/// Computes stats from tasks, habits, and sessions.
final statsProvider = Provider<StatsData>((ref) {
  final tasks = ref.watch(taskProvider);
  final habits = ref.watch(habitProvider);
  final db = ref.watch(databaseServiceProvider);
  final sessions = db.getAllSessions();

  return _computeStats(tasks, habits, sessions);
});

StatsData _computeStats(
  List<TaskModel> tasks,
  List<HabitModel> habits,
  List<FocusSessionModel> sessions,
) {
  final now = DateTime.now();
  final completedTasks = tasks.where((t) => t.isCompleted && t.completedAt != null).toList();

  // ── Focus streak: consecutive days with at least one completed task ──
  int currentStreak = 0;
  // Check backward from today
  var checkDate = DateTime(now.year, now.month, now.day);
  
  // If no task completed today yet, check if streak is alive from yesterday
  final completedToday = completedTasks.any((t) => 
      AppDateUtils.isSameDay(t.completedAt!, checkDate));
      
  if (!completedToday) {
     checkDate = checkDate.subtract(const Duration(days: 1));
  }

  while (true) {
    final hasCompletion = completedTasks.any((t) =>
        AppDateUtils.isSameDay(t.completedAt!, checkDate));
    if (hasCompletion) {
      currentStreak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    } else {
      break;
    }
  }

  // ── Best Streak Calculation ──
  int bestStreak = 0;
  if (completedTasks.isNotEmpty) {
    // Get all unique completion dates, sorted
    final completionDates = completedTasks
        .map((t) => DateTime(t.completedAt!.year, t.completedAt!.month, t.completedAt!.day))
        .toSet()
        .toList()
      ..sort();

    int tempStreak = 0;
    for (int i = 0; i < completionDates.length; i++) {
      if (i == 0) {
        tempStreak = 1;
      } else {
        final prev = completionDates[i - 1];
        final curr = completionDates[i];
        final diff = curr.difference(prev).inDays;
        
        if (diff == 1) {
          tempStreak++;
        } else {
          if (tempStreak > bestStreak) bestStreak = tempStreak;
          tempStreak = 1;
        }
      }
    }
    if (tempStreak > bestStreak) bestStreak = tempStreak;
  }
  
  // Ensure best streak is at least current streak
  if (currentStreak > bestStreak) bestStreak = currentStreak;

  // ── Total focus time from sessions ──
  int totalFocusSeconds = 0;
  for (final s in sessions) {
    totalFocusSeconds += s.actualDurationSeconds;
  }

  // ── Completion rate ──
  final totalTasks = tasks.length;
  final completionRate = totalTasks > 0
      ? (completedTasks.length / totalTasks * 100)
      : 0.0;

  // ── Weekly completion counts (current week, Mon-Sun) ──
  final weekStart = AppDateUtils.startOfWeek(now);
  final weeklyCompletionCounts = List.generate(7, (i) {
    final day = weekStart.add(Duration(days: i));
    return completedTasks
        .where((t) => AppDateUtils.isSameDay(t.completedAt!, day))
        .length;
  });

  // ── Planned vs actual for today ──
  final todayTasks = tasks.where((t) {
    if (t.scheduledDate == null) return false;
    return AppDateUtils.isSameDay(t.scheduledDate!, now);
  }).toList();
  final plannedTimeMinutes =
      todayTasks.fold<int>(0, (sum, t) => sum + t.estimatedDuration);

  final todaySessions = sessions.where((s) =>
      AppDateUtils.isSameDay(s.startTime, now));
  final actualFocusSeconds =
      todaySessions.fold<int>(0, (sum, s) => sum + s.actualDurationSeconds);
  final actualFocusMinutes = actualFocusSeconds ~/ 60;

  final efficiency = plannedTimeMinutes > 0
      ? (actualFocusMinutes / plannedTimeMinutes * 100).clamp(0.0, 100.0)
      : 0.0;

  // ── Life area distribution from completed tasks ──
  final areaCount = <String, int>{};
  for (final t in completedTasks) {
    final area = t.lifeArea.label;
    areaCount[area] = (areaCount[area] ?? 0) + 1;
  }
  final totalAreaTasks = areaCount.values.fold<int>(0, (a, b) => a + b);
  final lifeAreaDistribution = <String, double>{};
  if (totalAreaTasks > 0) {
    for (final entry in areaCount.entries) {
      lifeAreaDistribution[entry.key] =
          (entry.value / totalAreaTasks * 100).roundToDouble();
    }
  }

  return StatsData(
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    totalFocusMinutes: totalFocusSeconds ~/ 60,
    totalTasksDone: completedTasks.length,
    completionRate: completionRate,
    weeklyCompletionCounts: weeklyCompletionCounts,
    plannedTimeMinutes: plannedTimeMinutes,
    actualFocusMinutes: actualFocusMinutes,
    efficiency: efficiency,
    lifeAreaDistribution: lifeAreaDistribution,
  );
}
