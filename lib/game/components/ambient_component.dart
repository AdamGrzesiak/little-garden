import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../../app/theme.dart';

/// Renders the warm pastel sky backdrop, drifting clouds, sunlit motes,
/// and a gentle garden butterfly.
class AmbientComponent extends Component {
  AmbientComponent({super.priority = -100});

  double _time = 0;

  static const _moteSeeds = <(double, double, double, double)>[
    (-140, -110, 0.45, 2.2),
    (-70, -135, 0.35, 1.8),
    (25, -125, 0.50, 2.4),
    (115, -105, 0.40, 2.0),
    (-155, -20, 0.32, 1.7),
    (155, -15, 0.38, 2.1),
    (55, -70, 0.55, 1.9),
  ];

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    const bounds = Rect.fromLTWH(-320, -340, 640, 680);

    // 1. Soft sunlit pastel sky-to-cream gradient
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF9DBCD2), // Sky blue
          Color(0xFFCCE0E8), // Soft mist
          Color(0xFFF3E4C9), // Warm cream horizon
          Color(0xFFF9F1E1), // Blends into app background
        ],
        stops: [0.0, 0.45, 0.78, 1.0],
      ).createShader(bounds);
    canvas.drawRect(bounds, skyPaint);

    // 2. Warm sun halo in the upper right
    final sunCenter = const Offset(135, -175);
    final sunGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF6DC).withValues(alpha: 0.85),
          GardenColors.warmCream.withValues(alpha: 0.32),
          GardenColors.warmCream.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: 110));
    canvas.drawCircle(sunCenter, 110, sunGlow);

    // 3. Drifting fluffy clouds
    _drawCloud(
      canvas,
      Offset(_wrapX(-130 + _time * 5.5, 520), -145),
      scale: 0.92,
      opacity: 0.75,
    );
    _drawCloud(
      canvas,
      Offset(_wrapX(60 + _time * 3.8, 520), -165),
      scale: 0.70,
      opacity: 0.62,
    );
    _drawCloud(
      canvas,
      Offset(_wrapX(-20 + _time * 2.6, 520), -118),
      scale: 0.56,
      opacity: 0.45,
    );

    // 4. Floating warm sunlight motes
    for (var i = 0; i < _moteSeeds.length; i++) {
      final (bx, by, speed, radius) = _moteSeeds[i];
      final dx = math.sin(_time * speed + i * 1.4) * 10;
      final dy = math.cos(_time * speed * 0.8 + i) * 7;
      final alpha = 0.28 + 0.28 * (0.5 + 0.5 * math.sin(_time * 1.3 + i * 2.1));
      final motePaint = Paint()
        ..color = const Color(0xFFFFF9E6).withValues(alpha: alpha);
      canvas.drawCircle(Offset(bx + dx, by + dy), radius, motePaint);
    }

    // 5. Gentle pastel butterfly hovering near the garden
    _drawButterfly(canvas);
  }

  double _wrapX(double x, double span) {
    final half = span / 2;
    return ((x + half) % span) - half;
  }

  void _drawCloud(
    Canvas canvas,
    Offset center, {
    required double scale,
    required double opacity,
  }) {
    final paint = Paint()
      ..color = const Color(0xFFFFFBF2).withValues(alpha: opacity);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale, scale);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-38, -4, 76, 18),
        const Radius.circular(12),
      ),
      paint,
    );
    canvas.drawCircle(const Offset(-16, -6), 15, paint);
    canvas.drawCircle(const Offset(4, -11), 19, paint);
    canvas.drawCircle(const Offset(22, -4), 13, paint);
    canvas.restore();
  }

  void _drawButterfly(Canvas canvas) {
    final t = _time * 0.75;
    final x = 22 + math.sin(t) * 58;
    final y = -58 + math.sin(t * 2) * 14;
    final wingFlap = 0.35 + 0.65 * math.sin(_time * 11).abs();

    canvas.save();
    canvas.translate(x, y);

    final wingPaint = Paint()..color = GardenColors.softPink;
    final wingHighlight = Paint()
      ..color = const Color(0xFFFFF4E6).withValues(alpha: 0.75);

    // Left wing
    canvas.save();
    canvas.scale(wingFlap, 1.0);
    canvas.drawOval(const Rect.fromLTWH(-7, -5, 7, 6), wingPaint);
    canvas.drawOval(const Rect.fromLTWH(-5, -3, 3.5, 3), wingHighlight);
    canvas.restore();

    // Right wing
    canvas.save();
    canvas.scale(wingFlap, 1.0);
    canvas.drawOval(const Rect.fromLTWH(0, -5, 7, 6), wingPaint);
    canvas.drawOval(const Rect.fromLTWH(1.5, -3, 3.5, 3), wingHighlight);
    canvas.restore();

    // Tiny body
    canvas.drawOval(
      const Rect.fromLTWH(-1, -4, 2, 7),
      Paint()..color = GardenColors.textPrimary,
    );
    canvas.restore();
  }
}
