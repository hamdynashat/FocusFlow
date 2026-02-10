import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../../../shared/services/database_service.dart';
import 'contact_developer_screen.dart';

/// Settings screen matching UI image.
/// Sections: Appearance, Focus & Habits, Data & Storage, About.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.settings,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary)),
              const SizedBox(height: 24),

              // ── APPEARANCE ──
              _sectionLabel(l.appearance, context),
              const SizedBox(height: 8),
              _card(
                context,
                child: Column(children: [
                  _settingRow(context, Icons.palette_outlined, l.appTheme, null),
                  const SizedBox(height: 12),
                  _themeToggle(context, settings.themeModeIndex, notifier, l),
                  const SizedBox(height: 12),
                  _divider(context),
                  _settingRow(context, Icons.language, l.language,
                      settings.languageCode == 'ar' ? l.arabic : l.english,
                      onTap: () => _showLanguagePicker(context, notifier, settings.languageCode)),
                ]),
              ),
              const SizedBox(height: 24),

              // ── FOCUS & HABITS ──
              _sectionLabel(l.focusAndHabits, context),
              const SizedBox(height: 8),
              _card(
                context,
                child: Column(children: [
                  _settingRow(context, Icons.timer_outlined, l.focusDuration,
                      '${settings.focusDurationMinutes} min',
                      onTap: () => _showDurationPicker(context, notifier,
                          settings.focusDurationMinutes, true)),
                  _divider(context),
                  _settingRow(context, Icons.coffee_outlined, l.breakDuration,
                      '${settings.breakDurationMinutes} min',
                      onTap: () => _showDurationPicker(context, notifier,
                          settings.breakDurationMinutes, false)),
                  _divider(context),
                  _settingRow(context, Icons.tune_outlined, l.habitRigidity,
                      HabitRigidity.values[settings.habitRigidityIndex.clamp(0, 2)].label,
                      onTap: () => _showRigidityPicker(context, notifier, settings.habitRigidityIndex)),
                ]),
              ),
              const SizedBox(height: 24),

              // ── DATA & STORAGE ──
              _sectionLabel(l.dataAndStorage, context),
              const SizedBox(height: 8),
              _card(
                context,
                child: Column(children: [
                  _settingRow(context, Icons.cloud_off_outlined, l.offlineModeActive,
                      null, subtitle: l.offlineSubtitle),
                  _divider(context),
                  _settingRow(context, Icons.download_outlined, l.exportData, null,
                      valueColor: AppColors.primary,
                      trailing: const Icon(Icons.ios_share, size: 18,
                          color: AppColors.primary),
                      onTap: () => _exportData(context, ref)),
                  _divider(context),
                  _settingRow(context, Icons.delete_outline, l.resetAllData, null,
                      valueColor: AppColors.error,
                      onTap: () => _confirmReset(context, ref, l)),
                ]),
              ),
              const SizedBox(height: 24),

              // ── ABOUT ──
              _sectionLabel(l.about, context),
              const SizedBox(height: 8),
              _card(
                context,
                child: Column(children: [
                  _settingRow(context, Icons.info_outline, l.aboutFocusFlow, null,
                      trailing: Icon(Icons.chevron_right, size: 20,
                          color: context.textMuted),
                      onTap: () => _showAboutDialog(context, l)),
                  _divider(context),
                  _settingRow(context, Icons.person_outline, l.contactDeveloper, null,
                      trailing: Icon(Icons.chevron_right, size: 20,
                          color: context.textMuted),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ContactDeveloperScreen()))),
                ]),
              ),
              const SizedBox(height: 32),

              // ── Footer ──
              Center(
                child: Column(children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.all_inclusive,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 8),
                  Text('FocusFlow ${AppConstants.appVersion}',
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text('${AppConstants.appMadeWith}  •  ${AppConstants.appNoCloud}',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                          color: context.textMuted)),
                ]),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context, AppLocalizations l) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withAlpha(80),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.all_inclusive,
                  color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('FocusFlow',
                style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appTagline,
                style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                    color: context.textSecondary)),
            const SizedBox(height: 16),
            Text(l.designedBy,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                    fontWeight: FontWeight.w600, color: context.textPrimary)),
            const SizedBox(height: 8),
            Text('${AppConstants.appVersion}\n${AppConstants.appNoCloud}',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                    color: context.textMuted)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK',
                style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600,
                    color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, SettingsNotifier notifier, String current) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Language / اللغة',
              style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Text('🇺🇸', style: TextStyle(fontSize: 24)),
            title: Text(AppLocalizations.of(context).english),
            trailing: current == 'en'
                ? const Icon(Icons.check_circle, color: AppColors.primary)
                : null,
            onTap: () {
              notifier.setLanguage('en');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Text('🇸🇦', style: TextStyle(fontSize: 24)),
            title: Text(AppLocalizations.of(context).arabic),
            trailing: current == 'ar'
                ? const Icon(Icons.check_circle, color: AppColors.primary)
                : null,
            onTap: () {
              notifier.setLanguage('ar');
              Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String text, BuildContext context) {
    return Text(text,
        style: TextStyle(fontFamily: 'Inter', fontSize: 12,
            fontWeight: FontWeight.w600, color: context.textMuted,
            letterSpacing: 1.5));
  }

  Widget _card(BuildContext context, {required Widget child}) {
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

  Widget _settingRow(BuildContext context, IconData icon, String title, String? value,
      {String? subtitle, Color? valueColor, Widget? trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(icon, size: 20, color: valueColor ?? AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: valueColor ?? context.textPrimary)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle, style: TextStyle(fontFamily: 'Inter',
                        fontSize: 12, color: context.textMuted)),
                  ),
              ],
            ),
          ),
          if (value != null)
            Text(value, style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                color: context.textMuted)),
          if (trailing != null) ...[const SizedBox(width: 4), trailing],
          if (value != null && trailing == null)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(Icons.chevron_right, size: 18,
                  color: context.textMuted),
            ),
        ]),
      ),
    );
  }

  Widget _divider(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Divider(color: context.dividerColor.withAlpha(128), height: 1),
  );

  Widget _themeToggle(BuildContext context, int current, SettingsNotifier notifier, AppLocalizations l) {
    final labels = [l.light, l.dark, l.system];
    return Container(
      decoration: BoxDecoration(
        color: context.scaffoldColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final isSelected = current == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => notifier.setThemeMode(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? context.surfaceColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected
                      ? Border.all(color: context.dividerColor)
                      : null,
                ),
                child: Center(
                  child: Text(labels[i],
                      style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? context.textPrimary
                              : context.textMuted)),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  void _showDurationPicker(BuildContext context, SettingsNotifier notifier,
      int current, bool isFocus) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _DurationPickerSheet(
          current: current, isFocus: isFocus, notifier: notifier),
    );
  }

  void _showRigidityPicker(BuildContext context, SettingsNotifier notifier,
      int current) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _RigidityPickerSheet(current: current, notifier: notifier),
    );
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(databaseServiceProvider);
      final data = db.exportAllData();
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/focusflow_export.json');
      await file.writeAsString(jsonStr);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context).dataExportedTo} ${file.path}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context).exportFailed}: $e')),
        );
      }
    }
  }

  void _confirmReset(BuildContext context, WidgetRef ref, AppLocalizations l) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.resetAllData),
        content: Text(l.resetWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () {
              ref.read(databaseServiceProvider).clearAllData();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l.resetAllData)),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l.reset),
          ),
        ],
      ),
    );
  }
}

