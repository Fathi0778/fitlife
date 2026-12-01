/// The kind of insight, used for the badge and sorting.
enum InsightType {
  achievement,
  suggestion,
  trend,
  info;

  String get label => switch (this) {
        InsightType.achievement => 'Achievement',
        InsightType.suggestion => 'Suggestion',
        InsightType.trend => 'Trend',
        InsightType.info => 'Info',
      };
}

/// The health area an insight is about, used for the icon and colour.
enum InsightCategory { steps, water, sleep, workout, goals, consistency }

/// One personalised, rule-based insight.
class Insight {
  final String id;
  final InsightType type;
  final InsightCategory category;
  final String title;
  final String message;

  /// Which data the insight is based on, e.g. "Today" or "Last 7 days".
  final String basis;

  /// Higher numbers are shown first.
  final int priority;

  const Insight({
    required this.id,
    required this.type,
    required this.category,
    required this.title,
    required this.message,
    required this.basis,
    required this.priority,
  });
}