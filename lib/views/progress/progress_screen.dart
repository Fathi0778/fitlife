import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/progress_data.dart';
import '../../routes/app_routes.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/bmi_trend_chart.dart';
import '../../widgets/health_progress_ring.dart';
import '../../widgets/metric_bar_chart.dart';
import '../../models/bmi_model.dart';

/// Progress tab: weekly/monthly charts and statistics from real records.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<ProgressViewModel>();
    final n = viewModel.period.days;

    if (!viewModel.isLoaded) {
      return Scaffold(
        appBar: AppBar(title: const Text('Progress')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final steps = viewModel.steps;
    final calories = viewModel.calories;
    final water = viewModel.water;
    final sleep = viewModel.sleep;
    final workouts = viewModel.workouts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          IconButton(
            tooltip: 'Weekly report',
            icon: const Icon(Icons.summarize_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.weeklyReport),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ProgressPeriod>(
              showSelectedIcon: false,
              segments: [
                for (final period in ProgressPeriod.values)
                  ButtonSegment(value: period, label: Text(period.label)),
              ],
              selected: {viewModel.period},
              onSelectionChanged: (selection) =>
                  viewModel.setPeriod(selection.first),
            ),
          ),
          if (viewModel.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              viewModel.errorMessage!,
              style: const TextStyle(color: AppColors.error),
            ),
          ],
          const SizedBox(height: 16),
          _CompletionCard(viewModel: viewModel),
          const SizedBox(height: 16),
          _MetricCard(
            title: 'Steps',
            icon: Icons.directions_walk,
            color: AppColors.steps,
            series: steps,
            unit: 'steps',
            stats: [
              ('Average', Formatters.number(steps.average.round())),
              ('Best day', Formatters.number(steps.best.round())),
              ('Goal met', '${steps.daysGoalMet} of $n days'),
            ],
          ),
          const SizedBox(height: 16),
          _MetricCard(
            title: 'Calories burned',
            icon: Icons.local_fire_department_outlined,
            color: AppColors.calories,
            series: calories,
            unit: 'kcal',
            stats: [
              ('Average', '${Formatters.number(calories.average.round())} kcal'),
              ('Total', '${Formatters.number(calories.total.round())} kcal'),
              ('Goal met', '${calories.daysGoalMet} of $n days'),
            ],
          ),
          const SizedBox(height: 16),
          _MetricCard(
            title: 'Water',
            icon: Icons.water_drop_outlined,
            color: AppColors.water,
            series: water,
            unit: 'ml',
            stats: [
              ('Average', '${Formatters.number(water.average.round())} ml'),
              ('Best day', '${Formatters.number(water.best.round())} ml'),
              ('Goal met', '${water.daysGoalMet} of $n days'),
            ],
          ),
          const SizedBox(height: 16),
          _MetricCard(
            title: 'Sleep',
            icon: Icons.bedtime_outlined,
            color: AppColors.sleep,
            series: sleep,
            unit: 'h',
            format: Formatters.hours,
            stats: [
              ('Average', '${Formatters.hours(sleep.average)} h'),
              ('Longest', '${Formatters.hours(sleep.best)} h'),
              ('Goal met', '${sleep.daysGoalMet} of $n nights'),
            ],
          ),
          const SizedBox(height: 16),
          _MetricCard(
            title: 'Workouts',
            icon: Icons.fitness_center,
            color: AppColors.workout,
            series: workouts,
            unit: 'min',
            stats: [
              ('Total', Formatters.duration(workouts.total.round())),
              ('Period goal',
                  Formatters.duration(viewModel.workoutPeriodGoal.round())),
              ('Active days', '${workouts.daysWithData} of $n'),
            ],
          ),
          const SizedBox(height: 16),
          _BmiCard(records: viewModel.bmiInPeriod),
          const SizedBox(height: 16),
          Text(
            'Statistics are calculated from your recorded data. Grey bars '
            'mean nothing was recorded that day.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.viewModel});

  final ProgressViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final completion = viewModel.completion;
    final n = viewModel.period.days;
    final allMet = completion.daysGoalMet;
    final workoutPercent = (viewModel.workoutPeriodProgress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                HealthProgressRing(
                  progress: completion.average,
                  label: 'average',
                  size: 100,
                  strokeWidth: 10,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Goal completion',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text('$allMet of $n days with all daily goals met'),
                      const SizedBox(height: 4),
                      Text(
                        'Workout goal: $workoutPercent% of the '
                        '${viewModel.period.label.toLowerCase()} target',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (completion.hasData)
              MetricBarChart(
                days: completion.days,
                goal: 1,
                color: AppColors.primary,
                unit: '',
                format: (value) => '${(value * 100).round()}%',
                height: 140,
              )
            else
              Text(
                'No records in this period yet.',
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            const SizedBox(height: 8),
            Text(
              'Daily completion of your step, calorie, water and sleep goals '
              '(each capped at 100%). This is goal progress, not a medical '
              'assessment.',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.series,
    required this.unit,
    required this.stats,
    this.format,
  });

  final String title;
  final IconData icon;
  final Color color;
  final MetricSeries series;
  final String unit;
  final List<(String, String)> stats;
  final String Function(double value)? format;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!series.hasData)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No ${title.toLowerCase()} recorded in this period.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ),
              )
            else ...[
              MetricBarChart(
                days: series.days,
                goal: series.goal,
                color: color,
                unit: unit,
                format: format,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (label, value) in stats)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              value,
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Text(
                            label,
                            style: theme.textTheme.labelSmall
                                ?.copyWith(color: muted),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BmiCard extends StatelessWidget {
  const _BmiCard({required this.records});

  final List<BmiModel> records;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.monitor_weight_outlined,
                      size: 18, color: AppColors.secondary),
                ),
                const SizedBox(width: 10),
                Text(
                  'BMI trend',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (records.length < 2)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Save at least two BMI results in this period to see a trend.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ),
              )
            else ...[
              BmiTrendChart(records: records),
              const SizedBox(height: 8),
              Text(
                'Dashed lines show the category boundaries (18.5, 25, 30).',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}