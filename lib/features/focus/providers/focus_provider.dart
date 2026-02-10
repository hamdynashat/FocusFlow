import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/focus_session_model.dart';
import '../../../shared/services/database_service.dart';

const _uuid = Uuid();

/// State for an active focus session.
class FocusState {
  final String? taskId;
  final String? taskTitle;
  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final bool isPaused;
  final bool isFinished;

  const FocusState({
    this.taskId,
    this.taskTitle,
    this.totalSeconds = 0,
    this.remainingSeconds = 0,
    this.isRunning = false,
    this.isPaused = false,
    this.isFinished = false,
  });

  double get progress {
    if (totalSeconds == 0) return 0.0;
    return 1.0 - (remainingSeconds / totalSeconds);
  }

  FocusState copyWith({
    String? taskId,
    String? taskTitle,
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
    bool? isPaused,
    bool? isFinished,
  }) {
    return FocusState(
      taskId: taskId ?? this.taskId,
      taskTitle: taskTitle ?? this.taskTitle,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}

/// Manages the focus timer and session recording.
class FocusNotifier extends StateNotifier<FocusState> {
  final DatabaseService _db;
  Timer? _timer;
  FocusSessionModel? _currentSession;

  FocusNotifier(this._db) : super(const FocusState());

  /// Start a focus session for a task.
  void startSession({
    required String taskId,
    required String taskTitle,
    required int durationMinutes,
  }) {
    _timer?.cancel();

    final totalSeconds = durationMinutes * 60;
    _currentSession = FocusSessionModel(
      id: _uuid.v4(),
      taskId: taskId,
      startTime: DateTime.now(),
      plannedDurationSeconds: totalSeconds,
    );

    state = FocusState(
      taskId: taskId,
      taskTitle: taskTitle,
      totalSeconds: totalSeconds,
      remainingSeconds: totalSeconds,
      isRunning: true,
    );

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.remainingSeconds <= 1) {
        // Timer completed naturally
        _finishSession(completed: true);
      } else {
        state = state.copyWith(
          remainingSeconds: state.remainingSeconds - 1,
        );
      }
    });
  }

  /// Pause the timer.
  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false, isPaused: true);
  }

  /// Resume from pause.
  void resume() {
    state = state.copyWith(isRunning: true, isPaused: false);
    _startTimer();
  }

  /// Finish the session (task done).
  Future<void> finish() async {
    await _finishSession(completed: true);
  }

  /// Abort the session early.
  Future<void> abort() async {
    await _finishSession(completed: false);
  }

  Future<void> _finishSession({required bool completed}) async {
    _timer?.cancel();

    if (_currentSession != null) {
      _currentSession!.endTime = DateTime.now();
      _currentSession!.actualDurationSeconds =
          state.totalSeconds - state.remainingSeconds;
      _currentSession!.completed = completed;
      await _db.saveSession(_currentSession!);
    }

    state = FocusState(
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      totalSeconds: state.totalSeconds,
      remainingSeconds: state.remainingSeconds,
      isRunning: false,
      isPaused: false,
      isFinished: true,
    );
    _currentSession = null;
  }

  /// Reset to idle state (after navigating away from focus screen).
  void reset() {
    _timer?.cancel();
    state = const FocusState();
    _currentSession = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final focusProvider = StateNotifierProvider<FocusNotifier, FocusState>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return FocusNotifier(db);
});
