import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';

/// Custom water glass drawn with CustomPainter. The water level rises
/// with an animation as the user records water.
class WaterProgressWidget extends StatelessWidget {
  const WaterProgressWidget({
    super.key,
    required this.currentMl,
    required this.targetMl,
    this.width = 84,
    this.height = 124,
  });

  final int currentMl;
  final int targetMl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level =
        targetMl <= 0 ? 0.0 : (currentMl / targetMl).clamp(0.0, 1.0).toDouble();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: level),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(width, height),
                painter: _GlassPainter(
                  level: value,
                  waterColor: AppColors.water,
                  outlineColor: theme.colorScheme.outlineVariant,
                ),
              ),
              Text(
                '${(value * 100).round()}%',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: value > 0.55 ? Colors.white : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({
    required this.level,
    required this.waterColor,
    required this.outlineColor,
  });

  final double level;
  final Color waterColor;
  final Color outlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final glass = RRect.fromRectAndRadius(rect, const Radius.circular(18));

    // Keep everything inside the rounded glass shape.
    canvas.save();
    canvas.clipRRect(glass);
    canvas.drawRRect(glass, Paint()..color = waterColor.withValues(alpha: 0.08));

    // Water with a wavy surface made from a sine curve.
    final waterTop = size.height * (1 - level);
    final amplitude = (level > 0 && level < 1) ? 5.0 : 0.0;
    final path = Path()..moveTo(0, waterTop);
    for (double x = 0; x <= size.width; x++) {
      final y = waterTop + math.sin((x / size.width) * 4 * math.pi) * amplitude;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [waterColor.withValues(alpha: 0.7), waterColor],
        ).createShader(rect),
    );
    canvas.restore();

    // Glass outline.
    canvas.drawRRect(
      glass,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Level marks at 25%, 50% and 75%.
    final tickPaint = Paint()
      ..color = outlineColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final fraction in [0.25, 0.5, 0.75]) {
      final y = size.height * (1 - fraction);
      canvas.drawLine(
          Offset(size.width - 16, y), Offset(size.width - 6, y), tickPaint);
    }
  }

  @override
  bool shouldRepaint(_GlassPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.waterColor != waterColor ||
        oldDelegate.outlineColor != outlineColor;
  }
}