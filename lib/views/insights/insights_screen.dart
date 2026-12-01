import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/insight.dart';
import '../../viewmodels/insights_viewmodel.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/section_title.dart';

/// Shows every insight, grouped by type, plus an explanation of the rules.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  static IconData categoryIcon(InsightCategory category) => switch (category) {
        InsightCategory.steps => Icons.directions_walk,
        InsightCategory.water => Icons.water_drop_outlined,
        InsightCategory.sleep => Icons.bedtime_outlined,
        InsightCategory.workout => Icons.fitness_center,
        InsightCategory.goals => Icons.flag_outlined,
        InsightCategory.consistency => Icons.insights,
      };

  static Color categoryColor(InsightCategory category) => switch (category) {
        InsightCategory.steps => AppColors.steps,
        InsightCategory.water => AppColors.water,
        InsightCategory.sleep => AppColors.sleep,
        InsightCategory.workout => AppColors.workout,
        InsightCategory.goals => AppColors.primary,
        InsightCategory.consistency => AppColors.secondary,
      };

  static Color typeColor(InsightType type) => switch (type) {
        InsightType.achievement => AppColors.primary,
        InsightType.suggestion => AppColors.calories,
        InsightType.trend => AppColors.water,
        InsightType.info => AppColors.textMuted,
      };

  static String typeHeading(InsightType type) => switch (type) {
        InsightType.achievement => '🎉 Achievements',
        InsightType.suggestion => '💡 Suggestions',
        InsightType.trend => '📈 Trends',
        InsightType.info => 'ℹ️ Info',
      };

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<InsightsViewModel>();
    final insights = viewModel.insights;

    return Scaffold(
      appBar: AppBar(title: const Text('Smart insights')),
      body: !viewModel.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                const InfoBanner(
                  icon: Icons.lightbulb_outline,
                  color: AppColors.secondary,
                  message: 'Personalised tips based on your own records and '
                      'goals. They are calculated on your phone with simple '
                      'rules, work offline, and are not medical advice.',
                ),
                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    viewModel.errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: 20),
                for (final type in InsightType.values)
                  if (insights.any((i) => i.type == type)) ...[
                    SectionTitle(typeHeading(type)),
                    for (final insight in insights.where((i) => i.type == type))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InsightCard(insight: insight),
                      ),
                    const SizedBox(height: 8),
                  ],
                const _HowItWorks(),
              ],
            ),
    );
  }
}

/// One insight with its category icon, type badge and basis.
class InsightCard extends StatelessWidget {
  const InsightCard({super.key, required this.insight});

  final Insight insight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = InsightsScreen.categoryColor(insight.category);
    final badgeColor = InsightsScreen.typeColor(insight.type);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(InsightsScreen.categoryIcon(insight.category),
                  color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight.title,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(insight.message),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          insight.type.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: badgeColor,
                          ),
                        ),
                      ),
                      Text(
                        insight.basis,
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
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

/// Explains the rules so users (and markers) can see how insights work.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  static const List<String> _rules = [
    'Today: compares your steps, water and sleep with your selected goals.',
    'Water: after 2 PM, a reminder appears if you are below half your target.',
    'Workouts: from Thursday, a reminder appears if you are below half your '
        'weekly goal.',
    'Sleep: your 7-day average is compared with your sleep target.',
    'Streaks: 3 or more days in a row meeting a goal is celebrated.',
    'Trends: the last 7 days are compared with the 7 days before. A change '
        'of 10% or more is reported.',
    'Weekly comparisons need at least 3 days of data, so early insights '
        'focus on today.',
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.help_outline),
        title: const Text('How insights work'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final rule in _rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(rule)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}