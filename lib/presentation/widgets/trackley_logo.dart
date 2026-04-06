import 'dart:math';
import 'package:flutter/material.dart';

/// Original Trackley logo — a stylized "T" formed by two overlapping arcs
/// (representing infinite habit loops / time) with a bold vertical axis
/// (discipline / consistency) and a sharp upward tick (pushing the limit).
/// Drawn with CustomPaint so it is fully vector, crisp at any size, and
/// completely original — no AI imagery involved.
class TrackleyLogo extends StatelessWidget {
  final double size;
  const TrackleyLogo({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoPainter(),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    // ── Background pill ──────────────────────────────────────────────────────
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0F172A), Color(0xFF1E293B)], // Sleek Slate 900 -> 800
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(size.width * 0.24),
    );
    canvas.drawRRect(bgRect, bgPaint);

    // ── Outer arc (habit loop — top half) ────────────────────────────────────
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.07
      ..shader = const LinearGradient(
        colors: [Color(0xFF007AFF), Color(0xFF60A5FA)], // Crystal Blue scale
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy + size.height * 0.04), radius: r * 0.58),
      pi,          // start at left
      pi,          // sweep 180° (top arc)
      false,
      arcPaint,
    );

    // ── Inner arc (time ring — smaller, offset down) ─────────────────────────
    final innerArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.055
      ..shader = const LinearGradient(
        colors: [Color(0xFF10B981), Color(0xFF007AFF)], // Emerald to Blue
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.35));

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy + size.height * 0.16), radius: r * 0.33),
      0,           // start at right
      pi,          // sweep 180° (bottom arc)
      false,
      innerArcPaint,
    );

    // ── Vertical spine (discipline / pillar) ─────────────────────────────────
    final spinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.075
      ..shader = const LinearGradient(
        colors: [Color(0xFF007AFF), Color(0xFF6366F1)], // Blue to Indigo
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(cx - 4, cy * 0.22, 8, cy * 1.56));

    canvas.drawLine(
      Offset(cx, cy * 0.22),
      Offset(cx, cy * 1.78),
      spinePaint,
    );

    // ── Upward tick (pushing the limit) ──────────────────────────────────────
    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * 0.065
      ..color = const Color(0xFF6366F1); // Indigo accent

    final tickPath = Path()
      ..moveTo(cx - r * 0.28, cy * 0.50)
      ..lineTo(cx, cy * 0.22)
      ..lineTo(cx + r * 0.28, cy * 0.50);

    canvas.drawPath(tickPath, tickPaint);

    // ── Small dot accent (habit checkpoint) ───────────────────────────────────
    final dotPaint = Paint()
      ..color = const Color(0xFF10B981) // Emerald accent
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(cx + r * 0.55, cy + size.height * 0.20),
      size.width * 0.045,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
