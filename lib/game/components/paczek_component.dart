import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';

import '../../app/theme.dart';

/// Cute living plant character PACZEK with idle breathing, blinking,
/// leaf sway, and joyful happy/pet tap reaction with floating hearts.
class PaczekComponent extends PositionComponent with TapCallbacks {
  PaczekComponent({
    required this.onTapped,
    required Vector2 position,
    super.priority = 25,
  }) : super(
          position: position,
          size: Vector2(56, 66),
          anchor: Anchor.bottomCenter,
        );

  final VoidCallback onTapped;

  double _time = 0;
  double _happyTimer = 0;
  double _blinkTimer = 2.8;
  bool _isBlinking = false;
  bool isSelected = false;

  bool get isHappy => _happyTimer > 0;

  void triggerHappyReaction() {
    _happyTimer = 1.4;
  }

  @override
  void onTapUp(TapUpEvent event) {
    triggerHappyReaction();
    onTapped();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;

    if (_happyTimer > 0) {
      _happyTimer = math.max(0, _happyTimer - dt);
    }

    // Gentle natural eye blink cycle
    _blinkTimer -= dt;
    if (_blinkTimer <= 0) {
      if (_isBlinking) {
        _isBlinking = false;
        _blinkTimer = 2.4 + (math.sin(_time * 3.1).abs() * 2.0);
      } else {
        _isBlinking = true;
        _blinkTimer = 0.13;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final groundY = size.y - 6;

    // Gentle idle breathing + joyful hop when petted
    final idleBreath = math.sin(_time * 2.8) * 0.035;
    final hopPhase = _happyTimer > 0 ? (_happyTimer / 1.4) : 0.0;
    final hopOffset = _happyTimer > 0
        ? -math.sin(hopPhase * math.pi * 2).abs() * 11.0
        : math.sin(_time * 2.8) * -1.4;

    final scaleX = 1.0 - idleBreath + (_happyTimer > 0 ? 0.05 : 0.0);
    final scaleY = 1.0 + idleBreath;

    // 1. Soft selection ring if PACZEK is currently focused
    if (isSelected) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, groundY), width: 42, height: 18),
        Paint()
          ..color = const Color(0xFFFFF4C4).withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }

