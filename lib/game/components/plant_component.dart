import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../app/theme.dart';
import '../../models/plant_model.dart';

/// Renders a stylized cozy plant inside a planting slot.
/// Uses temporary procedural 3D-inspired shapes for Phase 1.
class PlantComponent extends PositionComponent {
  PlantComponent({
    required this.plantId,
    required this.stage,
    super.position,
    super.priority = 5,
  }) : super(anchor: Anchor.bottomCenter);

  final String plantId;
  final GrowthStage stage;

  double _time = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final sway = math.sin(_time * 2.1 + position.x * 0.05) * 0.06;
    canvas.save();
    canvas.rotate(sway);

    switch (stage) {
      case GrowthStage.seed:
        _drawSeed(canvas);
      case GrowthStage.sprout:
        _drawSprout(canvas);
      case GrowthStage.growing:
        _drawGrowingPlant(canvas);
      case GrowthStage.mature:
        _drawGrowingPlant(canvas, isMature: true);
    }

    canvas.restore();
  }

  void _drawSeed(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(-6, -4, 12, 6),
      Paint()..color = const Color(0xFF6B4730),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-3, -6, 6, 5),
      Paint()..color = GardenColors.warmCream,
    );
  }

  void _drawSprout(Canvas canvas) {
    // Soft shadow on soil
    canvas.drawOval(
      const Rect.fromLTWH(-9, -3, 18, 6),
      Paint()..color = GardenColors.soilDark.withValues(alpha: 0.45),
    );

    // Stem
    final stemPaint = Paint()
      ..color = GardenColors.forestGreen
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(0, 0), const Offset(0, -15), stemPaint);

    // Two plump rounded sprout leaves
    _drawLeaf(canvas, const Offset(-7, -14), -0.45, 9, 5.5);
    _drawLeaf(canvas, const Offset(7, -15), 0.45, 9, 5.5);

    // Tiny white daisy bud peek
    if (plantId == 'daisy') {
      canvas.drawCircle(
        const Offset(0, -19),
        3.5,
        Paint()..color = const Color(0xFFFFFBF0),
      );
      canvas.drawCircle(
        const Offset(0, -19),
        1.6,
        Paint()..color = GardenColors.coinGold,
      );
    }
  }

  void _drawGrowingPlant(Canvas canvas, {bool isMature = false}) {
    final scale = isMature ? 1.15 : 1.0;
    canvas.save();
    canvas.scale(scale, scale);

    canvas.drawOval(
      const Rect.fromLTWH(-11, -3, 22, 7),
      Paint()..color = GardenColors.soilDark.withValues(alpha: 0.45),
    );

    // Curved cozy stem
    final stemPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-2, -12, 0, -24);
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = GardenColors.forestGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );

    // Side leaves
    _drawLeaf(canvas, const Offset(-9, -11), -0.55, 11, 6);
    _drawLeaf(canvas, const Offset(9, -13), 0.55, 11, 6);

    // Flower head (Tulip / Daisy / generic pastel blossom)
    final petalColor = switch (plantId) {
      'tulip' => GardenColors.softPink,
      'sunflower' => GardenColors.coinGold,
      'lavender' => const Color(0xFFB9A2D8),
      'strawberry' => const Color(0xFFE26D6D),
      _ => const Color(0xFFFFFBF0),
    };

    if (plantId == 'tulip') {
      // Cupped tulip petals
      canvas.drawOval(
        const Rect.fromLTWH(-8, -34, 10, 13),
        Paint()..color = const Color(0xFFD98B89),
      );
      canvas.drawOval(
        const Rect.fromLTWH(-2, -34, 10, 13),
        Paint()..color = const Color(0xFFD98B89),
      );
      canvas.drawOval(
        const Rect.fromLTWH(-5.5, -36, 11, 15),
        Paint()..color = petalColor,
      );
      canvas.drawOval(
        const Rect.fromLTWH(-3, -34, 4, 6),
        Paint()..color = const Color(0xFFFFE5E3).withValues(alpha: 0.7),
      );
    } else {
      // Soft rounded blossom
      for (var i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;
        final px = math.cos(angle) * 5.2;
        final py = -27 + math.sin(angle) * 5.2;
        canvas.drawCircle(Offset(px, py), 4.2, Paint()..color = petalColor);
      }
      canvas.drawCircle(
        const Offset(0, -27),
        3.6,
        Paint()..color = GardenColors.coinGold,
      );
    }

    canvas.restore();
  }

  void _drawLeaf(
    Canvas canvas,
    Offset center,
    double angle,
    double width,
    double height,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final rect = Rect.fromCenter(center: Offset.zero, width: width, height: height);
    canvas.drawOval(rect, Paint()..color = GardenColors.leafGreen);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(-1, -1),
        width: width * 0.55,
        height: height * 0.45,
      ),
      Paint()..color = const Color(0xFFCDE3A7).withValues(alpha: 0.8),
    );
    canvas.restore();
  }
}
