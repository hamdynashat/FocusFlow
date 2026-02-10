import 'package:intl/intl.dart';

/// Date & time utility helpers used across the app.
class AppDateUtils {
  AppDateUtils._();

  /// Format: "Tue, Oct 24"
  static String formatDayHeader(DateTime date, String locale) {
    return DateFormat('EEE, MMM d', locale).format(date);
  }

  /// Format: "Today, Oct 24"
  static String formatTodayHeader(DateTime date, String locale, String todayLabel) {
    return '$todayLabel, ${DateFormat('MMM d', locale).format(date)}';
  }

  /// Format: "Oct 24"
  static String formatShortDate(DateTime date, String locale) {
    return DateFormat('MMM d', locale).format(date);
  }

  /// Format: "09:00 - 10:30 AM"
  static String formatTimeRange(DateTime start, DateTime end, String locale) {
    final startStr = DateFormat('HH:mm', locale).format(start);
    final endStr = DateFormat('hh:mm a', locale).format(end);
    return '$startStr - $endStr';
  }

  /// Format: "HH:mm"
  static String formatTime24(DateTime time, String locale) {
    return DateFormat('HH:mm', locale).format(time);
  }

  /// Format duration like "3h 15m"
  static String formatDuration(int totalMinutes, String h, String m) {
    if (totalMinutes < 60) return '$totalMinutes$m';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (minutes == 0) return '$hours$h';
    return '$hours$h ${minutes.toString().padLeft(2, '0')}$m';
  }

  /// Format duration like "6h 00m"
  static String formatDurationPadded(int totalMinutes, String h, String m) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '$hours$h ${minutes.toString().padLeft(2, '0')}$m';
  }

  /// Returns the start of the current week (Monday).
  static DateTime startOfWeek(DateTime date) {
    final diff = date.weekday - DateTime.monday;
    return DateTime(date.year, date.month, date.day - diff);
  }

  /// Returns list of dates for the week containing [date].
  static List<DateTime> weekDates(DateTime date) {
    final monday = startOfWeek(date);
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  /// Whether two DateTime values fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Whether [date] is today.
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  /// Day-of-week short label: "M", "T", "W", "T", "F", "S", "S"
  static String dayOfWeekLetter(DateTime date, String locale) {
    // Determine letter based on locale
    return DateFormat('E', locale).format(date).substring(0, 1);
  }

  /// Short day-of-week label: "Mon", "Tue", etc.
  static String dayOfWeekShort(DateTime date, String locale) {
    return DateFormat('EEE', locale).format(date);
  }

  /// Format: "Oct 24, 2024"
  static String formatDate(DateTime date, String locale) {
    return DateFormat.yMMMd(locale).format(date);
  }

  /// Format: "Oct 24, 2024 at 09:30"
  static String formatDateTime(DateTime date, String locale) {
    return DateFormat.yMMMd(locale).add_jm().format(date);
  }

  /// Format countdown timer display: "24:59"
  static String formatCountdown(int totalSeconds, String locale) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final mStr = NumberFormat('00', locale).format(minutes);
    final sStr = NumberFormat('00', locale).format(seconds);
    return '$mStr:$sStr';
  }
}
