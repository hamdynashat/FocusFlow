import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';



/// Persisted app settings.
@HiveType(typeId: 3)
class AppSettingsModel extends HiveObject {
  /// 0=light, 1=dark, 2=system
  @HiveField(0)
  int themeModeIndex;

  /// Focus session duration in minutes.
  @HiveField(1)
  int focusDurationMinutes;

  /// Break duration in minutes.
  @HiveField(2)
  int breakDurationMinutes;

  /// Index into HabitRigidity enum.
  @HiveField(3)
  int habitRigidityIndex;

  /// Hour at which the day resets (0-23). Used for planner timeline.
  @HiveField(4)
  int dayResetHour;

  /// Day start hour for the planner timeline (0-23).
  @HiveField(5)
  int dayStartHour;

  /// Day end hour for the planner timeline (0-23).
  @HiveField(6)
  int dayEndHour;

  /// Language code: 'en' or 'ar'.
  @HiveField(7)
  String languageCode;

  AppSettingsModel({
    this.themeModeIndex = 2,
    this.focusDurationMinutes = AppConstants.defaultFocusDurationMinutes,
    this.breakDurationMinutes = AppConstants.defaultBreakDurationMinutes,
    this.habitRigidityIndex = 1,
    this.dayResetHour = AppConstants.defaultDayResetHour,
    this.dayStartHour = AppConstants.defaultDayStartHour,
    this.dayEndHour = AppConstants.defaultDayEndHour,
    this.languageCode = 'en',
  });

  AppSettingsModel copyWith({
    int? themeModeIndex,
    int? focusDurationMinutes,
    int? breakDurationMinutes,
    int? habitRigidityIndex,
    int? dayResetHour,
    int? dayStartHour,
    int? dayEndHour,
    String? languageCode,
  }) {
    return AppSettingsModel(
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      focusDurationMinutes: focusDurationMinutes ?? this.focusDurationMinutes,
      breakDurationMinutes: breakDurationMinutes ?? this.breakDurationMinutes,
      habitRigidityIndex: habitRigidityIndex ?? this.habitRigidityIndex,
      dayResetHour: dayResetHour ?? this.dayResetHour,
      dayStartHour: dayStartHour ?? this.dayStartHour,
      dayEndHour: dayEndHour ?? this.dayEndHour,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}
