import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/localization_extensions.dart';
import '../providers/task_provider.dart';

/// Add Task modal — matches UI image.
/// Fields: title, description, estimated time slider, energy level,
/// focus type (Deep Work / Light Work), life area chips, schedule (date/time).
class AddTaskScreen extends ConsumerStatefulWidget {
  const AddTaskScreen({super.key});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  double _estimatedMinutes = 45;
  int _energyIndex = 1; // 0=low, 1=medium, 2=high
  int _taskTypeIndex = 0; // 0=deepWork, 1=lightWork
  int _lifeAreaIndex = 0;
  int _deadlineIndex = 0;
  DateTime? _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    int? scheduledTimeMinutes;
    if (_selectedTime != null) {
      scheduledTimeMinutes = _selectedTime!.hour * 60 + _selectedTime!.minute;
    }

    ref.read(taskProvider.notifier).addTask(
      title: title,
      description: _descController.text.trim(),
      estimatedDuration: _estimatedMinutes.round(),
      energyLevelIndex: _energyIndex,
      taskTypeIndex: _taskTypeIndex,
      deadlineTypeIndex: _deadlineIndex,
      lifeAreaIndex: _lifeAreaIndex,
      scheduledDate: _selectedDate,
      scheduledTimeMinutes: scheduledTimeMinutes,
      notificationTitle: AppLocalizations.of(context).reminderTitle,
    );
    Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: BoxDecoration(
        color: context.scaffoldColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // ── Header bar ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context).cancel,
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 16,
                          color: AppColors.primary)),
                ),
                Text(AppLocalizations.of(context).newTask,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary)),
                TextButton(
                  onPressed: _save,
                  child: Text(AppLocalizations.of(context).save,
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 16,
                          fontWeight: FontWeight.w600, color: AppColors.primary)),
                ),
              ],
            ),
          ),
          Divider(color: context.dividerColor),

          // ── Form content ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & description
                  _formCard(
                    context,
                    child: Column(children: [
                      TextField(
                        controller: _titleController,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                            fontWeight: FontWeight.w500, color: context.textPrimary),
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context).taskTitleHint,
                          hintStyle: TextStyle(color: context.textMuted),
                          border: InputBorder.none,
                        ),
                      ),
                      Divider(color: context.dividerColor),
                      TextField(
                        controller: _descController,
                        maxLines: 3,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                            color: context.textSecondary),
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context).taskDescHint,
                          hintStyle: TextStyle(color: context.textMuted),
                          border: InputBorder.none,
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // Schedule
                  _formCard(
                    context,
                    child: Column(children: [
                      Row(children: [
                        const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context).schedule,
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                                fontWeight: FontWeight.w600, color: AppColors.primary,
                                letterSpacing: 1.0)),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                border: Border.all(color: context.dividerColor),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.event, size: 16, color: context.textMuted),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedDate != null
                                        ? AppDateUtils.formatShortDate(_selectedDate!, AppLocalizations.of(context).languageCode)
                                        : AppLocalizations.of(context).selectDate,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      color: _selectedDate != null
                                          ? context.textPrimary
                                          : context.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: _pickTime,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                border: Border.all(color: context.dividerColor),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.access_time, size: 16, color: context.textMuted),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedTime != null
                                        ? _selectedTime!.format(context)
                                        : AppLocalizations.of(context).noTime,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      color: _selectedTime != null
                                          ? context.textPrimary
                                          : context.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // Estimated time
                  _formCard(
                    context,
                    child: Column(children: [
                      Row(children: [
                        const Icon(Icons.timer_outlined, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context).estimatedTimeCaps,
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                                fontWeight: FontWeight.w600, color: AppColors.primary,
                                letterSpacing: 1.0)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: context.scaffoldColor,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text('${_estimatedMinutes.round()} min',
                              style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: context.textPrimary)),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Slider(
                        value: _estimatedMinutes,
                        min: 5, max: 240, divisions: 47,
                        activeColor: AppColors.primary,
                        inactiveColor: context.dividerColor,
                        onChanged: (v) => setState(() => _estimatedMinutes = v),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('5m', style: TextStyle(fontFamily: 'Inter',
                              fontSize: 12, color: context.textMuted)),
                          Text('4h', style: TextStyle(fontFamily: 'Inter',
                              fontSize: 12, color: context.textMuted)),
                        ],
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // Energy required
                  _formCard(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.bolt, size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context).energyRequiredCaps,
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                                  fontWeight: FontWeight.w600, color: AppColors.primary,
                                  letterSpacing: 1.0)),
                        ]),
                        const SizedBox(height: 12),
                        Row(
                          children: List.generate(3, (i) {
                            final labels = [
                              EnergyLevel.low.localizedLabel(context),
                              EnergyLevel.medium.localizedLabel(context),
                              EnergyLevel.high.localizedLabel(context)
                            ];
                            final icons = [Icons.battery_3_bar, Icons.bolt, Icons.bolt];
                            final colors = [AppColors.energyLow, AppColors.energyMedium, AppColors.energyHigh];
                            final isSelected = _energyIndex == i;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _energyIndex = i),
                                child: Container(
                                  margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryLight.withAlpha(51)
                                        : context.scaffoldColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: isSelected
                                        ? Border.all(color: AppColors.primary, width: 2)
                                        : null,
                                  ),
                                  child: Column(children: [
                                    Icon(icons[i], color: colors[i], size: 24),
                                    const SizedBox(height: 6),
                                    Text(labels[i],
                                        style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                            color: isSelected ? AppColors.primary : context.textSecondary)),
                                  ]),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Focus type
                  _formCard(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.settings_outlined, size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context).focusTypeCaps,
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                                  fontWeight: FontWeight.w600, color: AppColors.primary,
                                  letterSpacing: 1.0)),
                        ]),
                        const SizedBox(height: 12),
                        Row(children: [
                          _focusTypeCard(context, 0, TaskType.deepWork.localizedLabel(context), AppLocalizations.of(context).highConcentration,
                              Icons.waves),
                          const SizedBox(width: 10),
                          _focusTypeCard(context, 1, TaskType.lightWork.localizedLabel(context), AppLocalizations.of(context).adminChores,
                              Icons.wb_sunny_outlined),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Life area
                  _formCard(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.category_outlined, size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context).lifeAreaCaps,
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                                  fontWeight: FontWeight.w600, color: AppColors.primary,
                                  letterSpacing: 1.0)),
                        ]),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: List.generate(LifeArea.values.length, (i) {
                            final area = LifeArea.values[i];
                            final colors = [AppColors.areaWork, AppColors.areaHealth,
                                AppColors.areaLearning, AppColors.areaPersonal];
                            final isSelected = _lifeAreaIndex == i;
                            return GestureDetector(
                              onTap: () => setState(() => _lifeAreaIndex = i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors[i].withAlpha(38)
                                      : context.scaffoldColor,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isSelected
                                      ? Border.all(color: colors[i], width: 2)
                                      : null,
                                ),
                                child: Text(area.label,
                                    style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                        color: isSelected ? colors[i] : context.textSecondary)),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formCard(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5),
            blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: child,
    );
  }

  Widget _focusTypeCard(BuildContext context, int index, String title, String subtitle, IconData icon) {
    final isSelected = _taskTypeIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _taskTypeIndex = index),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryLight.withAlpha(51)
                : context.scaffoldColor,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isSelected ? AppColors.primary : context.textMuted)
                    .withAlpha(26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20,
                  color: isSelected ? AppColors.primary : context.textMuted),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.primary : context.textPrimary)),
                  Text(subtitle, style: TextStyle(fontFamily: 'Inter',
                      fontSize: 11, color: context.textMuted)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
