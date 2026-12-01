import 'package:material_ui/material_ui.dart';
import '../../core/constants/record_styles.dart';
import '../../models/bmi_model.dart';

/// Coloured label for a BMI category.
class BmiCategoryBadge extends StatelessWidget {
  const BmiCategoryBadge({super.key, required this.category});

  final BmiCategory category;

  @override
  Widget build(BuildContext context) {
    final color = RecordStyles.bmiCategoryColor(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// The required health note shown with BMI results.
const String bmiDisclaimer =
    'BMI is a general screening measure for adults. It does not diagnose '
    'any health condition and does not account for muscle mass, age or body '
    'shape. Speak to a health professional for personal advice.';