import 'package:material_ui/material_ui.dart';
import '../../models/bmi_model.dart';
import '../../models/health_record_summary.dart';
import '../../models/sleep_model.dart';
import '../../models/workout_model.dart';
import 'app_colors.dart';

/// The icon and colour used for each record type, so they look the same
/// everywhere in the app.
class RecordStyles {
  RecordStyles._();

  static IconData icon(HealthRecordType type) => switch (type) {
        HealthRecordType.activity => Icons.directions_walk,
        HealthRecordType.workout => Icons.fitness_center,
        HealthRecordType.water => Icons.water_drop_outlined,
        HealthRecordType.sleep => Icons.bedtime_outlined,
        HealthRecordType.bmi => Icons.monitor_weight_outlined,
      };

  static Color color(HealthRecordType type) => switch (type) {
        HealthRecordType.activity => AppColors.steps,
        HealthRecordType.workout => AppColors.workout,
        HealthRecordType.water => AppColors.water,
        HealthRecordType.sleep => AppColors.sleep,
        HealthRecordType.bmi => AppColors.secondary,
      };

  static IconData workoutIcon(WorkoutType type) => switch (type) {
        WorkoutType.walking => Icons.directions_walk,
        WorkoutType.running => Icons.directions_run,
        WorkoutType.cycling => Icons.directions_bike,
        WorkoutType.yoga => Icons.self_improvement,
        WorkoutType.strength => Icons.fitness_center,
        WorkoutType.cardio => Icons.monitor_heart_outlined,
        WorkoutType.other => Icons.sports_gymnastics,
      };

  /// Poor = red, Fair = orange, Good = blue, Excellent = green.
  static Color sleepQualityColor(SleepQuality quality) => switch (quality) {
        SleepQuality.poor => AppColors.error,
        SleepQuality.fair => AppColors.calories,
        SleepQuality.good => AppColors.water,
        SleepQuality.excellent => AppColors.primary,
      };

  /// Matches the colours on the BMI scale indicator.
  static Color bmiCategoryColor(BmiCategory category) => switch (category) {
        BmiCategory.underweight => AppColors.water,
        BmiCategory.healthy => AppColors.primary,
        BmiCategory.overweight => AppColors.calories,
        BmiCategory.obese => AppColors.error,
      };
}