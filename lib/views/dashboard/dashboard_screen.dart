import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/record_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/health_record_summary.dart';
import '../../routes/app_routes.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/health_progress_ring.dart';
import '../../widgets/health_summary_card.dart';
import '../../widgets/section_title.dart';
import '../../widgets/sync_status_banner.dart';
import '../../widgets/water_progress_widget.dart';
import '../../models/insight.dart';
import '../../viewmodels/insights_viewmodel.dart';

/// Home tab: today's health summary.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenTrack,
    required this.onOpenProfile,
  });

  final VoidCallback onOpenTrack;
  final VoidCallback onOpenProfile;

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _addWater(BuildContext context, int amountMl) {
    context.read<DashboardViewModel>().addWater(amountMl);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Added $amountMl ml of water')));
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DashboardViewModel>();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => viewModel.ensureCurrentDay());

    final profile = context.watch<ProfileViewModel>();
    final authName = context.watch<AuthViewModel>().firstName;
    final firstName =
        profile.firstName.isNotEmpty ? profile.firstName : authName;
    final fullName =
        profile.fullName.isNotEmpty ? profile.fullName : firstName;
    final greeting =
        firstName.isEmpty ? _timeGreeting() : '${_timeGreeting()}, $firstName';
    final goals = viewModel.goals;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            _Header(
              dateText: DateFormat('EEEE, d MMMM').format(DateTime.now()),
              greeting: greeting,
              initials: Formatters.initials(fullName),
              onProfileTap: onOpenProfile,
            ),
            const SizedBox(height: 16),
            const SyncStatusBanner(),
            const SizedBox(height: 16),
            _ScoreCard(
              score: viewModel.healthScore,
              completed: viewModel.goalsCompleted,
              total: viewModel.totalGoals,
            ),
            const SizedBox(height: 16),
            _SummaryGrid(
              children: [
                HealthSummaryCard(
                  title: 'Steps',
                  icon: Icons.directions_walk,
                  color: AppColors.steps,
                  currentValue:
                      viewModel.hasActivity ? viewModel.steps.toDouble() : null,
                  targetValue: goals.dailySteps.toDouble(),
                  unit: 'steps',
                ),
                HealthSummaryCard(
                  title: 'Calories burned',
                  icon: Icons.local_fire_department_outlined,
                  color: AppColors.calories,
                  currentValue: viewModel.hasCalories
                      ? viewModel.totalCalories.toDouble()
                      : null,
                  targetValue: goals.dailyCalories.toDouble(),
                  unit: 'kcal',
                ),
                HealthSummaryCard(
                  title: 'Water',
                  icon: Icons.water_drop_outlined,
                  color: AppColors.water,
                  currentValue:
                      viewModel.hasWater ? viewModel.waterMl.toDouble() : null,
                  targetValue: goals.dailyWaterMl.toDouble(),
                  unit: 'ml',
                ),
                HealthSummaryCard(
                  title: 'Sleep',
                  icon: Icons.bedtime_outlined,
                  color: AppColors.sleep,
                  currentValue: viewModel.hasSleep ? viewModel.sleepHours : null,
                  targetValue: goals.dailySleepHours,
                  unit: 'h',
                  format: Formatters.hours,
                ),
                HealthSummaryCard(
                  title: 'Workouts this week',
                  icon: Icons.fitness_center,
                  color: AppColors.workout,
                  currentValue: viewModel.hasWorkoutsThisWeek
                      ? viewModel.weeklyWorkoutMinutes.toDouble()
                      : null,
                  targetValue: goals.weeklyWorkoutMinutes.toDouble(),
                  unit: 'min',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _WaterCard(
              currentMl: viewModel.waterMl,
              targetMl: goals.dailyWaterMl,
              onAdd: (amount) => _addWater(context, amount),
            ),
            const SizedBox(height: 16),
            _QuickAddCard(onOpenTrack: onOpenTrack),
            const SizedBox(height: 16),
            const _InsightCard(),
            const SizedBox(height: 24),
            const SectionTitle('Recent activity'),
            _RecentCard(records: viewModel.recentRecords),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.dateText,
    required this.greeting,
    required this.initials,
    required this.onProfileTap,
  });

  final String dateText;
  final String greeting;
  final String initials;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateText,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                greeting,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: 'Profile',
          child: InkWell(
            onTap: onProfileTap,
            customBorder: const CircleBorder(),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Text(
                initials,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.score,
    required this.completed,
    required this.total,
  });

  final double score;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            HealthProgressRing(progress: score),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily health score',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text('$completed of $total goals reached'),
                  const SizedBox(height: 10),
                  Text(
                    'Shows how much of your selected goals you have '
                    'completed today. It is not a medical assessment.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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

/// Two cards per row. If there is an odd number, the last card is full width.
class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final half = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (var i = 0; i < children.length; i++)
              SizedBox(
                width: (children.length.isOdd && i == children.length - 1)
                    ? constraints.maxWidth
                    : half,
                child: children[i],
              ),
          ],
        );
      },
    );
  }
}

