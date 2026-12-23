import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'chart_parts.dart';

typedef WeightPoint = ({DateTime date, double kg});

/// Weight as a line over time. Touch it to read one value.
class WeightChart extends StatelessWidget {
  const WeightChart(this.points, {super.key});

  final List<WeightPoint> points;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall!;
    final dateFormat = DateFormat('d MMM');

    // The axis does not start at zero, because small changes matter here.
    final lowest = points.map((p) => p.kg).reduce(min);
    final highest = points.map((p) => p.kg).reduce(max);
    final step = niceStep(highest - lowest);

    // Real days on the axis, so gaps between dates keep their true width.
    final start = points.first.date;
    double x(DateTime date) =>
        (date.difference(start).inHours / 24).roundToDouble();
    final lastX = x(points.last.date);

    return Semantics(
      label:
          'Weight from ${dateFormat.format(start)} to '
          '${dateFormat.format(points.last.date)}: '
          '${chartNumber(points.first.kg)} to '
          '${chartNumber(points.last.kg)} kg',
      excludeSemantics: true,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: lastX,
          minY: ((lowest / step).ceil() - 1) * step,
          maxY: ((highest / step).floor() + 1) * step,
          borderData: FlBorderData(show: false),
          gridData: horizontalGrid(context, step),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: valueAxis(context, step),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                // Only the first and the last date.
                interval: max(1, lastX),
                reservedSize: 28,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                  child: Text(
                    dateFormat.format(
                      DateTime(
                        start.year,
                        start.month,
                        start.day + value.round(),
                      ),
                    ),
                    style: small,
                  ),
                ),
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItems: (spots) => [
                for (final spot in spots)
                  LineTooltipItem(
                    '${dateFormat.format(points[spot.spotIndex].date)}\n'
                    '${chartNumber(spot.y)} kg',
                    small.copyWith(color: colors.onInverseSurface),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final p in points) FlSpot(x(p.date), p.kg)],
              color: colors.primary,
              isStrokeCapRound: true,
              isStrokeJoinRound: true,
              dotData: FlDotData(
                // Only the latest value gets a dot.
                checkToShowDot: (spot, _) => spot.x == lastX,
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 5,
                  color: colors.primary,
                  strokeWidth: 2,
                  strokeColor: colors.surfaceContainerLow,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
