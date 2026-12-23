import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The parts that the bar chart and the line chart draw in the same way.

String chartNumber(double value) => NumberFormat('#,##0.#').format(value);

/// The distance between grid lines: 1, 2 or 5 times a power of ten, so the
/// numbers on the axis are round. Gives about three lines.
double niceStep(double span) {
  if (span <= 0) return 10;
  final rough = span / 3;
  final power = pow(10, (log(rough) / ln10).floor()).toDouble();
  return [1, 2, 5, 10].map((n) => n * power).firstWhere((s) => s >= rough);
}

/// Numbers on the left side, one for each grid line.
AxisTitles valueAxis(BuildContext context, double step) => AxisTitles(
  sideTitles: SideTitles(
    showTitles: true,
    interval: step,
    reservedSize: 40,
    getTitlesWidget: (value, _) =>
        Text(chartNumber(value), style: Theme.of(context).textTheme.bodySmall),
  ),
);

FlGridData horizontalGrid(BuildContext context, double step) => FlGridData(
  drawVerticalLine: false,
  horizontalInterval: step,
  getDrawingHorizontalLine: (_) => FlLine(
    color: Theme.of(context).colorScheme.outlineVariant,
    strokeWidth: 1,
  ),
);
