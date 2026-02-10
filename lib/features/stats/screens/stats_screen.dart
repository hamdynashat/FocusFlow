import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_helper.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/localization_extensions.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/stats_provider.dart';

/// Stats screen — matches UI image.
/// UX constraint: no more than 2 charts visible without scrolling.
/// Layout: streak card, summary row, weekly focus chart, daily tracking, life balance.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final now = DateTime.now();
    final weekDates = AppDateUtils.weekDates(now);

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildStreakCard(context, stats),
              const SizedBox(height: 16),
              _buildSummaryRow(context, stats),
              const SizedBox(height: 24),
              _buildWeeklyFocusChart(context, stats, weekDates, now),
              const SizedBox(height: 24),
              _buildDailyTracking(context, stats),
              const SizedBox(height: 24),
              _buildLifeBalance(context, stats),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context).yourProgress,
                style: TextStyle(fontFamily: 'Inter', fontSize: 28,
                    fontWeight: FontWeight.w700, color: context.textPrimary)),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context).keepMomentum,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                    color: context.textMuted)),
          ],
        ),
        // Placeholder for future calendar/history feature
        IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () {},
            color: context.textSecondary),
      ],
    );
  }

  Widget _buildStreakCard(BuildContext context, StatsData stats) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8),
            blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: AppColors.primaryLight.withAlpha(77),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.local_fire_department,
                        color: AppColors.primary, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(AppLocalizations.of(context).currentStreak,
                      style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                          fontWeight: FontWeight.w600, color: AppColors.primary,
                          letterSpacing: 1.0)),
                ]),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${stats.currentStreak}',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 40,
                            fontWeight: FontWeight.w700, color: context.textPrimary)),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(AppLocalizations.of(context).days, style: TextStyle(fontFamily: 'Inter',
                          fontSize: 16, color: context.textMuted)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(stats.currentStreak > 0
                    ? AppLocalizations.of(context).onFire
                    : AppLocalizations.of(context).startStreak,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                        color: context.textSecondary)),
              ],
            ),
          ),
          // Circular streak indicator
          SizedBox(
            width: 56,
            height: 56,
            child: CustomPaint(
              painter: _StreakRingPainter(
                progress: (stats.currentStreak % 7) / 7.0,
                color: AppColors.primary,
                bgColor: AppColors.primaryLight.withAlpha(77),
              ),
              child: const Center(
                child: Icon(Icons.bolt, color: AppColors.primary, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context, StatsData stats) {
    return Row(
      children: [
        _summaryCard(context, Icons.timer_outlined, AppLocalizations.of(context).total,
            '${stats.totalFocusMinutes ~/ 60}h'),
        const SizedBox(width: 12),
        _summaryCard(context, Icons.check_circle_outline, AppLocalizations.of(context).done,
            '${stats.totalTasksDone}'),
        const SizedBox(width: 12),
        _summaryCard(context, Icons.trending_up, AppLocalizations.of(context).rate,
            '${stats.completionRate.round()}%'),
      ],
    );
  }

  Widget _summaryCard(BuildContext context, IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(5),
              blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontFamily: 'Inter', fontSize: 11,
              fontWeight: FontWeight.w500, color: context.textMuted,
              letterSpacing: 0.8)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontFamily: 'Inter', fontSize: 18,
              fontWeight: FontWeight.w700, color: context.textPrimary)),
        ]),
      ),
    );
  }

  Widget _buildWeeklyFocusChart(BuildContext context, StatsData stats, List<DateTime> weekDates, DateTime now) {
    final maxVal = stats.weeklyCompletionCounts.fold<int>(1, (a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8),
            blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppLocalizations.of(context).weeklyFocus, style: TextStyle(fontFamily: 'Inter', fontSize: 17,
                    fontWeight: FontWeight.w600, color: context.textPrimary)),
                const SizedBox(height: 2),
                Text(AppLocalizations.of(context).weeklyFocusSubtitle,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                        color: context.textMuted)),
              ]),
              // Placeholder trend indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(26),
                    borderRadius: BorderRadius.circular(8)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.arrow_upward, size: 12, color: AppColors.success),
                  SizedBox(width: 2),
                  Text('12%', style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                      fontWeight: FontWeight.w600, color: AppColors.success)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal.toDouble() + 1,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i > 6) return const SizedBox.shrink();
                        final isToday = weekDates[i].weekday == now.weekday;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            AppDateUtils.dayOfWeekLetter(weekDates[i], AppLocalizations.of(context).languageCode),
                            style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                                  color: isToday ? AppColors.primary : context.textMuted)),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(7, (i) {
                  final isToday = weekDates[i].weekday == now.weekday;
                  return BarChartGroupData(x: i, barRods: [
                    BarChartRodData(
                      toY: stats.weeklyCompletionCounts[i].toDouble(),
                      color: isToday ? AppColors.primary : AppColors.primaryLight,
                      width: 20,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ]);
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTracking(BuildContext context, StatsData stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8),
            blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(AppLocalizations.of(context).dailyTracking, style: TextStyle(fontFamily: 'Inter',
            fontSize: 17, fontWeight: FontWeight.w600,
            color: context.textPrimary)),
        const SizedBox(height: 16),
        _trackingRow(context, Icons.access_time, AppLocalizations.of(context).plannedTime,
            AppDateUtils.formatDurationPadded(stats.plannedTimeMinutes, AppLocalizations.of(context).hoursShort, AppLocalizations.of(context).minutesShort),
            context.textMuted, stats.plannedTimeMinutes.toDouble(),
            stats.plannedTimeMinutes > 0 ? stats.plannedTimeMinutes.toDouble() : 1),
        const SizedBox(height: 12),
        _trackingRow(context, Icons.timelapse, AppLocalizations.of(context).actualFocus,
            AppDateUtils.formatDurationPadded(stats.actualFocusMinutes, AppLocalizations.of(context).hoursShort, AppLocalizations.of(context).minutesShort),
            AppColors.primary, stats.actualFocusMinutes.toDouble(),
            stats.plannedTimeMinutes > 0 ? stats.plannedTimeMinutes.toDouble() : 1),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(AppLocalizations.of(context).efficiency, style: TextStyle(fontFamily: 'Inter', fontSize: 11,
              fontWeight: FontWeight.w500, color: context.textMuted,
              letterSpacing: 0.8)),
          Text('${stats.efficiency.round()}%', style: TextStyle(fontFamily: 'Inter',
              fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary)),
        ]),
      ]),
    );
  }

  Widget _trackingRow(BuildContext context, IconData icon, String label, String value,
      Color barColor, double current, double max) {
    return Column(children: [
      Row(children: [
        Icon(icon, size: 18, color: barColor),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontFamily: 'Inter', fontSize: 14,
            color: barColor == AppColors.primary ? AppColors.primary : context.textSecondary)),
        const Spacer(),
        Text(value, style: TextStyle(fontFamily: 'Inter', fontSize: 14,
            fontWeight: FontWeight.w600, color: context.textPrimary)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: (current / max).clamp(0.0, 1.0),
          backgroundColor: context.dividerColor.withAlpha(77),
          valueColor: AlwaysStoppedAnimation<Color>(barColor),
          minHeight: 6,
        ),
      ),
    ]);
  }

  Widget _buildLifeBalance(BuildContext context, StatsData stats) {
    final areas = stats.lifeAreaDistribution;
    final areaColors = {
      LifeArea.work.localizedLabel(context): AppColors.areaWork,
      LifeArea.health.localizedLabel(context): AppColors.areaHealth,
      LifeArea.learning.localizedLabel(context): AppColors.areaLearning,
      LifeArea.personal.localizedLabel(context): AppColors.areaPersonal,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8),
            blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(AppLocalizations.of(context).lifeBalance, style: TextStyle(fontFamily: 'Inter',
            fontSize: 17, fontWeight: FontWeight.w600,
            color: context.textPrimary)),
        const SizedBox(height: 4),
        Text(AppLocalizations.of(context).distribution, style: TextStyle(fontFamily: 'Inter',
            fontSize: 12, color: context.textMuted)),
        const SizedBox(height: 16),
        Row(children: [
          // Donut chart
          SizedBox(
            width: 120, height: 120,
            child: areas.isEmpty
                ? Center(child: Text(AppLocalizations.of(context).noData,
                    style: TextStyle(fontSize: 12, color: context.textMuted)))
                : PieChart(PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 32,
                    sections: areas.entries.map((e) {
                      return PieChartSectionData(
                        value: e.value,
                        color: areaColors[e.key] ?? AppColors.primary,
                        radius: 22,
                        showTitle: false,
                      );
                    }).toList(),
                  )),
          ),
          const SizedBox(width: 24),
          // Legend
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LifeArea.work.localizedLabel(context),
                LifeArea.health.localizedLabel(context),
                LifeArea.learning.localizedLabel(context),
                LifeArea.personal.localizedLabel(context)
              ].map((area) {
                final pct = areas[area] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Container(width: 10, height: 10,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                            color: areaColors[area] ?? AppColors.primary)),
                    const SizedBox(width: 8),
                    Text(area, style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                        color: context.textSecondary)),
                    const Spacer(),
                    Text('${pct.round()}%', style: TextStyle(fontFamily: 'Inter',
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: context.textPrimary)),
                  ]),
                );
              }).toList(),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _StreakRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;
  _StreakRingPainter({required this.progress, required this.color, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, bgPaint);
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      progress * 6.2832,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StreakRingPainter old) =>
      old.progress != progress || old.color != color || old.bgColor != bgColor;
}
