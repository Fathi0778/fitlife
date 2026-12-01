import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';
import '../models/bmi_model.dart';

/// Line chart (fl_chart) of BMI results over time, oldest first.
/// Dashed lines mark the category boundaries 18.5, 25 and 30.
class BmiTrendChart extends StatelessWidget {
  const BmiTrendChart({super.key, required this.records});

  final List<BmiModel> records;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = records.map((r) => r.bmi).toList();
    final minY = (values.reduce(math.min) - 2).floorToDouble();
    final maxY = (values.reduce(math.max) + 2).ceilToDouble();
    final interval = (maxY - minY) <= 12 ? 2.0 : 5.0;
    final labelStyle = theme.textTheme.labelSmall;

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < values.length; i++)
                  FlSpot(i.toDouble(), values[i]),
              ],
              isCurved: true,
              preventCurveOverShooting: true,
              color: AppColors.secondary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.secondary.withValues(alpha: 0.12),
              ),
            ),
          ],
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: interval,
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
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: interval,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(value.toStringAsFixed(0), style: labelStyle),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (value != i.toDouble() || i < 0 || i >= records.length) {
                    return const SizedBox.shrink();
                  }
                  if (records.length > 6 && i.isOdd && i != records.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      DateFormat('d/M').format(records[i].measuredAt),
                      style: labelStyle,
                    ),
                  );
                },
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              for (final boundary in [18.5, 25.0, 30.0])
                if (boundary > minY && boundary < maxY)
                  HorizontalLine(
                    y: boundary,
                    color: theme.colorScheme.outline,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
            ],
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.inverseSurface,
              getTooltipItems: (spots) => spots
                  .map((spot) => LineTooltipItem(
                        '${DateFormat('d MMM').format(records[spot.x.toInt()].measuredAt)}\n'
                        'BMI ${spot.y.toStringAsFixed(1)}',
                        TextStyle(
                          color: theme.colorScheme.onInverseSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}