class _WaterCard extends StatelessWidget {
  const _WaterCard({
    required this.currentMl,
    required this.targetMl,
    required this.onAdd,
  });

  final int currentMl;
  final int targetMl;
  final ValueChanged<int> onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reached = targetMl > 0 && currentMl >= targetMl;
    final remaining = (targetMl - currentMl).clamp(0, targetMl);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Tapping the card opens the full Water tracker.
        onTap: () => Navigator.pushNamed(context, AppRoutes.water),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              WaterProgressWidget(currentMl: currentMl, targetMl: targetMl),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Water intake',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Formatters.number(currentMl)} of '
                      '${Formatters.number(targetMl)} ml',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reached
                          ? '🎉 You reached your water goal today!'
                          : '${Formatters.number(remaining)} ml to go',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: reached
                            ? AppColors.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => onAdd(250),
                            child: const Text('+250 ml'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => onAdd(500),
                            child: const Text('+500 ml'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAddCard extends StatelessWidget {
  const _QuickAddCard({required this.onOpenTrack});

  final VoidCallback onOpenTrack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open(String route) => Navigator.pushNamed(context, route);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Quick add',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenTrack,
                  child: const Text('All trackers'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _QuickAction(
                  icon: Icons.directions_walk,
                  label: 'Activity',
                  color: AppColors.steps,
                  onTap: () => open(AppRoutes.activity),
                ),
                _QuickAction(
                  icon: Icons.fitness_center,
                  label: 'Workout',
                  color: AppColors.workout,
                  onTap: () => open(AppRoutes.workout),
                ),
                _QuickAction(
                  icon: Icons.bedtime_outlined,
                  label: 'Sleep',
                  color: AppColors.sleep,
                  onTap: () => open(AppRoutes.sleep),
                ),
                _QuickAction(
                  icon: Icons.monitor_weight_outlined,
                  label: 'BMI',
                  color: AppColors.secondary,
                  onTap: () => open(AppRoutes.bmi),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<InsightsViewModel>();
    final Insight? insight = viewModel.isLoaded ? viewModel.topInsight : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.insights),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.lightbulb_outline,
                    color: AppColors.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      insight?.title ?? 'Smart insight',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      insight?.message ?? 'Loading your insights...',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'See all insights',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.records});

  final List<HealthRecordSummary> records;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    if (records.isEmpty) {
      return const Card(
        child: EmptyStateWidget(
          icon: Icons.history,
          title: 'Nothing recorded today',
          message: 'Your records for today will appear here.',
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < records.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: RecordStyles.color(records[i].type)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  RecordStyles.icon(records[i].type),
                  size: 20,
                  color: RecordStyles.color(records[i].type),
                ),
              ),
              title: Text(records[i].title),
              subtitle: Text(
                records[i].hasTime
                    ? '${records[i].detail} · ${Formatters.time(records[i].date)}'
                    : records[i].detail,
              ),
              trailing: records[i].isPending
                  ? Tooltip(
                      message: 'Saved on this device, waiting to sync',
                      child: Icon(Icons.cloud_upload_outlined,
                          size: 20, color: muted),
                    )
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}