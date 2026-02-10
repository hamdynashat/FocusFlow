import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_helper.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../tasks/data/task_model.dart';
import '../../tasks/providers/task_provider.dart';
import '../../settings/providers/settings_provider.dart';

/// Planner screen — weekly timeline view.
/// Timeline hours dynamically generated from AppSettings dayStartHour/dayEndHour.
class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  late DateTime _selectedDate;
  late List<DateTime> _weekDates;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _weekDates = AppDateUtils.weekDates(_selectedDate);
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
      _weekDates = AppDateUtils.weekDates(date);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) _selectDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskProvider);
    final settings = ref.watch(settingsProvider);
    final dayStartHour = settings.dayStartHour;
    final dayEndHour = settings.dayEndHour;
    final now = DateTime.now();
    final isToday = AppDateUtils.isSameDay(_selectedDate, now);

    // Generate hour list dynamically
    final hours = <int>[];
    if (dayEndHour > dayStartHour) {
      for (int h = dayStartHour; h <= dayEndHour; h++) {
        hours.add(h);
      }
    } else {
      for (int h = dayStartHour; h < 24; h++) hours.add(h);
      for (int h = 0; h <= dayEndHour; h++) hours.add(h);
    }

    // Tasks scheduled for selected date
    final dayTasks = tasks.where((t) {
      if (t.scheduledDate == null) return false;
      return AppDateUtils.isSameDay(t.scheduledDate!, _selectedDate);
    }).toList();

    // Unscheduled tasks (no date or no time)
    final unscheduledTasks = tasks.where((t) =>
      !t.isCompleted && (t.scheduledDate == null || t.scheduledTimeMinutes == null)
    ).toList();

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, now),
            const SizedBox(height: 16),
            _buildWeekSelector(context),
            const SizedBox(height: 16),
            Expanded(
              child: _buildTimeline(context, hours, dayTasks, unscheduledTasks, isToday, now),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DateTime now) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context).planner,
                  style: TextStyle(
                      fontFamily: 'Inter', fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary)),
              Text('${AppLocalizations.of(context).today}, ${AppDateUtils.formatShortDate(now, AppLocalizations.of(context).languageCode)}',
                  style: TextStyle(
                      fontFamily: 'Inter', fontSize: 14,
                      color: context.textMuted)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _pickDate,
            color: context.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSelector(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _weekDates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (ctx, index) {
          final date = _weekDates[index];
          final isSelected = AppDateUtils.isSameDay(date, _selectedDate);
          return GestureDetector(
            onTap: () => _selectDate(date),
            child: Container(
              width: 54,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppDateUtils.dayOfWeekShort(date, AppLocalizations.of(context).languageCode),
                      style: TextStyle(
                          fontFamily: 'Inter', fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : context.textMuted)),
                  const SizedBox(height: 4),
                  Text('${date.day}',
                      style: TextStyle(
                          fontFamily: 'Inter', fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : context.textPrimary)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeline(BuildContext context, List<int> hours, List<TaskModel> dayTasks,
      List<TaskModel> unscheduledTasks, bool isToday, DateTime now) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...hours.map((hour) {
            final hourStr = '${hour.toString().padLeft(2, '0')}:00';
            final hourTasks = dayTasks.where((t) {
              if (t.scheduledTimeMinutes == null) return false;
              return t.scheduledTimeMinutes! ~/ 60 == hour;
            }).toList();
            final showIndicator = isToday && now.hour == hour;

            return SizedBox(
              height: hourTasks.isEmpty ? 60 : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 50,
                    child: Text(hourStr,
                        style: TextStyle(
                            fontFamily: 'Inter', fontSize: 13,
                            color: showIndicator ? AppColors.primary : context.textMuted,
                            fontWeight: showIndicator ? FontWeight.w600 : FontWeight.w400)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: 1,
                            color: showIndicator ? AppColors.primary : context.dividerColor),
                        ...hourTasks.map((task) => _TimelineBlock(task: task)),
                        if (hourTasks.isEmpty) const SizedBox(height: 59),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          // Unscheduled tasks section
          if (unscheduledTasks.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: context.dividerColor),
            const SizedBox(height: 8),
            Text(AppLocalizations.of(context).unscheduled,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                    fontWeight: FontWeight.w600, color: context.textMuted,
                    letterSpacing: 1.0)),
            const SizedBox(height: 8),
            ...unscheduledTasks.map((task) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.dividerColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.circle_outlined, size: 18, color: context.textMuted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(task.title,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                            fontWeight: FontWeight.w500, color: context.textPrimary)),
                  ),
                  Text('${task.estimatedDuration}m',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                          color: context.textMuted)),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }
}

class _TimelineBlock extends StatelessWidget {
  final TaskModel task;
  const _TimelineBlock({required this.task});

  @override
  Widget build(BuildContext context) {
    final isHigh = task.priority >= 2 || task.deadlineTypeIndex >= 3;
    final bg = isHigh ? AppColors.primary : AppColors.primaryLight.withAlpha(77);
    final fg = isHigh ? Colors.white : context.textPrimary;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isHigh)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(6)),
              child: Text(AppLocalizations.of(context).highPriority,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                      fontWeight: FontWeight.w500, color: fg)),
            ),
          Text(task.title,
              style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                  fontWeight: FontWeight.w600, color: fg)),
          if (task.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(task.description,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                      color: fg.withAlpha(204)),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          const SizedBox(height: 4),
          Row(children: [
            Icon(Icons.access_time, size: 13, color: fg.withAlpha(179)),
            const SizedBox(width: 4),
            Text('${task.estimatedDuration} min',
                style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                    color: fg.withAlpha(179))),
          ]),
        ],
      ),
    );
  }
}
