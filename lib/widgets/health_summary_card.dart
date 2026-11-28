import 'package:material_ui/material_ui.dart';
import '../core/utils/formatters.dart';

/// Reusable card showing one health value against its goal.
class HealthSummaryCard extends StatelessWidget {
  const HealthSummaryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.currentValue,
    required this.targetValue,
    required this.unit,
    this.progress,
    this.format,
  });

  final String title;
  final IconData icon;
  final Color color;

  /// null means nothing has been recorded ("No data"), which is shown
  /// differently from a recorded value of 0.
  final double? currentValue;
  final double targetValue;
  final String unit;

  /// Optional override. By default: current ÷ target, capped at 0–100%.
  final double? progress;

  /// Optional custom number format (e.g. hours with one decimal place).
  final String Function(double value)? format;

  String _format(double value) =>
      format?.call(value) ?? Formatters.number(value.round());

  double get _progress {
    final override = progress;
    if (override != null) return override.clamp(0.0, 1.0).toDouble();
    final current = currentValue;
    if (current == null || targetValue <= 0) return 0;
    return (current / targetValue).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final current = currentValue;
    final hasData = current != null;
    final value = _progress;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const Spacer(),
                Text(
                  hasData ? '${(value * 100).round()}%' : '—',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: hasData ? color : muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                hasData ? '${_format(current)} $unit' : 'No data',
                style: hasData
                    ? theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)
                    : theme.textTheme.titleMedium?.copyWith(color: muted),
              ),
            ),
            Text(
              'Goal: ${_format(targetValue)} $unit',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: value,
              minHeight: 6,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      ),
    );
  }
}