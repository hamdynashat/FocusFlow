import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_helper.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../providers/focus_provider.dart';
import '../../tasks/providers/task_provider.dart';

/// Focus Mode — fullscreen, no bottom nav.
/// UI: "FOCUS MODE" badge, task title, countdown timer in circular progress,
/// static encouragement line, Pause + Finish buttons, "End Session Early" link.
class FocusModeScreen extends ConsumerStatefulWidget {
  final String taskId;
  final String taskTitle;
  final int durationMinutes;

  const FocusModeScreen({
    super.key,
    required this.taskId,
    required this.taskTitle,
    required this.durationMinutes,
  });

  @override
  ConsumerState<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends ConsumerState<FocusModeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(focusProvider.notifier).startSession(
        taskId: widget.taskId,
        taskTitle: widget.taskTitle,
        durationMinutes: widget.durationMinutes,
      );
    });
  }

  void _handleFinish() async {
    await ref.read(focusProvider.notifier).finish();
    ref.read(taskProvider.notifier).completeTask(widget.taskId);
    if (mounted) Navigator.of(context).pop();
  }

  void _handleAbort() async {
    await ref.read(focusProvider.notifier).abort();
    if (mounted) Navigator.of(context).pop();
  }

  void _handlePauseResume() {
    final state = ref.read(focusProvider);
    if (state.isPaused) {
      ref.read(focusProvider.notifier).resume();
    } else {
      ref.read(focusProvider.notifier).pause();
    }
  }

  @override
  void dispose() {
    ref.read(focusProvider.notifier).reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focusState = ref.watch(focusProvider);

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Top bar: back button + FOCUS MODE badge (music & settings removed)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    onPressed: () => _handleAbort(),
                    color: context.textMuted,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withAlpha(77),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                         Text(AppLocalizations.of(context).focusMode,
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary, letterSpacing: 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48), // balance the row
                ],
              ),
              const Spacer(flex: 2),

              // Current objective label
              Text(AppLocalizations.of(context).currentObjective,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                      fontWeight: FontWeight.w600, color: context.textMuted,
                      letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text(
                focusState.taskTitle ?? widget.taskTitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Inter', fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary),
              ),
              const SizedBox(height: 40),

              // Circular timer
              SizedBox(
                width: 240, height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background ring
                    SizedBox(
                      width: 240, height: 240,
                      child: CircularProgressIndicator(
                        value: 1.0,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryLight.withAlpha(77)),
                      ),
                    ),
                    // Progress ring
                    SizedBox(
                      width: 240, height: 240,
                      child: CircularProgressIndicator(
                        value: focusState.progress,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary),
                      ),
                    ),
                    // Timer text
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppDateUtils.formatCountdown(focusState.remainingSeconds, AppLocalizations.of(context).languageCode),
                          style: TextStyle(fontFamily: 'Inter', fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withAlpha(77),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(AppLocalizations.of(context).flowState,
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 1),

              // Static encouragement line
              Text(
                AppLocalizations.of(context).focusEncouragement,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: context.textMuted.withAlpha(180)),
              ),
              const Spacer(flex: 2),

              // Pause + Finish buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _handlePauseResume,
                      icon: Icon(focusState.isPaused
                          ? Icons.play_arrow : Icons.pause, size: 20),
                      label: Text(focusState.isPaused ? AppLocalizations.of(context).resume : AppLocalizations.of(context).pause),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.dividerColor.withAlpha(128),
                        foregroundColor: context.textPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        textStyle: const TextStyle(fontFamily: 'Inter',
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _handleFinish,
                      icon: const Icon(Icons.check, size: 20),
                      label: Text(AppLocalizations.of(context).finish),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        textStyle: const TextStyle(fontFamily: 'Inter',
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // End Session Early link
              TextButton(
                onPressed: _handleAbort,
                child: Text(AppLocalizations.of(context).endSessionEarly,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                        color: context.textMuted)),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
