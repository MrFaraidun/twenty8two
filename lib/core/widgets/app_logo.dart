import 'dart:math';
import 'package:flutter/material.dart';

/// The 20-8-2 logo drawn entirely in code (no external assets).
/// Colors come directly from the app's theme:
///   • Background:   #1A1C19  (AppTheme.background)
///   • Accent/text:  #B9FF00  (AppTheme.primaryAccent) — lime green
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  static const Color _bg = Color(0xFF1A1C19);
  static const Color _lime = Color(0xFFB9FF00);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // ── Background circle ─────────────────────────────────────────────────
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = _bg);

    // ── Outer ring — three segments (lime, semi-transparent, semi-transparent)
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08
      ..strokeCap = StrokeCap.round;

    // Segment angles: 20 = large, 8 = medium, 2 = small
    // Proportional: total 30 units → 20/30 , 8/30 , 2/30 (with gaps)
    final total = 30.0;
    const gap = 0.07; // radians

    double arcAngle(double units) => (units / total) * 2 * pi - gap;

    double startAngle = -pi / 2; // top

    // Segment 1 — 20 (sit) — fully lit
    ringPaint.color = _lime;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.84),
      startAngle,
      arcAngle(20),
      false,
      ringPaint,
    );
    startAngle += arcAngle(20) + gap;

    // Segment 2 — 8 (stand) — dimmed
    ringPaint.color = _lime.withAlpha(100);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.84),
      startAngle,
      arcAngle(8),
      false,
      ringPaint,
    );
    startAngle += arcAngle(8) + gap;

    // Segment 3 — 2 (move) — most dimmed
    ringPaint.color = _lime.withAlpha(50);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.84),
      startAngle,
      arcAngle(2),
      false,
      ringPaint,
    );

    // ── Centre text: "20·8·2" ─────────────────────────────────────────────
    final textPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '20',
            style: TextStyle(
              color: _lime,
              fontSize: r * 0.36,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
              height: 1,
            ),
          ),
          TextSpan(
            text: '·',
            style: TextStyle(
              color: _lime.withAlpha(180),
              fontSize: r * 0.22,
              fontWeight: FontWeight.w300,
              height: 1.4,
            ),
          ),
          TextSpan(
            text: '8',
            style: TextStyle(
              color: _lime.withAlpha(200),
              fontSize: r * 0.30,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          TextSpan(
            text: '·',
            style: TextStyle(
              color: _lime.withAlpha(180),
              fontSize: r * 0.22,
              fontWeight: FontWeight.w300,
              height: 1.4,
            ),
          ),
          TextSpan(
            text: '2',
            style: TextStyle(
              color: _lime.withAlpha(140),
              fontSize: r * 0.24,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
