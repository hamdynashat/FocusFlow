import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/habit_model.dart';
import '../../../shared/services/database_service.dart';


const _uuid = Uuid();

/// Manages habit list state with persistence.
class HabitNotifier extends StateNotifier<List<HabitModel>> {
  final DatabaseService _db;

  HabitNotifier(this._db) : super([]) {
    _loadHabits();
  }

  void _loadHabits() {
    state = _db.getAllHabits();
  }

  Future<void> addHabit({
    required String name,
    int frequencyIndex = 0,
    int lifeAreaIndex = 0,
  }) async {
    final habit = HabitModel(
      id: _uuid.v4(),
      name: name,
      frequencyIndex: frequencyIndex,
      lifeAreaIndex: lifeAreaIndex,
      createdAt: DateTime.now(),
    );
    await _db.saveHabit(habit);
    state = [...state, habit];
  }

  /// Toggle completion for today.
  Future<void> toggleHabitToday(String id) async {
    final index = state.indexWhere((h) => h.id == id);
    if (index == -1) return;

    final habit = state[index];
    final today = DateTime.now();

    if (habit.isCompletedOn(today)) {
      habit.unmarkCompleted(today);
      // Recalculate streak
      habit.streak = _calculateStreak(habit);
    } else {
      habit.markCompleted(today);
      habit.streak = _calculateStreak(habit);
    }

    await _db.saveHabit(habit);
    state = [...state];
  }

  /// Calculate current streak based on consecutive completed days.
  int _calculateStreak(HabitModel habit) {
    int streak = 0;
    var checkDate = DateTime.now();

    // Count consecutive days backwards from today
    while (habit.isCompletedOn(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> deleteHabit(String id) async {
    await _db.deleteHabit(id);
    state = state.where((h) => h.id != id).toList();
  }

  /// Get habits that should be done today (based on frequency).
  List<HabitModel> get todayHabits {
    final now = DateTime.now();
    return state.where((h) {
      switch (h.frequencyIndex) {
        case 0: // Daily
          return true;
        case 1: // Weekdays
          return now.weekday <= 5;
        case 2: // Weekly
          return now.weekday == DateTime.monday;
        default:
          return true;
      }
    }).toList();
  }
}

final habitProvider = StateNotifierProvider<HabitNotifier, List<HabitModel>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return HabitNotifier(db);
});
