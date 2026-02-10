import 'package:hive/hive.dart';



/// Habit model for recurring activities.
@HiveType(typeId: 1)
class HabitModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  /// Index into HabitFrequency enum: 0=daily, 1=weekdays, 2=weekly.
  @HiveField(2)
  final int frequencyIndex;

  @HiveField(3)
  int streak;

  /// Dates on which this habit was completed (stored as ISO strings for Hive).
  @HiveField(4)
  final List<String> completedDates;

  /// Index into LifeArea enum.
  @HiveField(5)
  final int lifeAreaIndex;

  @HiveField(6)
  final DateTime createdAt;

  HabitModel({
    required this.id,
    required this.name,
    this.frequencyIndex = 0,
    this.streak = 0,
    List<String>? completedDates,
    this.lifeAreaIndex = 0,
    required this.createdAt,
  }) : completedDates = completedDates ?? [];

  /// Whether the habit was completed on a specific date.
  bool isCompletedOn(DateTime date) {
    final dateStr = _dateKey(date);
    return completedDates.contains(dateStr);
  }

  /// Mark as completed for a date.
  void markCompleted(DateTime date) {
    final dateStr = _dateKey(date);
    if (!completedDates.contains(dateStr)) {
      completedDates.add(dateStr);
    }
  }

  /// Unmark completion for a date.
  void unmarkCompleted(DateTime date) {
    final dateStr = _dateKey(date);
    completedDates.remove(dateStr);
  }

  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  HabitModel copyWith({
    String? name,
    int? frequencyIndex,
    int? streak,
    List<String>? completedDates,
    int? lifeAreaIndex,
  }) {
    return HabitModel(
      id: id,
      name: name ?? this.name,
      frequencyIndex: frequencyIndex ?? this.frequencyIndex,
      streak: streak ?? this.streak,
      completedDates: completedDates ?? List.from(this.completedDates),
      lifeAreaIndex: lifeAreaIndex ?? this.lifeAreaIndex,
      createdAt: createdAt,
    );
  }
}
