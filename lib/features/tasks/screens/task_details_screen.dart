import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/l10n/app_localizations.dart';

import '../../tasks/providers/task_provider.dart';
import '../../focus/screens/focus_mode_screen.dart';


/// Task Details screen — shows full task details with history.
/// Accessed by tapping any task card from Today or Planner.
class TaskDetailsScreen extends ConsumerWidget {
  final String taskId;
  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskProvider);
    final task = tasks.firstWhere((t) => t.id == taskId,
        orElse: () => tasks.first);

    return Scaffold(
      backgroundColor: AppColors.scaffoldLight,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    onPressed: () => Navigator.pop(context),
                    color: AppColors.textPrimaryLight,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(AppLocalizations.of(context).taskDetails,
                          style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight)),
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_horiz, color: AppColors.textMutedLight),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'delete',
                          child: Text(AppLocalizations.of(context).deleteTask)),
                    ],
                    onSelected: (v) {
                      if (v == 'delete') {
                        ref.read(taskProvider.notifier).deleteTask(taskId);
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.divider),

            // ── Content ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: task.isCompleted
                            ? AppColors.success.withOpacity(0.1)
                            : AppColors.primaryLight.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.isCompleted ? AppLocalizations.of(context).completed : AppLocalizations.of(context).inProgress,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: task.isCompleted ? AppColors.success : AppColors.primary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(task.title,
                        style: const TextStyle(fontFamily: 'Inter', fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryLight)),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(task.description,
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 15,
                              color: AppColors.textSecondaryLight, height: 1.5)),
                    ],
                    const SizedBox(height: 24),

                    // Task info grid
                    _infoCard(children: [
                      _infoRow(Icons.timer_outlined, AppLocalizations.of(context).estimatedTimeCaps,
                          '${task.estimatedDuration} min'),
                      _infoDivider(),
                      _infoRow(Icons.bolt, AppLocalizations.of(context).energyLevel,
                          task.energyLevel.label),
                      _infoDivider(),
                      _infoRow(Icons.settings_outlined, AppLocalizations.of(context).taskType,
                          task.taskType.label),
                      _infoDivider(),
                      _infoRow(Icons.category_outlined, AppLocalizations.of(context).lifeArea,
                          task.lifeArea.label),
                      _infoDivider(),
                      _infoRow(Icons.flag_outlined, AppLocalizations.of(context).deadline,
                          task.deadlineType.label),
                      if (task.postponeCount > 0) ...[
                        _infoDivider(),
                        _infoRow(Icons.redo, AppLocalizations.of(context).postponed,
                            '${task.postponeCount} ${AppLocalizations.of(context).times}'),
                      ],
                    ]),
                    const SizedBox(height: 16),

                    // Dates card
                    _infoCard(children: [
                      _infoRow(Icons.calendar_today_outlined, AppLocalizations.of(context).created,
                          AppDateUtils.formatDateTime(task.createdAt, AppLocalizations.of(context).languageCode)),
                      if (task.scheduledDate != null) ...[
                        _infoDivider(),
                        _infoRow(Icons.event_outlined, AppLocalizations.of(context).scheduled,
                            AppDateUtils.formatDate(task.scheduledDate!, AppLocalizations.of(context).languageCode)),
                      ],
                      if (task.completedAt != null) ...[
                        _infoDivider(),
                        _infoRow(Icons.check_circle_outline, AppLocalizations.of(context).completed,
                            AppDateUtils.formatDateTime(task.completedAt!, AppLocalizations.of(context).languageCode)),
                      ],
                    ]),
                    const SizedBox(height: 32),

                    // Action buttons
                    if (!task.isCompleted) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => FocusModeScreen(
                                  taskId: task.id,
                                  taskTitle: task.title,
                                  durationMinutes: task.estimatedDuration,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_arrow, size: 20),
                          label: Text(AppLocalizations.of(context).startFocusSession),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            textStyle: const TextStyle(fontFamily: 'Inter',
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ref.read(taskProvider.notifier).toggleComplete(task.id);
                            },
                            icon: const Icon(Icons.check, size: 18),
                            label: Text(AppLocalizations.of(context).markDone),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ref.read(taskProvider.notifier).postponeTask(task.id);
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.redo, size: 18),
                            label: Text(AppLocalizations.of(context).postpone),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textSecondaryLight,
                              side: const BorderSide(color: AppColors.divider),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02),
            blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontFamily: 'Inter', fontSize: 14,
            color: AppColors.textSecondaryLight)),
        const Spacer(),
        Text(value, style: const TextStyle(fontFamily: 'Inter', fontSize: 14,
            fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
      ]),
    );
  }

  Widget _infoDivider() => const Divider(color: AppColors.divider, height: 1);
}