class _DurationPickerSheet extends StatefulWidget {
  final int current;
  final bool isFocus;
  final SettingsNotifier notifier;
  const _DurationPickerSheet({required this.current, required this.isFocus,
      required this.notifier});

  @override
  State<_DurationPickerSheet> createState() => _DurationPickerSheetState();
}

class _DurationPickerSheetState extends State<_DurationPickerSheet> {
  late int _value;
  @override
  void initState() { super.initState(); _value = widget.current; }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(widget.isFocus ? AppLocalizations.of(context).focusDuration : AppLocalizations.of(context).breakDuration,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 18,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        Text('$_value min', style: const TextStyle(fontFamily: 'Inter',
            fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary)),
        Slider(
          value: _value.toDouble(),
          min: widget.isFocus ? 5 : 1,
          max: widget.isFocus ? 120 : 30,
          divisions: widget.isFocus ? 23 : 29,
          activeColor: AppColors.primary,
          onChanged: (v) => setState(() => _value = v.round()),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (widget.isFocus) {
                widget.notifier.setFocusDuration(_value);
              } else {
                widget.notifier.setBreakDuration(_value);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: Text(AppLocalizations.of(context).save),
          ),
        ),
      ]),
    );
  }
}

class _RigidityPickerSheet extends StatelessWidget {
  final int current;
  final SettingsNotifier notifier;
  const _RigidityPickerSheet({required this.current, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(AppLocalizations.of(context).habitRigidity, style: const TextStyle(fontFamily: 'Inter',
            fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        ...List.generate(HabitRigidity.values.length, (i) {
          return ListTile(
            title: Text(HabitRigidity.values[i].label),
            leading: Radio<int>(
              value: i, groupValue: current,
              activeColor: AppColors.primary,
              onChanged: (v) {
                notifier.setHabitRigidity(v!);
                Navigator.pop(context);
              },
            ),
            onTap: () {
              notifier.setHabitRigidity(i);
              Navigator.pop(context);
            },
          );
        }),
      ]),
    );
  }
}
