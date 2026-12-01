import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';

/// Custom BMI scale drawn with CustomPainter: four coloured category
/// sections with an animated pointer showing where the user's BMI falls.
class BmiScaleIndicator extends StatelessWidget {
  const BmiScaleIndicator({super.key, required this.bmi});

  /// The BMI to point at, or null to show the scale without a pointer.
  final double? bmi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = bmi;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value ?? _BmiScalePainter.minBmi),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return SizedBox(
          width: double.infinity,
          height: 64,
          child: CustomPaint(
            painter: _BmiScalePainter(
              bmi: value == null ? null : animated,
              pointerColor: theme.colorScheme.onSurface,
              labelColor: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}

class _BmiScalePainter extends CustomPainter {
  _BmiScalePainter({
    required this.bmi,
    required this.pointerColor,
    required this.labelColor,
  });

  static const double minBmi = 15;
  static const double maxBmi = 40;

  final double? bmi;
  final Color pointerColor;
  final Color labelColor;

  static const double _barTop = 20;
  static const double _barHeight = 12;

  /// Converts a BMI value to a horizontal position on the bar.
  double _x(double value, double width) {
    final clamped = value.clamp(minBmi, maxBmi);
    return (clamped - minBmi) / (maxBmi - minBmi) * width;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final bar = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, _barTop, width, _barHeight),
      const Radius.circular(6),
    );

    // 1. Four coloured category sections inside a rounded bar.
    canvas.save();
    canvas.clipRRect(bar);
    final sections = <(double, double, Color)>[
      (minBmi, 18.5, AppColors.water),
      (18.5, 25, AppColors.primary),
      (25, 30, AppColors.calories),
      (30, maxBmi, AppColors.error),
    ];
    for (final (start, end, color) in sections) {
      canvas.drawRect(
        Rect.fromLTRB(_x(start, width), _barTop, _x(end, width),
            _barTop + _barHeight),
        Paint()..color = color,
      );
    }
    canvas.restore();

    // 2. Boundary labels under the bar.
    for (final boundary in [18.5, 25.0, 30.0]) {
      final painter = TextPainter(
        text: TextSpan(
          text: boundary % 1 == 0
              ? boundary.toStringAsFixed(0)
              : boundary.toString(),
          style: TextStyle(fontSize: 11, color: labelColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(_x(boundary, width) - painter.width / 2,
            _barTop + _barHeight + 6),
      );
    }

    // 3. Pointer: a triangle above the bar and a ring on the bar.
    final value = bmi;
    if (value == null) return;
    final x = _x(value, width);

    final triangle = Path()
      ..moveTo(x - 7, 2)
      ..lineTo(x + 7, 2)
      ..lineTo(x, _barTop - 4)
      ..close();
    canvas.drawPath(triangle, Paint()..color = pointerColor);

    final centre = Offset(x, _barTop + _barHeight / 2);
    canvas.drawCircle(centre, 9, Paint()..color = Colors.white);
    canvas.drawCircle(
      centre,
      9,
      Paint()
        ..color = pointerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_BmiScalePainter oldDelegate) {
    return oldDelegate.bmi != bmi ||
        oldDelegate.pointerColor != pointerColor ||
        oldDelegate.labelColor != labelColor;
  }
}