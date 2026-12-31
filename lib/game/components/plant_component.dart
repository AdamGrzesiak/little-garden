import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../../app/theme.dart';
import '../../models/plant_model.dart';

/// Renders all 5 starter plant species across all 4 growth stages
/// with gentle breeze sway and a warm sparkle when mature.
class PlantComponent extends PositionComponent {
  PlantComponent({
    required this.plantId,
    required this.stage,
    super.position,
    super.priority = 5,
  }) : super(anchor: Anchor.bottomCenter);

  String plantId;
  GrowthStage stage;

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
        _drawPlantBody(canvas, isMature: false);
      case GrowthStage.mature:
        _drawPlantBody(canvas, isMature: true);
    }

    canvas.restore();

    if (stage == GrowthStage.mature) {
      _drawHarvestSparkles(canvas);
    }
  }

  void _drawSeed(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(-7, -3.5, 14, 6.5),
      Paint()..color = GardenColors.soilDark.withValues(alpha: 0.65),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-3.5, -7.5, 7, 5.5),
      Paint()..color = GardenColors.warmCream,
    );
    canvas.drawOval(
      const Rect.fromLTWH(-1.8, -6.5, 2.8, 2.2),
      Paint()..color = const Color(0xFFFFFBF0),
    );
  }

  void _drawSprout(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(-9, -3, 18, 6),
      Paint()..color = GardenColors.soilDark.withValues(alpha: 0.45),
    );

    final stemPaint = Paint()
      ..color = GardenColors.forestGreen
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(0, 0), const Offset(0, -15), stemPaint);

    _drawLeaf(canvas, const Offset(-7, -14), -0.45, 9.5, 5.5);
    _drawLeaf(canvas, const Offset(7, -15), 0.45, 9.5, 5.5);
  }

  void _drawPlantBody(Canvas canvas, {required bool isMature}) {
    final scale = isMature ? 1.12 : 0.90;
    canvas.save();
    canvas.scale(scale, scale);

    canvas.drawOval(
      const Rect.fromLTWH(-11, -3, 22, 7),
      Paint()..color = GardenColors.soilDark.withValues(alpha: 0.45),
    );

    switch (plantId) {
      case 'tulip':
        _drawTulip(canvas, isMature: isMature);
      case 'sunflower':
        _drawSunflower(canvas, isMature: isMature);
      case 'lavender':
        _drawLavender(canvas, isMature: isMature);
      case 'strawberry':
        _drawStrawberry(canvas, isMature: isMature);
      default:
        _drawDaisy(canvas, isMature: isMature);
    }

    canvas.restore();
  }

  void _drawStemAndLeaves(Canvas canvas, {double height = 25}) {
    final stemPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-2, -height * 0.5, 0, -height);
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = GardenColors.forestGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.3
        ..strokeCap = StrokeCap.round,
    );
    _drawLeaf(canvas, Offset(-9, -height * 0.44), -0.55, 11, 6);
    _drawLeaf(canvas, Offset(9, -height * 0.52), 0.55, 11, 6);
  }

  void _drawDaisy(Canvas canvas, {required bool isMature}) {
    _drawStemAndLeaves(canvas, height: 24);
    final petalCount = isMature ? 8 : 6;
    final petalDist = isMature ? 6.2 : 4.4;
    final petalRadius = isMature ? 4.1 : 3.2;

    for (var i = 0; i < petalCount; i++) {
      final angle = i * (2 * math.pi / petalCount);
      canvas.drawCircle(
        Offset(math.cos(angle) * petalDist, -26 + math.sin(angle) * petalDist),
        petalRadius,
        Paint()..color = const Color(0xFFFFFCF2),
      );
    }
    canvas.drawCircle(
      const Offset(0, -26),
      isMature ? 4.3 : 3.4,
      Paint()..color = GardenColors.coinGold,
    );
  }

  void _drawTulip(Canvas canvas, {required bool isMature}) {
    _drawStemAndLeaves(canvas, height: 24);
    final budScale = isMature ? 1.08 : 0.85;
    canvas.save();
    canvas.translate(0, -24);
    canvas.scale(budScale, budScale);
    canvas.drawOval(
      const Rect.fromLTWH(-8, -11, 10, 13),
      Paint()..color = const Color(0xFFD98B89),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-2, -11, 10, 13),
      Paint()..color = const Color(0xFFD98B89),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-5.5, -13, 11, 15),
      Paint()..color = GardenColors.softPink,
    );
    canvas.drawOval(
      const Rect.fromLTWH(-3, -11, 4, 6),
      Paint()..color = const Color(0xFFFFE5E3).withValues(alpha: 0.72),
    );
    canvas.restore();
  }

  void _drawSunflower(Canvas canvas, {required bool isMature}) {
    _drawStemAndLeaves(canvas, height: 28);
    final petals = isMature ? 10 : 7;
    final dist = isMature ? 7.8 : 5.4;
    for (var i = 0; i < petals; i++) {
      final angle = i * (2 * math.pi / petals);
      canvas.drawCircle(
        Offset(math.cos(angle) * dist, -30 + math.sin(angle) * dist),
        isMature ? 4.2 : 3.1,
        Paint()..color = const Color(0xFFF6CA4E),
      );
    }
    canvas.drawCircle(
      const Offset(0, -30),
      isMature ? 5.8 : 4.2,
      Paint()..color = const Color(0xFF6B4730),
    );
    canvas.drawCircle(
      const Offset(-1.5, -31.5),
      2.0,
      Paint()..color = const Color(0xFF8C6245),
    );
  }

  void _drawLavender(Canvas canvas, {required bool isMature}) {
    final stemPaint = Paint()
      ..color = GardenColors.forestGreen
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    const offsets = <double>[-6, 0, 6];
    for (var s = 0; s < offsets.length; s++) {
      final ox = offsets[s];
      final topY = s == 1 ? -30.0 : -24.0;
      canvas.drawLine(Offset(ox * 0.4, 0), Offset(ox, topY), stemPaint);

      final buds = isMature ? 4 : 2;
      for (var b = 0; b < buds; b++) {
        final by = topY + b * 3.8;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(ox, by), width: 5.4, height: 4.2),
          Paint()
            ..color = b.isEven
                ? const Color(0xFFB9A2D8)
                : const Color(0xFF9F84C6),
        );
      }
    }
  }

  void _drawStrawberry(Canvas canvas, {required bool isMature}) {
    // Low lush berry foliage
    _drawLeaf(canvas, const Offset(-10, -8), -0.45, 13, 8);
    _drawLeaf(canvas, const Offset(10, -8), 0.45, 13, 8);
    _drawLeaf(canvas, const Offset(0, -13), 0.0, 14, 9);

    if (isMature) {
      _drawBerry(canvas, const Offset(-7, -7));
      _drawBerry(canvas, const Offset(6, -6));
      _drawBerry(canvas, const Offset(0, -12));
    } else {
      // Small white strawberry blossoms before berries ripen
      canvas.drawCircle(
        const Offset(-5, -13),
        3.5,
        Paint()..color = const Color(0xFFFFFCF2),
      );
      canvas.drawCircle(
        const Offset(6, -11),
        3.2,
        Paint()..color = const Color(0xFFFFFCF2),
      );
      canvas.drawCircle(
        const Offset(-5, -13),
        1.4,
        Paint()..color = GardenColors.coinGold,
      );
    }
  }

  void _drawBerry(Canvas canvas, Offset center) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 7.4, height: 8.6),
      Paint()..color = const Color(0xFFE26D6D),
    );
    canvas.drawCircle(
      center.translate(-1.3, -1.5),
      1.3,
      Paint()..color = const Color(0xFFFFC1C1),
    );
    canvas.drawCircle(
      center.translate(1.2, 1.0),
      0.8,
      Paint()..color = GardenColors.warmCream,
    );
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
    final rect =
        Rect.fromCenter(center: Offset.zero, width: width, height: height);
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

  void _drawHarvestSparkles(Canvas canvas) {
    final bob = math.sin(_time * 4.2) * 3.0;
    final alpha = 0.55 + 0.45 * math.sin(_time * 5.0).abs();
    final sparklePaint = Paint()
      ..color = const Color(0xFFFFF4B8).withValues(alpha: alpha);

    _drawStar(canvas, Offset(-11, -34 + bob), 3.6, sparklePaint);
    _drawStar(canvas, Offset(12, -29 - bob * 0.8), 2.8, sparklePaint);
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..lineTo(center.dx + r * 0.32, center.dy - r * 0.32)
      ..lineTo(center.dx + r, center.dy)
      ..lineTo(center.dx + r * 0.32, center.dy + r * 0.32)
      ..lineTo(center.dx, center.dy + r)
      ..lineTo(center.dx - r * 0.32, center.dy + r * 0.32)
      ..lineTo(center.dx - r, center.dy)
      ..lineTo(center.dx - r * 0.32, center.dy - r * 0.32)
      ..close();
    canvas.drawPath(path, paint);
  }
}
