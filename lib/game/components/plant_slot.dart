import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';

import '../../app/theme.dart';
import '../../models/garden_model.dart';
import 'plant_component.dart';

/// Interactive isometric planting bed with rounded wooden border,
/// soft tilled soil, optional placeholder plant, and selection glow.
class PlantSlotComponent extends PositionComponent with TapCallbacks {
  PlantSlotComponent({
    required this.slotModel,
    required this.onSlotTapped,
    required Vector2 position,
    super.priority = 10,
  }) : super(
          position: position,
          size: Vector2(64, 38),
          anchor: Anchor.center,
        );

  final GardenSlotModel slotModel;
  final void Function(int slotIndex) onSlotTapped;

  bool isSelected = false;
  double _pulseTime = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (!slotModel.isEmpty && slotModel.plantId != null && slotModel.stage != null) {
      add(
        PlantComponent(
          plantId: slotModel.plantId!,
          stage: slotModel.stage!,
          position: Vector2(size.x / 2, size.y / 2 + 2),
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isSelected) {
      _pulseTime += dt;
    } else {
      _pulseTime = 0;
    }
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    // Diamond hit-test matching the isometric soil bed
    final cx = size.x / 2;
    final cy = size.y / 2;
    final nx = (point.x - cx).abs() / (size.x * 0.52);
    final ny = (point.y - cy).abs() / (size.y * 0.56);
    return (nx + ny) <= 1.05;
  }

  @override
  void onTapUp(TapUpEvent event) {
    onSlotTapped(slotModel.index);
  }

  Path _diamondPath(double halfW, double halfH, {double dy = 0}) {
    final cx = size.x / 2;
    final cy = size.y / 2 + dy;
    final t = Offset(cx, cy - halfH);
    final r = Offset(cx + halfW, cy);
    final b = Offset(cx, cy + halfH);
    final l = Offset(cx - halfW, cy);

    const c = 0.22;
    Offset lerp(Offset a, Offset d, double f) => Offset(
          a.dx + (d.dx - a.dx) * f,
          a.dy + (d.dy - a.dy) * f,
        );

    return Path()
      ..moveTo(lerp(t, r, c).dx, lerp(t, r, c).dy)
      ..lineTo(lerp(r, t, c).dx, lerp(r, t, c).dy)
      ..quadraticBezierTo(r.dx, r.dy, lerp(r, b, c).dx, lerp(r, b, c).dy)
      ..lineTo(lerp(b, r, c).dx, lerp(b, r, c).dy)
      ..quadraticBezierTo(b.dx, b.dy, lerp(b, l, c).dx, lerp(b, l, c).dy)
      ..lineTo(lerp(l, b, c).dx, lerp(l, b, c).dy)
      ..quadraticBezierTo(l.dx, l.dy, lerp(l, t, c).dx, lerp(l, t, c).dy)
      ..lineTo(lerp(t, l, c).dx, lerp(t, l, c).dy)
      ..quadraticBezierTo(t.dx, t.dy, lerp(t, r, c).dx, lerp(t, r, c).dy)
      ..close();
  }

  @override
  void render(Canvas canvas) {
    // 1. Soft ground shadow
    canvas.drawPath(
      _diamondPath(29.5, 16.5, dy: 4.5),
      Paint()..color = GardenColors.forestGreen.withValues(alpha: 0.38),
    );

    // 2. Selection glow halo when tapped
    if (isSelected) {
      final pulse = 0.65 + 0.35 * math.sin(_pulseTime * 5.0);
      canvas.drawPath(
        _diamondPath(32.5, 18.2, dy: 1.0),
        Paint()
          ..color = const Color(0xFFFFF4C4).withValues(alpha: 0.72 * pulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2,
      );
    }

    // 3. Raised wooden planter frame (extruded shadow + top rim)
    canvas.drawPath(
      _diamondPath(28.5, 15.8, dy: 3.0),
      Paint()..color = GardenColors.woodDark,
    );
    canvas.drawPath(
      _diamondPath(28.5, 15.8, dy: 0.5),
      Paint()..color = GardenColors.woodLight,
    );

    // 4. Inner cozy tilled soil bed
    final soilPath = _diamondPath(23.5, 12.6, dy: 0.5);
    canvas.drawPath(
      soilPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF9A6F4F),
            GardenColors.soilBrown,
            GardenColors.soilDark,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.x, size.y)),
    );

    // 5. Subtle tilled soil furrows for cozy texture
    final furrowPaint = Paint()
      ..color = GardenColors.soilDark.withValues(alpha: 0.45)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final cx = size.x / 2;
    final cy = size.y / 2 + 0.5;
    canvas.drawLine(Offset(cx - 10, cy - 2), Offset(cx + 4, cy - 7), furrowPaint);
    canvas.drawLine(Offset(cx - 6, cy + 3), Offset(cx + 10, cy - 3), furrowPaint);
    canvas.drawLine(Offset(cx - 1, cy + 7), Offset(cx + 11, cy + 2), furrowPaint);
  }
}
