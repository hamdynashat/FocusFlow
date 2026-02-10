import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_settings_model.dart';
import '../../../shared/services/database_service.dart';

/// Manages app settings with persistence.
class SettingsNotifier extends StateNotifier<AppSettingsModel> {
  final DatabaseService _db;

  SettingsNotifier(this._db) : super(_db.getSettings());

  Future<void> setThemeMode(int index) async {
    state = state.copyWith(themeModeIndex: index);
    await _db.saveSettings(state);
  }

  Future<void> setFocusDuration(int minutes) async {
    state = state.copyWith(focusDurationMinutes: minutes);
    await _db.saveSettings(state);
  }

  Future<void> setBreakDuration(int minutes) async {
    state = state.copyWith(breakDurationMinutes: minutes);
    await _db.saveSettings(state);
  }

  Future<void> setHabitRigidity(int index) async {
    state = state.copyWith(habitRigidityIndex: index);
    await _db.saveSettings(state);
  }

  Future<void> setDayResetHour(int hour) async {
    state = state.copyWith(dayResetHour: hour);
    await _db.saveSettings(state);
  }

  Future<void> setDayStartHour(int hour) async {
    state = state.copyWith(dayStartHour: hour);
    await _db.saveSettings(state);
  }

  Future<void> setDayEndHour(int hour) async {
    state = state.copyWith(dayEndHour: hour);
    await _db.saveSettings(state);
  }

  Future<void> setLanguage(String code) async {
    state = state.copyWith(languageCode: code);
    await _db.saveSettings(state);
  }

  /// Convert themeModeIndex to Flutter ThemeMode.
  ThemeMode get themeMode {
    switch (state.themeModeIndex) {
      case 0:
        return ThemeMode.light;
      case 1:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettingsModel>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return SettingsNotifier(db);
});
