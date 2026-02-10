/// App-wide constants for FocusFlow.
/// All magic numbers and default values are defined here.
class AppConstants {
  AppConstants._();

  // ── Focus Defaults ──
  static const int defaultFocusDurationMinutes = 25;
  static const int defaultBreakDurationMinutes = 5;
  static const int minFocusDurationMinutes = 5;
  static const int maxFocusDurationMinutes = 120;

  // ── Task Defaults ──
  static const int minTaskDurationMinutes = 5;
  static const int maxTaskDurationMinutes = 240;
  static const int defaultTaskDurationMinutes = 45;

  // ── Planning ──
  static const int defaultDayStartHour = 8;
  static const int defaultDayEndHour = 22;
  static const int defaultDayResetHour = 4; // 4 AM — new day threshold

  // ── Anti-Procrastination ──
  /// Number of times a task can be postponed before triggering a warning.
  static const int postponeWarningThreshold = 3;

  // ── Hive Box Names ──
  static const String tasksBox = 'tasks';
  static const String habitsBox = 'habits';
  static const String focusSessionsBox = 'focus_sessions';
  static const String settingsBox = 'settings';
  static const String settingsKey = 'app_settings';

  // ── App Info ──
  static const String appName = 'FocusFlow';
  static const String appVersion = 'v1.0.0';
  static const String appTagline = 'Do less. Do better.';
  static const String appMadeWith = 'Made with focus';
  static const String appNoCloud = 'No Cloud Needed';

  // ── Focus Mode ──
  /// Single static encouragement line — deterministic, no rotation.
  static const String focusEncouragement = 'Stay with it.';
  
  static const String developerName = 'Hamdy Nashat';
}

/// Energy level for tasks.
enum EnergyLevel {
  low('Low'),
  medium('Medium'),
  high('High');

  final String label;
  const EnergyLevel(this.label);
}

/// Focus type for tasks.
enum TaskType {
  deepWork('Deep Work'),
  lightWork('Light Work');

  final String label;
  const TaskType(this.label);
}

/// Deadline urgency categories.
enum DeadlineType {
  none('None'),
  flexible('Flexible'),
  soon('Soon'),
  urgent('Urgent');

  final String label;
  const DeadlineType(this.label);
}

/// Life areas for task/habit categorization.
enum LifeArea {
  work('Work'),
  health('Health'),
  learning('Learning'),
  personal('Personal');

  final String label;
  const LifeArea(this.label);
}

/// Habit frequency options.
enum HabitFrequency {
  daily('Daily'),
  weekdays('Weekdays'),
  weekly('Weekly');

  final String label;
  const HabitFrequency(this.label);
}

/// Habit rigidity setting.
enum HabitRigidity {
  strict('Strict'),
  flexible('Flexible'),
  relaxed('Relaxed');

  final String label;
  const HabitRigidity(this.label);
}
