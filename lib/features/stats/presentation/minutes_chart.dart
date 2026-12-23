import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import 'chart_parts.dart';

/// Active minutes as one bar per day, or per month for a year.
/// Press a bar to read its value.
class MinutesChart extends StatelessWidget {
  const MinutesChart({required this.trend, required this.range, super.key});

  final List<TrendPoint> trend;
  final StatsRange range;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall!;
    final most = trend.map((p) => p.minutes).reduce(max).toDouble();
    final step = niceStep(most);
    final (dateFormat, barWidth, labelEvery) = switch (range) {
      StatsRange.week => (DateFormat('EEE'), 20.0, 1),
      StatsRange.month => (DateFormat('d MMM'), 6.0, 7),
      StatsRange.year => (DateFormat('MMM'), 14.0, 3),
    };

    return Semantics(
      label:
          'Bar chart. ${trend.where((p) => p.minutes > 0).map((p) => '${dateFormat.format(p.date)}: ${p.minutes} minutes').join(', ')}',
      excludeSemantics: true,
      child: BarChart(
        BarChartData(
          maxY: max(step, (most / step).ceil() * step),
          alignment: BarChartAlignment.spaceBetween,
          borderData: FlBorderData(show: false),
          gridData: horizontalGrid(context, step),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: valueAxis(context, step),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  if (index % labelEvery != 0) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      dateFormat.format(trend[index].date),
                      style: small,
                      softWrap: false,
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItem: (_, index, bar, _) => BarTooltipItem(
                '${dateFormat.format(trend[index].date)}\n'
                '${chartNumber(bar.toY)} min',
                small.copyWith(color: colors.onInverseSurface),
              ),
            ),
          ),
          barGroups: [
            for (final (index, point) in trend.indexed)
              BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: point.minutes.toDouble(),
                    width: barWidth,
                    color: colors.primary,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(3),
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
