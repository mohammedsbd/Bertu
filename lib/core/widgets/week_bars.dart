import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

/// Active minutes for the seven days of a week. One day stands out.
class WeekBars extends StatelessWidget {
  const WeekBars({required this.points, required this.highlighted, super.key});

  final List<TrendPoint> points;
  final DateTime highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final highest = points.fold(
      0,
      (max, p) => p.minutes > max ? p.minutes : max,
    );

    return Semantics(
      label: [
        for (final p in points)
          '${DateFormat.EEEE().format(p.date)} ${p.minutes} minutes',
      ].join(', '),
      excludeSemantics: true,
      child: BarChart(
        BarChartData(
          // Room above the tallest bar, and a scale even when all are zero.
          maxY: highest == 0 ? 30 : highest * 1.25,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItem: (_, _, rod, _) => BarTooltipItem(
                '${rod.toY.round()} min',
                text.bodySmall!.copyWith(color: colors.onInverseSurface),
              ),
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (x, _) {
                  final date = points[x.toInt()].date;
                  final isToday = date == highlighted.dateOnly;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      DateFormat.E().format(date).substring(0, 1),
                      style: text.bodySmall?.copyWith(
                        color: isToday ? colors.onSurface : null,
                        fontWeight: isToday ? FontWeight.w700 : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (final (x, point) in points.indexed)
              BarChartGroupData(
                x: x,
                barRods: [
                  BarChartRodData(
                    toY: point.minutes.toDouble(),
                    width: 20,
                    color: point.date == highlighted.dateOnly
                        ? colors.primary
                        : colors.primary.withValues(alpha: 0.35),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
