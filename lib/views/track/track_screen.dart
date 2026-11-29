import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';

/// Track tab: entry point to all health trackers.
class TrackScreen extends StatelessWidget {
  const TrackScreen({super.key});

  static const List<_TrackOption> _options = [
    _TrackOption('Activity', 'Steps and calories burned',
        Icons.directions_walk, AppColors.steps, AppRoutes.activity),
    _TrackOption('Workout', 'Exercise sessions', Icons.fitness_center,
        AppColors.workout, AppRoutes.workout),
    _TrackOption('Water', 'Daily water intake', Icons.water_drop_outlined,
        AppColors.water, AppRoutes.water),
    _TrackOption('Sleep', 'Bedtime and sleep quality', Icons.bedtime_outlined,
        AppColors.sleep, AppRoutes.sleep),
    _TrackOption('BMI', 'Body mass index calculator',
        Icons.monitor_weight_outlined, AppColors.secondary, null),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _options.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final option = _options[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: option.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(option.icon, color: option.color),
              ),
              title: Text(
                option.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(option.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                final route = option.route;
                if (route != null) {
                  Navigator.pushNamed(context, route);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${option.title} tracker will be added in a later phase.'),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}

/// Simple data holder for one tracker option.
class _TrackOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String? route;

  const _TrackOption(this.title, this.subtitle, this.icon, this.color, this.route);
}