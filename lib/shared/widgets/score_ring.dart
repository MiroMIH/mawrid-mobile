import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

class ScoreRing extends StatelessWidget {
  final double score; // 0-100
  final double size;

  const ScoreRing({super.key, required this.score, this.size = 44});

  Color get _color {
    if (score >= 70) return AppColors.success;
    if (score >= 40) return AppColors.amber;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(score: score, color: _color),
        child: Center(
          child: Text(
            score.toInt().toString(),
            style: GoogleFonts.syne(
              fontSize: size * 0.30,
              fontWeight: FontWeight.w700,
              color: _color,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double score;
  final Color color;

  _RingPainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 6) / 2;
    const startAngle = -pi / 2;
    final sweepAngle = 2 * pi * (score / 100);

    // Background ring
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      2 * pi,
      false,
      Paint()
        ..color = const Color(0xFF2A2A28)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    // Score arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.score != score;
}
