import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/weekly_report.dart';
import '../../viewmodels/weekly_report_viewmodel.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/section_title.dart';

/// Weekly report calculated by the FitLife API backend service.
class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WeeklyReportViewModel>();
    final report = viewModel.report;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly report'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: viewModel.isLoading ? null : viewModel.load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _WeekSelector(viewModel: viewModel),
            const SizedBox(height: 12),
            if (viewModel.isOfflineCopy && report != null)
              InfoBanner(
                icon: Icons.cloud_off_outlined,
                color: AppColors.calories,
                message: 'Offline – showing the report saved on '
                    '${DateFormat('d MMM, h:mm a').format(viewModel.savedAt!)}. '
                    'Pull down to refresh when you are back online.',
              )
            else
              const InfoBanner(
                icon: Icons.cloud_outlined,
                message: 'This report is calculated by the FitLife server '
                    'from your saved records. The last report you open is '
                    'kept on this phone so you can view it offline.',
              ),
            const SizedBox(height: 16),
            if (report == null && viewModel.isLoading)
              _LoadingState(isSlow: viewModel.isSlow)
            else if (report == null && viewModel.errorMessage != null)
              _ErrorState(
                message: viewModel.errorMessage!,
                onRetry: viewModel.load,
              )
            else if (report != null) ...[
              if (viewModel.errorMessage != null &&
                  !viewModel.isOfflineCopy) ...[
                Text(
                  viewModel.errorMessage!,
                  style: const TextStyle(color: AppColors.error),
                ),
                const SizedBox(height: 12),
              ],
              if (viewModel.isLoading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 12),
              ],
              _ReportContent(report: report),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeekSelector extends StatelessWidget {
  const _WeekSelector({required this.viewModel});

  final WeeklyReportViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final range = '${Formatters.shortDate(viewModel.weekStart)} – '
        '${DateFormat('d MMM yyyy').format(viewModel.weekEnd)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Previous week',
              icon: const Icon(Icons.chevron_left),
              onPressed: viewModel.previousWeek,
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    viewModel.isCurrentWeek ? 'This week' : 'Week of',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    range,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Next week',
              icon: const Icon(Icons.chevron_right),
              onPressed: viewModel.isCurrentWeek ? null : viewModel.nextWeek,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.isSlow});

  final bool isSlow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          if (isSlow) ...[
            const SizedBox(height: 20),
            Text(
              'Waking up the server…',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'The server sleeps when it is not in use. The first report '
              'can take up to a minute.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EmptyStateWidget(
          icon: Icons.cloud_off_outlined,
          title: 'Report unavailable',
          message: message,
        ),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent({required this.report});

  final WeeklyReport report;

  String _hours(double? value) =>
      value == null ? '–' : '${Formatters.hours(value)} h';

  String _number(int? value, [String unit = '']) =>
      value == null ? '–' : '${Formatters.number(value)}$unit';

  @override
  Widget build(BuildContext context) {
    if (report.daysLogged == 0 && report.latestBmi == null) {
      return const EmptyStateWidget(
        icon: Icons.event_busy_outlined,
        title: 'No records this week',
        message: 'Add activities, water, sleep or workouts and they will '
            'appear in this report.',
      );
    }

    final goals = report.goals;
    final workoutProgress =
        (report.workoutGoalPercent / 100).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _OverviewCard(report: report),
        const SizedBox(height: 16),
        const SectionTitle('Summary'),
        _SummaryTile(
          icon: Icons.directions_walk,
          color: AppColors.steps,
          title: 'Steps',
          value: '${_number(report.stepsAverage)} / day',
          details: [
            'Total ${Formatters.number(report.stepsTotal)}',
            'Goal ${Formatters.number(goals.dailySteps)} met on '
                '${report.stepsDaysGoalMet} of 7 days',
          ],
        ),
        _SummaryTile(
          icon: Icons.local_fire_department_outlined,
          color: AppColors.calories,
          title: 'Calories burned',
          value: '${_number(report.caloriesAverage, ' kcal')} / day',
          details: [
            'Total ${Formatters.number(report.caloriesTotal)} kcal',
            'Goal ${Formatters.number(goals.dailyCalories)} kcal met on '
                '${report.caloriesDaysGoalMet} of 7 days',
          ],
        ),
        _SummaryTile(
          icon: Icons.water_drop_outlined,
          color: AppColors.water,
          title: 'Water',
          value: '${_number(report.waterAverageMl, ' ml')} / day',
          details: [
            'Goal ${Formatters.number(goals.dailyWaterMl)} ml met on '
                '${report.waterDaysGoalMet} of 7 days',
          ],
        ),
        _SummaryTile(
          icon: Icons.bedtime_outlined,
          color: AppColors.sleep,
          title: 'Sleep',
          value: '${_hours(report.sleepAverageHours)} / night',
          details: [
            '${report.sleepNightsLogged} of 7 nights logged',
            'Goal ${Formatters.hours(goals.dailySleepHours)} h met on '
                '${report.sleepNightsGoalMet} nights',
          ],
        ),
        _SummaryTile(
          icon: Icons.fitness_center,
          color: AppColors.workout,
          title: 'Workouts',
          value: Formatters.duration(report.workoutMinutes),
          details: [
            '${report.workoutCount} '
                '${report.workoutCount == 1 ? 'session' : 'sessions'}',
            '${report.workoutGoalPercent}% of the '
                '${Formatters.duration(report.workoutGoalMinutes)} weekly goal',
          ],
          progress: workoutProgress,
        ),
        if (report.latestBmi != null)
          _SummaryTile(
            icon: Icons.monitor_weight_outlined,
            color: AppColors.primary,
            title: 'Latest BMI',
            value: report.latestBmi!.toStringAsFixed(1),
            details: [_bmiLabel(report.latestBmiCategory)],
          ),
        const SizedBox(height: 16),
        const SectionTitle('Day by day'),
        _DailyTable(days: report.days),
      ],
    );
  }

  static String _bmiLabel(String? category) => switch (category) {
        'underweight' => 'Underweight',
        'healthy' => 'Healthy weight',
        'overweight' => 'Overweight',
        'obese' => 'Obesity',
        _ => 'BMI',
      };
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.insert_chart_outlined,
                  color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${report.daysLogged} of 7 days logged',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Totals and averages only count days with records.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.details,
    this.progress,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final List<String> details;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        value,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  for (final line in details)
                    Text(
                      line,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  if (progress != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        color: color,
                        backgroundColor: color.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyTable extends StatelessWidget {
  const _DailyTable({required this.days});

  final List<WeeklyReportDay> days;

  static String _value(num? value, String Function(num) format) =>
      value == null ? '–' : format(value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final header = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );
    final body = theme.textTheme.bodySmall;

    Widget row(List<String> cells, TextStyle? style, {bool bold = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            for (var i = 0; i < cells.length; i++)
              Expanded(
                flex: i == 0 ? 3 : 2,
                child: Text(
                  cells[i],
                  textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                  style: bold && i == 0
                      ? style?.copyWith(fontWeight: FontWeight.w600)
                      : style,
                ),
              ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          children: [
            row(['Day', 'Steps', 'Water', 'Sleep', 'Workout'], header),
            for (final day in days) ...[
              const Divider(height: 1),
              row(
                [
                  DateFormat('EEE d').format(day.date),
                  _value(day.steps, (v) => Formatters.number(v)),
                  _value(day.waterMl, (v) => '${Formatters.number(v)} ml'),
                  _value(day.sleepHours,
                      (v) => '${Formatters.hours(v.toDouble())} h'),
                  day.workoutCount == 0 ? '–' : '${day.workoutMinutes} min',
                ],
                body,
                bold: day.hasData,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