    // 2. Soft elliptical shadow on the grass
    final shadowScale = 1.0 - (hopOffset.abs() / 45.0).clamp(0.0, 0.28);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, groundY),
        width: 34 * shadowScale,
        height: 12 * shadowScale,
      ),
      Paint()..color = GardenColors.forestGreen.withValues(alpha: 0.42),
    );

    canvas.save();
    canvas.translate(cx, groundY + hopOffset);
    canvas.scale(scaleX, scaleY);

    // 3. Cute little stubby feet
    final footPaint = Paint()..color = GardenColors.forestGreen;
    canvas.drawOval(const Rect.fromLTWH(-12, -5, 9, 6), footPaint);
    canvas.drawOval(const Rect.fromLTWH(3, -5, 9, 6), footPaint);

    // 4. Plump 3D-shaded round plant body
    final bodyRect = const Rect.fromLTWH(-19, -37, 38, 35);
    canvas.drawOval(
      bodyRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.32, -0.38),
          radius: 0.95,
          colors: [
            Color(0xFFC9E2A8), // Soft sunlit top-left
            GardenColors.leafGreen,
            GardenColors.forestGreen,
          ],
          stops: [0.0, 0.58, 1.0],
        ).createShader(bodyRect),
    );

    // Subtle glossy specular highlight on forehead
    canvas.drawOval(
      const Rect.fromLTWH(-11, -33, 9, 5),
      Paint()..color = const Color(0xFFEBF7D8).withValues(alpha: 0.7),
    );

    // 5. Two expressive top leaves (sway in idle, wiggle faster when happy!)
    final leafWiggle = _happyTimer > 0
        ? math.sin(_time * 18) * 0.22
        : math.sin(_time * 2.4) * 0.08;
    _drawTopLeaf(canvas, const Offset(-3, -36), -0.68 + leafWiggle, 15, 8.5);
    _drawTopLeaf(canvas, const Offset(3, -36), 0.62 - leafWiggle, 14, 8.0);

    // 6. Rosy pastel pink cheeks
    final cheekPaint = Paint()
      ..color = GardenColors.softPink.withValues(alpha: _happyTimer > 0 ? 0.95 : 0.78);
    canvas.drawOval(const Rect.fromLTWH(-14.5, -18, 6.5, 4.2), cheekPaint);
    canvas.drawOval(const Rect.fromLTWH(8.0, -18, 6.5, 4.2), cheekPaint);

    // 7. Large expressive eyes + warm smile
    if (_happyTimer > 0) {
      // Joyful curved happy eyes (^ ^)
      final happyEye = Paint()
        ..color = GardenColors.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        const Rect.fromLTWH(-11.5, -24, 7, 6),
        math.pi * 1.1,
        math.pi * 0.8,
        false,
        happyEye,
      );
      canvas.drawArc(
        const Rect.fromLTWH(4.5, -24, 7, 6),
        math.pi * 1.1,
        math.pi * 0.8,
        false,
        happyEye,
      );
      // Big joyful smile
      canvas.drawArc(
        const Rect.fromLTWH(-5.5, -18.5, 11, 7),
        0.15,
        math.pi - 0.3,
        false,
        happyEye,
      );
    } else if (_isBlinking) {
      final blinkPaint = Paint()
        ..color = GardenColors.textPrimary
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(-10.5, -21), const Offset(-5.5, -21), blinkPaint);
      canvas.drawLine(const Offset(5.5, -21), const Offset(10.5, -21), blinkPaint);
      _drawSmallSmile(canvas);
    } else {
      // Glossy round eyes with cute white catchlights
      final eyePaint = Paint()..color = GardenColors.textPrimary;
      final shinePaint = Paint()..color = const Color(0xFFFFFFFF);
      canvas.drawCircle(const Offset(-8, -21.5), 3.3, eyePaint);
      canvas.drawCircle(const Offset(8, -21.5), 3.3, eyePaint);
      canvas.drawCircle(const Offset(-9.1, -22.6), 1.2, shinePaint);
      canvas.drawCircle(const Offset(6.9, -22.6), 1.2, shinePaint);
      _drawSmallSmile(canvas);
    }

    canvas.restore();

    // 8. Floating pastel hearts when petted
    if (_happyTimer > 0) {
      final progress = 1.0 - (_happyTimer / 1.4);
      final alpha = (1.0 - progress).clamp(0.0, 1.0);
      _drawHeart(
        canvas,
        Offset(cx - 14 - progress * 6, groundY - 46 - progress * 22),
        4.6,
        alpha,
      );
      _drawHeart(
        canvas,
        Offset(cx + 15 + progress * 5, groundY - 50 - progress * 26),
        3.8,
        alpha,
      );
    }
  }

  void _drawSmallSmile(Canvas canvas) {
    final smilePaint = Paint()
      ..color = GardenColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      const Rect.fromLTWH(-4, -17.5, 8, 5),
      0.2,
      math.pi - 0.4,
      false,
      smilePaint,
    );
  }

  void _drawTopLeaf(
    Canvas canvas,
    Offset base,
    double angle,
    double length,
    double width,
  ) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    final rect = Rect.fromLTWH(-width / 2, -length, width, length);
    canvas.drawOval(rect, Paint()..color = GardenColors.forestGreen);
    canvas.drawOval(
      Rect.fromLTWH(-width * 0.36, -length * 0.92, width * 0.72, length * 0.8),
      Paint()..color = GardenColors.leafGreen,
    );
    // Tiny center vein
    canvas.drawLine(
      Offset.zero,
      Offset(0, -length * 0.72),
      Paint()
        ..color = const Color(0xFFD9EDB9).withValues(alpha: 0.7)
        ..strokeWidth = 1.1,
    );
    canvas.restore();
  }

  void _drawHeart(Canvas canvas, Offset center, double size, double alpha) {
    final paint = Paint()
      ..color = GardenColors.softPink.withValues(alpha: alpha);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final path = Path()
      ..moveTo(0, size * 0.45)
      ..cubicTo(
        -size * 1.2,
        -size * 0.4,
        -size * 0.6,
        -size * 1.25,
        0,
        -size * 0.45,
      )
      ..cubicTo(
        size * 0.6,
        -size * 1.25,
        size * 1.2,
        -size * 0.4,
        0,
        size * 0.45,
      )
      ..close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }
}
