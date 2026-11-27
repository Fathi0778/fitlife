/// The user's personal targets, stored at users/{uid}/goals/daily_goals.
class GoalModel {
  final int dailySteps;
  final int dailyCalories;
  final int dailyWaterMl;
  final double dailySleepHours;
  final int weeklyWorkoutMinutes;

  const GoalModel({
    required this.dailySteps,
    required this.dailyCalories,
    required this.dailyWaterMl,
    required this.dailySleepHours,
    required this.weeklyWorkoutMinutes,
  });

  /// Starting values for new users. They are general starting points that
  /// users can change, not medical recommendations.
  static const GoalModel defaults = GoalModel(
    dailySteps: 8000,
    dailyCalories: 500,
    dailyWaterMl: 2000,
    dailySleepHours: 8,
    weeklyWorkoutMinutes: 150,
  );

  Map<String, dynamic> toMap() {
    return {
      'dailySteps': dailySteps,
      'dailyCalories': dailyCalories,
      'dailyWaterMl': dailyWaterMl,
      'dailySleepHours': dailySleepHours,
      'weeklyWorkoutMinutes': weeklyWorkoutMinutes,
    };
  }

  factory GoalModel.fromMap(Map<String, dynamic> map) {
    return GoalModel(
      dailySteps: (map['dailySteps'] as num?)?.toInt() ?? defaults.dailySteps,
      dailyCalories:
          (map['dailyCalories'] as num?)?.toInt() ?? defaults.dailyCalories,
      dailyWaterMl:
          (map['dailyWaterMl'] as num?)?.toInt() ?? defaults.dailyWaterMl,
      dailySleepHours: (map['dailySleepHours'] as num?)?.toDouble() ??
          defaults.dailySleepHours,
      weeklyWorkoutMinutes: (map['weeklyWorkoutMinutes'] as num?)?.toInt() ??
          defaults.weeklyWorkoutMinutes,
    );
  }
}