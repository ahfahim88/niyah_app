import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// The "no goals yet" state: a prompt with a curved arrow pointing at the FAB.
class EmptyGoalsView extends StatelessWidget {
  const EmptyGoalsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: const Alignment(0, -0.15),
          child: Text(
            'No goal here, Please\nadd new goal',
            textAlign: TextAlign.center,
            style: AppTextStyles.h2(),
          ),
        ),
        Positioned(
          right: 40,
          bottom: 20,
          child: CustomPaint(
            size: const Size(120, 220),
            painter: _ArrowPainter(),
          ),
        ),
      ],
    );
  }
}

/// A hand-drawn style curved arrow pointing down-right to the FAB.
class _ArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.15, 0)
      ..cubicTo(
        size.width * 0.55,
        size.height * 0.25,
        size.width * 0.95,
        size.height * 0.45,
        size.width * 0.78,
        size.height * 0.92,
      );
    canvas.drawPath(path, paint);

    final tip = Offset(size.width * 0.78, size.height * 0.92);
    canvas.drawLine(tip, tip.translate(-18, -10), paint);
    canvas.drawLine(tip, tip.translate(4, -22), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
