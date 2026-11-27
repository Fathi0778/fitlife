import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/date_keys.dart';
import 'model_utils.dart';

/// Standard adult BMI categories. BMI is a general screening measure,
/// not a medical diagnosis.
enum BmiCategory {
  underweight,
  healthy,
  overweight,
  obese;

  String get label => switch (this) {
        BmiCategory.underweight => 'Underweight',
        BmiCategory.healthy => 'Healthy weight',
        BmiCategory.overweight => 'Overweight',
        BmiCategory.obese => 'Obesity',
      };

  String get range => switch (this) {
        BmiCategory.underweight => 'Below 18.5',
        BmiCategory.healthy => '18.5 – 24.9',
        BmiCategory.overweight => '25 – 29.9',
        BmiCategory.obese => '30 and above',
      };
}

/// One BMI calculation: users/{uid}/bmi_records/{autoId}.
class BmiModel {
  final String id;
  final DateTime measuredAt;
  final double heightCm;
  final double weightKg;
  final bool isPending;

  const BmiModel({
    required this.id,
    required this.measuredAt,
    required this.heightCm,
    required this.weightKg,
    this.isPending = false,
  });

  /// BMI = weight (kg) ÷ height (m)², rounded to 1 decimal place.
  static double calculate(double heightCm, double weightKg) {
    final heightM = heightCm / 100;
    final value = weightKg / (heightM * heightM);
    return double.parse(value.toStringAsFixed(1));
  }

  static BmiCategory categoryFor(double bmi) {
    if (bmi < 18.5) return BmiCategory.underweight;
    if (bmi < 25) return BmiCategory.healthy;
    if (bmi < 30) return BmiCategory.overweight;
    return BmiCategory.obese;
  }

  double get bmi => calculate(heightCm, weightKg);

  BmiCategory get category => categoryFor(bmi);

  DateTime get date => DateKeys.startOfDay(measuredAt);

  String get dateKey => DateKeys.of(measuredAt);

  Map<String, dynamic> toMap() => {
        'date': Timestamp.fromDate(measuredAt),
        'dateKey': dateKey,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'bmi': bmi,
        'category': category.name,
      };

  factory BmiModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? const <String, dynamic>{};
    return BmiModel(
      id: doc.id,
      measuredAt: readTimestamp(map['date']) ?? readDay(map),
      heightCm: readDouble(map['heightCm']),
      weightKg: readDouble(map['weightKg']),
      isPending: doc.metadata.hasPendingWrites,
    );
  }
}