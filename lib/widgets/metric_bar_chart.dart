import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/progress_data.dart';

/// Reusable daily bar chart (fl_chart) with a dashed goal line.
/// Grey stub = no data recorded. Coloured stub = a recorded value of 0.
class MetricBarChart extends StatelessWidget {
  const MetricBarChart({
    super.key,
    required this.days,
    required this.goal,
    required this.color,
    required this.unit,
    this.format,
    this.height = 180,
  });

  final List<DailyValue> days;
  final double goal;
  final Color color;
  final String unit;
  final String Function(double value)? format;
  final double height;

  String _format(double value) =>
      format?.call(value) ?? NumberFormat.decimalPattern().format(value.round());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recorded = days.map((d) => d.value).whereType<double>();
    final highest = recorded.isEmpty ? 0.0 : recorded.reduce(math.max);
    final maxY = math.max(math.max(highest, goal), 1.0) * 1.15;
    final stub = maxY * 0.02; // minimum visible bar height
    final isMonth = days.length > 7;

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          barGroups: [
            for (var i = 0; i < days.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: days[i].value == null
                        ? stub
                        : math.max(days[i].value!, stub),
                    color: days[i].value == null
                        ? theme.colorScheme.outlineVariant
                        : (goal > 0 && days[i].value! >= goal
                            ? color
                            : color.withValues(alpha: 0.55)),
                    width: isMonth ? 6 : 18,
                    borderRadius: BorderRadius.circular(isMonth ? 3 : 6),
                  ),
                ],
              ),
          ],
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= days.length) return const SizedBox.shrink();
                  // Month view: label every 5th day so labels don't overlap.
                  if (isMonth && i % 5 != 0 && i != days.length - 1) {
                    return const SizedBox.shrink();
                  }
                  final label = isMonth
                      ? '${days[i].day.day}'
                      : DateFormat('E').format(days[i].day).substring(0, 2);
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(label, style: theme.textTheme.labelSmall),
                  );
                },
              ),
            ),
          ),
          extraLinesData: goal > 0
              ? ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: goal,
                      color: color,
                      strokeWidth: 1.5,
                      dashArray: [6, 4],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                        labelResolver: (_) => 'Goal',
                      ),
                    ),
                  ],
                )
              : const ExtraLinesData(),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.inverseSurface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final day = days[group.x];
                final value = day.value;
                return BarTooltipItem(
                  '${DateFormat('d MMM').format(day.day)}\n'
                  '${value == null ? 'No data' : '${_format(value)} $unit'.trim()}',
                  TextStyle(
                    color: theme.colorScheme.onInverseSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}