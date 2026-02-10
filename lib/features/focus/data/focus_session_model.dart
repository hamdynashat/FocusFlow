import 'package:hive/hive.dart';



/// Records a single focus session for stats and history.
@HiveType(typeId: 2)
class FocusSessionModel extends HiveObject {
  @HiveField(0)
  final String id;

  /// The task ID this session was for.
  @HiveField(1)
  final String taskId;

  @HiveField(2)
  final DateTime startTime;

  @HiveField(3)
  DateTime? endTime;

  /// Planned duration in seconds.
  @HiveField(4)
  final int plannedDurationSeconds;

  /// Actual duration in seconds (filled on finish/abort).
  @HiveField(5)
  int actualDurationSeconds;

  /// Whether the session was completed (true) or aborted (false).
  @HiveField(6)
  bool completed;

  FocusSessionModel({
    required this.id,
    required this.taskId,
    required this.startTime,
    this.endTime,
    required this.plannedDurationSeconds,
    this.actualDurationSeconds = 0,
    this.completed = false,
  });
}
