import 'package:material_ui/material_ui.dart';
import '../../models/health_record_summary.dart';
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
}