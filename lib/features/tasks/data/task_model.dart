import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';



/// Task model — the core unit of work in FocusFlow.
///
/// V1 fields: actively used in UI and logic.
/// V2 fields (context, actualDuration, isHabitTask): persisted but NOT
/// surfaced in the initial version. They are reserved for future features.
@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  // ── V1 Fields — Active in UI & Logic ──

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  /// Duration in minutes.
  @HiveField(3)
  final int estimatedDuration;

  /// Index into EnergyLevel enum: 0=low, 1=medium, 2=high.
  @HiveField(4)
  final int energyLevelIndex;

  /// Index into TaskType enum: 0=deepWork, 1=lightWork.
  @HiveField(5)
  final int taskTypeIndex;

  /// Index into DeadlineType enum.
  @HiveField(6)
  final int deadlineTypeIndex;

  /// Index into LifeArea enum.
  @HiveField(7)
  final int lifeAreaIndex;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  DateTime? completedAt;

  @HiveField(10)
  int postponeCount;

  // ── V2 Fields — Stored but NOT surfaced yet ──

  /// V2: Task context (e.g. "Desk", "Outdoor"). Stored, not used in UI.
  @HiveField(11)
  final String? context;

  /// V2: Actual time spent in minutes. Stored, not used in UI.
  @HiveField(12)
  int? actualDuration;

  /// V2: Whether this task was auto-generated from a missed habit. Stored, not used in UI.
  @HiveField(13)
  final bool isHabitTask;

  /// Date this task is scheduled for (nullable for unscheduled tasks).
  @HiveField(14)
  DateTime? scheduledDate;

  /// Scheduled start time as minutes from midnight (nullable).
  @HiveField(15)
  int? scheduledTimeMinutes;

  /// Priority level (0=normal, 1=high, 2=top).
  @HiveField(16)
  final int priority;

  /// ID for the scheduled local notification (nullable if none scheduled).
  @HiveField(17)
  final int? notificationId;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.estimatedDuration = AppConstants.defaultTaskDurationMinutes,
    this.energyLevelIndex = 1,
    this.taskTypeIndex = 0,
    this.deadlineTypeIndex = 0,
    this.lifeAreaIndex = 0,
    required this.createdAt,
    this.completedAt,
    this.postponeCount = 0,
    this.context,
    this.actualDuration,
    this.isHabitTask = false,
    this.scheduledDate,
    this.scheduledTimeMinutes,
    this.priority = 0,
    this.notificationId,
  });

  // ── Convenience Getters (V1 only) ──

  EnergyLevel get energyLevel => EnergyLevel.values[energyLevelIndex.clamp(0, 2)];
  TaskType get taskType => TaskType.values[taskTypeIndex.clamp(0, 1)];
  DeadlineType get deadlineType => DeadlineType.values[deadlineTypeIndex.clamp(0, 3)];
  LifeArea get lifeArea => LifeArea.values[lifeAreaIndex.clamp(0, 3)];

  bool get isCompleted => completedAt != null;

  /// Create a copy with updated fields.
  TaskModel copyWith({
    String? title,
    String? description,
    int? estimatedDuration,
    int? energyLevelIndex,
    int? taskTypeIndex,
    int? deadlineTypeIndex,
    int? lifeAreaIndex,
    DateTime? completedAt,
    int? postponeCount,
    DateTime? scheduledDate,
    int? scheduledTimeMinutes,
    int? priority,
    int? notificationId,
    bool clearCompletedAt = false,
    bool clearScheduledDate = false,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      energyLevelIndex: energyLevelIndex ?? this.energyLevelIndex,
      taskTypeIndex: taskTypeIndex ?? this.taskTypeIndex,
      deadlineTypeIndex: deadlineTypeIndex ?? this.deadlineTypeIndex,
      lifeAreaIndex: lifeAreaIndex ?? this.lifeAreaIndex,
      createdAt: createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      postponeCount: postponeCount ?? this.postponeCount,
      context: context,
      actualDuration: actualDuration,
      isHabitTask: isHabitTask,
      scheduledDate: clearScheduledDate ? null : (scheduledDate ?? this.scheduledDate),
      scheduledTimeMinutes: scheduledTimeMinutes ?? this.scheduledTimeMinutes,
      priority: priority ?? this.priority,
      notificationId: notificationId ?? this.notificationId,
    );
  }
}
