import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_helper.dart';
import '../../../core/utils/date_utils.dart';
import '../../tasks/data/task_model.dart';
import '../../tasks/providers/task_provider.dart';
import '../../habits/providers/habit_provider.dart';
import '../../focus/screens/focus_mode_screen.dart';
import '../../../shared/services/planning_engine.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/localization_extensions.dart';
import '../../settings/providers/settings_provider.dart';

/// Today screen — matches UI image exactly.
/// Layout: "Today" header + date, energy badge, daily progress card,
/// "Up Next" feature card, remaining tasks list, completed tasks.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskProvider);
    ref.watch(habitProvider);
    ref.watch(settingsProvider);
    final now = DateTime.now();

    // Today's tasks (scheduled for today or overdue)
    final todayTasks = tasks.where((t) {
      if (t.scheduledDate == null) return true;
      return AppDateUtils.isSameDay(t.scheduledDate!, now) ||
          (t.scheduledDate!.isBefore(now) && !t.isCompleted);
    }).toList();

    final incompleteTasks =
        todayTasks.where((t) => !t.isCompleted).toList();
    final completedTasks =
        todayTasks.where((t) => t.isCompleted).toList();

    // Plan the day — sort by priority/energy/deadline
    final sortedIncomplete = PlanningEngine.planDay(incompleteTasks);
    final upNext = PlanningEngine.selectUpNext(incompleteTasks);

    // Daily progress calculation
    final totalPlannedMinutes =
        todayTasks.fold<int>(0, (sum, t) => sum + t.estimatedDuration);
    final completedMinutes =
        completedTasks.fold<int>(0, (sum, t) => sum + t.estimatedDuration);
    final progressFraction = totalPlannedMinutes > 0
        ? (completedMinutes / totalPlannedMinutes).clamp(0.0, 1.0)
        : 0.0;
    final progressPercent = (progressFraction * 100).round();

    // Energy level based on completed ratio
    final energyPercent = totalPlannedMinutes > 0
        ? (100 - (completedMinutes / totalPlannedMinutes * 100)).round().clamp(0, 100)
        : 100;

    // Today's habits as task-like items
    final todayHabits = ref.read(habitProvider.notifier).todayHabits;

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header: Today + Date + Energy Badge ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppDateUtils.formatTodayHeader(now, AppLocalizations.of(context).languageCode, AppLocalizations.of(context).today),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        AppDateUtils.formatDayHeader(now, AppLocalizations.of(context).languageCode),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                  // Energy badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: context.dividerColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.bolt,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$energyPercent%',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Daily Progress Card ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(8),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).dailyProgress,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textMuted,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          AppDateUtils.formatDuration(completedMinutes, AppLocalizations.of(context).hoursShort, AppLocalizations.of(context).minutesShort),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '/ ${AppDateUtils.formatDurationPadded(totalPlannedMinutes, AppLocalizations.of(context).hoursShort, AppLocalizations.of(context).minutesShort)}',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            color: context.textMuted,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withAlpha(77),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$progressPercent%',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progressFraction,
                        backgroundColor: context.dividerColor.withAlpha(77),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Up Next Card ──
              if (upNext != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(8),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withAlpha(77),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              AppLocalizations.of(context).upNext,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Text(
                            '${upNext.estimatedDuration} min',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        upNext.title,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.circle,
                              size: 8,
                              color: _lifeAreaColor(upNext.lifeAreaIndex)),
                          const SizedBox(width: 6),
                          Text(
                            upNext.lifeArea.localizedLabel(context),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: context.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('•',
                              style: TextStyle(
                                  color: context.textMuted)),
                          const SizedBox(width: 8),
                          Icon(Icons.settings_outlined,
                              size: 14, color: context.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            upNext.taskType.localizedLabel(context),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => FocusModeScreen(
                                  taskId: upNext.id,
                                  taskTitle: upNext.title,
                                  durationMinutes: upNext.estimatedDuration,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_arrow, size: 20),
                          label: Text(AppLocalizations.of(context).startFocus),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // ── Remaining Tasks Section ──
              if (sortedIncomplete.isNotEmpty)
                Text(
                  AppLocalizations.of(context).remainingTasks,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
              const SizedBox(height: 8),

              // Task list
              ...sortedIncomplete
                  .where((t) => upNext == null || t.id != upNext.id)
                  .map((task) => _TaskCard(task: task)),

              // Habit items for today
              ...todayHabits.map((habit) => _HabitCard(habit: habit)),

              // Completed tasks
              ...completedTasks.map((task) => _CompletedTaskCard(task: task)),

              const SizedBox(height: 80), // FAB clearance
            ],
          ),
        ),
      ),
    );
  }

  Color _lifeAreaColor(int index) {
    switch (index) {
      case 0:
        return AppColors.areaWork;
      case 1:
        return AppColors.areaHealth;
      case 2:
        return AppColors.areaLearning;
      case 3:
        return AppColors.areaPersonal;
      default:
        return AppColors.primary;
    }
  }
}

/// Individual task card in the remaining tasks list.
class _TaskCard extends ConsumerWidget {
  final TaskModel task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Checkbox
            GestureDetector(
              onTap: () {
                ref.read(taskProvider.notifier).toggleComplete(task.id);
              },
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.dividerColor,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${task.lifeArea.localizedLabel(context)} • ${task.estimatedDuration}${AppLocalizations.of(context).minutesShort}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            // Energy dot
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _energyColor(task.energyLevelIndex),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _energyColor(int index) {
    switch (index) {
      case 0:
        return AppColors.energyLow;
      case 1:
        return AppColors.energyMedium;
      case 2:
        return AppColors.energyHigh;
      default:
        return AppColors.energyMedium;
    }
  }
}

/// Habit card shown in today's task list.
class _HabitCard extends ConsumerWidget {
  final dynamic habit;
  const _HabitCard({required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = habit.isCompletedOn(DateTime.now());
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                ref.read(habitProvider.notifier).toggleHabitToday(habit.id);
              },
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: isCompleted ? AppColors.primary : context.dividerColor,
                    width: 2,
                  ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? context.textMuted
                          : context.textPrimary,
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.loop, size: 12, color: context.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        AppLocalizations.of(context).habit,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Completed task card (crossed out).
class _CompletedTaskCard extends ConsumerWidget {
  final TaskModel task;
  const _CompletedTaskCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              ref.read(taskProvider.notifier).toggleComplete(task.id);
            },
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
              child: const Icon(Icons.check, size: 16, color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            task.title,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: context.textMuted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ),
    );
  }
}
