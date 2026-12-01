/// The kinds of health records in FitLife.
enum HealthRecordType {
  activity,
  workout,
  water,
  sleep,
  bmi;

  String get label => switch (this) {
        HealthRecordType.activity => 'Activity',
        HealthRecordType.workout => 'Workout',
        HealthRecordType.water => 'Water',
        HealthRecordType.sleep => 'Sleep',
        HealthRecordType.bmi => 'BMI',
      };
}

/// A short, display-ready summary of any record. Used by the dashboard's
/// "Recent activity" list and the History screen.
class HealthRecordSummary {
  final HealthRecordType type;
  final String id;
  final String title;
  final String detail;
  final DateTime date;

  /// False for records where the clock time isn't meaningful.
  final bool hasTime;

  /// True while the change is saved on the phone but not yet on the server.
  final bool isPending;

  /// The original model (ActivityModel, WorkoutModel, ...), used to
  /// open the right edit screen and to undo a delete.
  final Object? source;

  const HealthRecordSummary({
    required this.type,
    required this.id,
    required this.title,
    required this.detail,
    required this.date,
    this.hasTime = true,
    this.isPending = false,
    this.source,
  });
}