import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../../app/theme.dart';

/// Renders the cozy 3D-styled rounded isometric miniature grass island,
/// soil cliff, wooden fence, stone stepping path, and wildflowers.
class GardenIslandComponent extends Component {
  GardenIslandComponent({super.priority = 0});

  // Isometric diamond corners (centered at 0, 8)
  static const Offset _top = Offset(0, -96);
  static const Offset _right = Offset(190, 4);
  static const Offset _bottom = Offset(0, 104);
  static const Offset _left = Offset(-190, 4);
  static const double _cliffDepth = 48;

  @override
  void render(Canvas canvas) {
    _drawFloatingShadow(canvas);
    _drawSoilCliff(canvas);
    _drawGrassSurface(canvas);
    _drawStonePath(canvas);
    _drawGrassDetails(canvas);
    _drawBackFence(canvas);
  }

  void _drawFloatingShadow(Canvas canvas) {
    final shadowRect = const Rect.fromLTWH(-168, 106, 336, 56);
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF7B6B54).withValues(alpha: 0.24),
          const Color(0xFF7B6B54).withValues(alpha: 0.08),
          const Color(0xFF7B6B54).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.65, 1.0],
      ).createShader(shadowRect);
    canvas.drawOval(shadowRect, shadowPaint);
  }

  Path _buildRoundedDiamond(double yOffset) {
    final t = _top.translate(0, yOffset);
    final r = _right.translate(0, yOffset);
    final b = _bottom.translate(0, yOffset);
    final l = _left.translate(0, yOffset);

    const corner = 0.14;
    Offset lerp(Offset a, Offset c, double f) => Offset(
          a.dx + (c.dx - a.dx) * f,
          a.dy + (c.dy - a.dy) * f,
        );

    final path = Path()
      ..moveTo(lerp(t, r, corner).dx, lerp(t, r, corner).dy)
      ..lineTo(lerp(r, t, corner).dx, lerp(r, t, corner).dy)
      ..quadraticBezierTo(r.dx, r.dy, lerp(r, b, corner).dx, lerp(r, b, corner).dy)
      ..lineTo(lerp(b, r, corner).dx, lerp(b, r, corner).dy)
      ..quadraticBezierTo(b.dx, b.dy, lerp(b, l, corner).dx, lerp(b, l, corner).dy)
      ..lineTo(lerp(l, b, corner).dx, lerp(l, b, corner).dy)
      ..quadraticBezierTo(l.dx, l.dy, lerp(l, t, corner).dx, lerp(l, t, corner).dy)
      ..lineTo(lerp(t, l, corner).dx, lerp(t, l, corner).dy)
      ..quadraticBezierTo(t.dx, t.dy, lerp(t, r, corner).dx, lerp(t, r, corner).dy)
      ..close();
    return path;
  }

  void _drawSoilCliff(Canvas canvas) {
    // Left-front cliff face (warmer sunlit soil)
    final leftCliff = Path()
      ..moveTo(_left.dx + 4, _left.dy + 4)
      ..lineTo(_bottom.dx, _bottom.dy + 2)
      ..lineTo(_bottom.dx, _bottom.dy + _cliffDepth)
      ..quadraticBezierTo(
        _bottom.dx - 16,
        _bottom.dy + _cliffDepth - 2,
        _left.dx + 14,
        _left.dy + _cliffDepth - 4,
      )
      ..quadraticBezierTo(
        _left.dx + 4,
        _left.dy + _cliffDepth - 10,
        _left.dx + 4,
        _left.dy + 4,
      )
      ..close();

    final leftPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFA67856),
          Color(0xFF8C6245),
          Color(0xFF775138),
        ],
      ).createShader(const Rect.fromLTWH(-190, 0, 195, 160));
    canvas.drawPath(leftCliff, leftPaint);

    // Right-front cliff face (softer shaded soil)
    final rightCliff = Path()
      ..moveTo(_bottom.dx, _bottom.dy + 2)
      ..lineTo(_right.dx - 4, _right.dy + 4)
      ..quadraticBezierTo(
        _right.dx - 4,
        _right.dy + _cliffDepth - 10,
        _right.dx - 14,
        _right.dy + _cliffDepth - 4,
      )
      ..quadraticBezierTo(
        _bottom.dx + 16,
        _bottom.dy + _cliffDepth - 2,
        _bottom.dx,
        _bottom.dy + _cliffDepth,
      )
      ..close();

    final rightPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF8D6346),
          Color(0xFF744F37),
          Color(0xFF60402B),
        ],
      ).createShader(const Rect.fromLTWH(0, 0, 195, 160));
    canvas.drawPath(rightCliff, rightPaint);

    // Embedded cozy pebbles in the soil wall
    final pebbleLight = Paint()..color = const Color(0xFFB89272).withValues(alpha: 0.65);
    final pebbleDark = Paint()..color = const Color(0xFF5D3D29).withValues(alpha: 0.45);
    canvas.drawOval(const Rect.fromLTWH(-118, 66, 16, 9), pebbleLight);
    canvas.drawOval(const Rect.fromLTWH(-58, 96, 13, 8), pebbleDark);
    canvas.drawOval(const Rect.fromLTWH(44, 102, 15, 8), pebbleDark);
    canvas.drawOval(const Rect.fromLTWH(106, 68, 14, 8), pebbleLight);
  }

  void _drawGrassSurface(Canvas canvas) {
    // Deep forest-green grass overhang lip
    final grassLip = _buildRoundedDiamond(8);
    final lipPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          GardenColors.forestGreen,
          Color(0xFF5C8656),
        ],
      ).createShader(const Rect.fromLTWH(-195, -96, 390, 215));
    canvas.drawPath(grassLip, lipPaint);

    // Main sunlit rounded top lawn
    final topGrass = _buildRoundedDiamond(0);
    final topPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.18, -0.35),
        radius: 1.05,
        colors: [
          Color(0xFFC2DC9E), // Warm sunlit highlight
          GardenColors.leafGreen,
          Color(0xFF8FB874),
        ],
        stops: [0.0, 0.58, 1.0],
      ).createShader(const Rect.fromLTWH(-195, -96, 390, 205));
    canvas.drawPath(topGrass, topPaint);

    // Subtle sunlit inner rim highlight
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = const Color(0xFFE1F0C5).withValues(alpha: 0.55);
    canvas.drawPath(topGrass, rimPaint);
  }

  void _drawStonePath(Canvas canvas) {
    // Cozy stepping stones winding from the cottage door down the center aisle
    const stones = <(Offset, double, double)>[
      (Offset(-46, -24), 19, 10.5),
      (Offset(-52, -8), 21, 11.5),
      (Offset(-36, 4), 20, 11),
      (Offset(-14, 15), 22, 12),
      (Offset(10, 26), 21, 11.5),
      (Offset(34, 38), 22, 12),
      (Offset(54, 50), 19, 10.5),
    ];

    final shadowPaint = Paint()
      ..color = GardenColors.forestGreen.withValues(alpha: 0.45);
    final stoneBevel = Paint()..color = const Color(0xFFC9B493);
    final stoneTop = Paint()..color = const Color(0xFFF3E6CE);
    final stoneHighlight = Paint()
      ..color = const Color(0xFFFFFBF2).withValues(alpha: 0.7);

    for (final (pos, w, h) in stones) {
      final rect = Rect.fromCenter(center: pos, width: w, height: h);
      canvas.drawOval(rect.shift(const Offset(0, 3.5)), shadowPaint);
      canvas.drawOval(rect.shift(const Offset(0, 2.0)), stoneBevel);
      canvas.drawOval(rect, stoneTop);
      canvas.drawOval(
        Rect.fromCenter(
          center: pos.translate(-2.5, -1.8),
          width: w * 0.42,
          height: h * 0.32,
        ),
        stoneHighlight,
      );
    }
  }

  void _drawGrassDetails(Canvas canvas) {
    final tuftPaint = Paint()
      ..color = GardenColors.forestGreen.withValues(alpha: 0.5)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const tufts = <Offset>[
      Offset(-126, 2),
      Offset(-104, 34),
      Offset(56, -42),
      Offset(124, -4),
      Offset(18, 78),
      Offset(-28, 74),
    ];

    for (final t in tufts) {
      canvas.drawLine(t, t.translate(-3, -6), tuftPaint);
      canvas.drawLine(t, t.translate(1, -7), tuftPaint);
      canvas.drawLine(t, t.translate(4, -5), tuftPaint);
    }

    // Tiny cozy wildflowers along the lawn border
    const blooms = <(Offset, Color)>[
      (Offset(-138, 12), Color(0xFFFFF8DC)),
      (Offset(-130, 18), GardenColors.softPink),
      (Offset(132, 8), Color(0xFFFFF8DC)),
      (Offset(142, 2), GardenColors.warmCream),
      (Offset(32, 80), GardenColors.softPink),
      (Offset(-46, 68), Color(0xFFFFF8DC)),
    ];

    for (final (pos, color) in blooms) {
      canvas.drawCircle(pos, 2.8, Paint()..color = color);
      canvas.drawCircle(pos, 1.1, Paint()..color = GardenColors.coinGold);
    }
  }

  void _drawBackFence(Canvas canvas) {
    // Wooden fence along back-left edge and back-right edge
    _drawFenceSegment(
      canvas,
      start: const Offset(-164, -10),
      end: const Offset(-18, -86),
      posts: 5,
    );
    _drawFenceSegment(
      canvas,
      start: const Offset(14, -86),
      end: const Offset(164, -10),
      posts: 5,
    );
  }

  void _drawFenceSegment(
    Canvas canvas, {
    required Offset start,
    required Offset end,
    required int posts,
  }) {
    final shadowPaint = Paint()
      ..color = GardenColors.forestGreen.withValues(alpha: 0.38)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final railShadow = Paint()
      ..color = GardenColors.woodDark
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    final railTop = Paint()
      ..color = GardenColors.woodLight
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Ground shadow under fence
    canvas.drawLine(
      start.translate(0, 3),
      end.translate(0, 3),
      shadowPaint,
    );

    // Horizontal rails (lower + upper)
    for (final railHeight in const [8.0, 17.0]) {
      final a = start.translate(0, -railHeight);
      final b = end.translate(0, -railHeight);
      canvas.drawLine(a.translate(0, 1.2), b.translate(0, 1.2), railShadow);
      canvas.drawLine(a, b, railTop);
    }

    // Rounded vertical posts
    for (var i = 0; i < posts; i++) {
      final t = i / (posts - 1);
      final base = Offset(
        start.dx + (end.dx - start.dx) * t,
        start.dy + (end.dy - start.dy) * t,
      );
      final postRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - 3.6, base.dy - 24, 7.2, 25),
        const Radius.circular(3.2),
      );
      canvas.drawRRect(
        postRect.shift(const Offset(1.0, 1.2)),
        Paint()..color = GardenColors.woodDark,
      );
      canvas.drawRRect(postRect, Paint()..color = GardenColors.woodLight);
      // Warm cap highlight
      canvas.drawOval(
        Rect.fromCenter(center: base.translate(0, -22.5), width: 6.4, height: 3.2),
        Paint()..color = const Color(0xFFEBD0AE),
      );
    }
  }
}
