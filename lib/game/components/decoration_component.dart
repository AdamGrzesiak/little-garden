import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../../app/theme.dart';

/// Renders the cozy miniature garden cottage, flowering bushes,
/// chimney smoke puffs, and a pastel watering can.
class DecorationComponent extends Component {
  DecorationComponent({super.priority = 12});

  double _time = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    _drawBackBushes(canvas);
    _drawCottage(canvas, const Offset(-68, -48));
    _drawWateringCan(canvas, const Offset(118, 22));
  }

  void _drawBackBushes(Canvas canvas) {
    // Cozy rounded bush cluster behind the cottage and along the right fence
    _drawBush(canvas, const Offset(-120, -26), 19, withBlossoms: true);
    _drawBush(canvas, const Offset(-104, -36), 15, withBlossoms: false);
    _drawBush(canvas, const Offset(16, -68), 18, withBlossoms: true);
    _drawBush(canvas, const Offset(36, -60), 14, withBlossoms: false);
    _drawBush(canvas, const Offset(124, -22), 17, withBlossoms: true);
  }

  void _drawBush(
    Canvas canvas,
    Offset center,
    double radius, {
    required bool withBlossoms,
  }) {
    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, radius * 0.42),
        width: radius * 2.1,
        height: radius * 0.9,
      ),
      Paint()..color = GardenColors.forestGreen.withValues(alpha: 0.35),
    );

    // Base dark foliage
    canvas.drawCircle(
      center.translate(0, 2),
      radius,
      Paint()..color = GardenColors.forestGreen,
    );

    // Layered sunlit puffs
    final leafLight = Paint()..color = GardenColors.leafGreen;
    final leafHighlight = Paint()..color = const Color(0xFFC7DF9E);
    canvas.drawCircle(center.translate(-radius * 0.4, -2), radius * 0.68, leafLight);
    canvas.drawCircle(center.translate(radius * 0.36, -1), radius * 0.64, leafLight);
    canvas.drawCircle(center.translate(-2, -radius * 0.25), radius * 0.66, leafHighlight);

    if (withBlossoms) {
      final pink = Paint()..color = GardenColors.softPink;
      final cream = Paint()..color = const Color(0xFFFFF8DC);
      canvas.drawCircle(center.translate(-radius * 0.38, -4), 3.2, pink);
      canvas.drawCircle(center.translate(radius * 0.28, -6), 2.8, cream);
      canvas.drawCircle(center.translate(2, 2), 2.6, pink);
    }
  }

  void _drawCottage(Canvas canvas, Offset origin) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);

    // Soft drop shadow
    canvas.drawOval(
      const Rect.fromLTWH(-44, 6, 92, 34),
      Paint()..color = GardenColors.forestGreen.withValues(alpha: 0.42),
    );

    // Left sunlit wall
    final leftWall = Path()
      ..moveTo(-36, -10)
      ..lineTo(0, 12)
      ..lineTo(0, 32)
      ..lineTo(-36, 12)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = const Color(0xFFFFF4E0));

    // Right shaded wall
    final rightWall = Path()
      ..moveTo(0, 12)
      ..lineTo(36, -8)
      ..lineTo(36, 14)
      ..lineTo(0, 32)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = const Color(0xFFE8D5B7));

    // Subtle timber wall beams
    final beamPaint = Paint()
      ..color = GardenColors.woodDark.withValues(alpha: 0.55)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(0, 12), const Offset(0, 32), beamPaint);
    canvas.drawLine(const Offset(-36, -8), const Offset(-36, 12), beamPaint);
    canvas.drawLine(const Offset(36, -6), const Offset(36, 14), beamPaint);

    // Cozy arched wooden front door on right wall (facing the stone path)
    final doorPath = Path()
      ..moveTo(12, 25)
      ..lineTo(12, 10)
      ..quadraticBezierTo(18, 2, 24, 6)
      ..lineTo(24, 19)
      ..close();
    canvas.drawPath(doorPath, Paint()..color = GardenColors.woodDark);
    canvas.drawPath(
      doorPath.shift(const Offset(-0.8, 0)),
      Paint()..color = const Color(0xFFB57F52),
    );
    // Tiny gold doorknob
    canvas.drawCircle(
      const Offset(21.5, 14),
      1.6,
      Paint()..color = GardenColors.coinGold,
    );

    // Warm glowing round window on left wall
    const winCenter = Offset(-18, 9);
    canvas.drawCircle(winCenter, 8.2, Paint()..color = GardenColors.woodDark);
    canvas.drawCircle(winCenter, 6.6, Paint()..color = const Color(0xFFFFE6A3));
    canvas.drawCircle(
      winCenter.translate(-1.5, -1.5),
      2.6,
      Paint()..color = const Color(0xFFFFFBE6),
    );
    final mullion = Paint()
      ..color = GardenColors.woodDark
      ..strokeWidth = 1.3;
    canvas.drawLine(
      winCenter.translate(-6.5, 0),
      winCenter.translate(6.5, 0),
      mullion,
    );
    canvas.drawLine(
      winCenter.translate(0, -6.5),
      winCenter.translate(0, 6.5),
      mullion,
    );

    // Cute chimney behind roof
    final chimney = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, -48, 12, 24),
      const Radius.circular(3),
    );
    canvas.drawRRect(chimney, Paint()..color = const Color(0xFFCFA794));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8.5, -50, 15, 5),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFFB38672),
    );

    // Animated drifting chimney smoke puffs
    for (var i = 0; i < 3; i++) {
      final cycle = (_time * 0.42 + i / 3) % 1.0;
      final px = 16 + math.sin(cycle * 4.5 + i) * 6 + cycle * 9;
      final py = -53 - cycle * 28;
      final radius = 3.2 + cycle * 5.2;
      final alpha = (1.0 - cycle) * 0.55;
      canvas.drawCircle(
        Offset(px, py),
        radius,
        Paint()..color = const Color(0xFFFFFCF5).withValues(alpha: alpha),
      );
    }

    // Rounded cozy pastel roof (front-left slope + front-right slope)
    final roofBack = Path()
      ..moveTo(-43, -6)
      ..quadraticBezierTo(-18, -42, 0, -46)
      ..quadraticBezierTo(18, -42, 43, -6)
      ..quadraticBezierTo(20, 14, 0, 16)
      ..quadraticBezierTo(-20, 14, -43, -6)
      ..close();
    canvas.drawPath(
      roofBack,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0B7B3), // Warm soft pink highlight
            GardenColors.softPink,
            Color(0xFFCA807B), // Shaded terracotta pink
          ],
        ).createShader(const Rect.fromLTWH(-44, -48, 88, 66)),
    );

    // Roof ridge highlight
    final ridgePaint = Paint()
      ..color = const Color(0xFFFFE5E0).withValues(alpha: 0.7)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(-2, -43), const Offset(0, 12), ridgePaint);

    // Soft roof eave trim
    final eavePaint = Paint()
      ..color = const Color(0xFFB56E69)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(roofBack, eavePaint);

    canvas.restore();
  }

  void _drawWateringCan(Canvas canvas, Offset pos) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Shadow
    canvas.drawOval(
      const Rect.fromLTWH(-10, 4, 20, 8),
      Paint()..color = GardenColors.forestGreen.withValues(alpha: 0.35),
    );

    // Spout
    final spoutPaint = Paint()
      ..color = const Color(0xFF7FA3BC)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(5, 0), const Offset(13, -7), spoutPaint);
    canvas.drawCircle(
      const Offset(14, -8),
      2.6,
      Paint()..color = GardenColors.warmCream,
    );

    // Handle
    final handlePaint = Paint()
      ..color = const Color(0xFF7FA3BC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawArc(
      const Rect.fromLTWH(-13, -9, 10, 12),
      math.pi * 0.5,
      math.pi,
      false,
      handlePaint,
    );

    // Rounded sky-blue body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -7, 14, 14),
        const Radius.circular(5),
      ),
      Paint()..color = GardenColors.skyBlue,
    );
    canvas.drawOval(
      const Rect.fromLTWH(-4.5, -5, 5, 3),
      Paint()..color = const Color(0xFFD8EAF5),
    );

    canvas.restore();
  }
}
