import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/goal_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/empty_state_widget.dart';

/// Home tab. Full health summaries are added in Phase 7.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateFormat('EEEE, d MMMM').format(DateTime.now());

    final profileName = context.watch<ProfileViewModel>().firstName;
    final authName = context.watch<AuthViewModel>().firstName;
    final firstName = profileName.isNotEmpty ? profileName : authName;
    final greeting = firstName.isEmpty ? 'Hello 👋' : 'Hello, $firstName 👋';

    final goals = context.watch<GoalViewModel>().goals;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              today,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text(
              greeting,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your targets',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    _TargetRow(
                      icon: Icons.directions_walk,
                      color: AppColors.steps,
                      label: 'Steps',
                      value: '${Formatters.number(goals.dailySteps)} a day',
                    ),
                    _TargetRow(
                      icon: Icons.local_fire_department_outlined,
                      color: AppColors.calories,
                      label: 'Calories burned',
                      value: '${Formatters.number(goals.dailyCalories)} kcal a day',
                    ),
                    _TargetRow(
                      icon: Icons.water_drop_outlined,
                      color: AppColors.water,
                      label: 'Water',
                      value: '${Formatters.number(goals.dailyWaterMl)} ml a day',
                    ),
                    _TargetRow(
                      icon: Icons.bedtime_outlined,
                      color: AppColors.sleep,
                      label: 'Sleep',
                      value: '${Formatters.hours(goals.dailySleepHours)} h a night',
                    ),
                    _TargetRow(
                      icon: Icons.fitness_center,
                      color: AppColors.workout,
                      label: 'Workouts',
                      value: '${goals.weeklyWorkoutMinutes} min a week',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const EmptyStateWidget(
              icon: Icons.favorite_outline,
              title: 'Your dashboard is on its way',
              message:
                  'Your daily health score, summaries and smart insights will appear here.',
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}