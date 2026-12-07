import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';

import '../../../core/theme/board_theme.dart';

/// A ladder between two cell centres.
class LadderShape {
  const LadderShape({
    required this.bottom,
    required this.top,
    required this.bottomCenter,
    required this.topCenter,
  });

  final int bottom;
  final int top;
  final Offset bottomCenter;
  final Offset topCenter;

  /// Point along the ladder at fraction [t] (0 = bottom, 1 = top).
  Offset pointAt(double t) => Offset.lerp(bottomCenter, topCenter, t.clamp(0, 1))!;

  double get length => (topCenter - bottomCenter).distance;

  Offset get direction {
    final d = topCenter - bottomCenter;
    final l = d.distance;
    return l == 0 ? const Offset(0, -1) : d / l;
  }

  Offset get normal => Offset(-direction.dy, direction.dx);

  /// The rails stop short of the cell centres so numbers stay readable.
  Offset railStart(double cellSize) => bottomCenter + direction * (cellSize * 0.12);
  Offset railEnd(double cellSize) => topCenter - direction * (cellSize * 0.12);

  /// Centres of the rungs, bottom to top.
  List<Offset> rungPositions(double cellSize) {
    final start = railStart(cellSize);
    final end = railEnd(cellSize);
    final usable = (end - start).distance;
    final spacing = cellSize * 0.34;
    final count = (usable / spacing).floor();
    return [
      for (var i = 0; i <= count; i++) Offset.lerp(start, end, count == 0 ? 0.5 : i / count)!,
    ];
  }

  /// Where a climbing token stops: the bottom cell, every rung, the top cell.
  List<Offset> climbWaypoints(double cellSize) =>
      [bottomCenter, ...rungPositions(cellSize), topCenter];

  /// Position of a token climbing rung by rung at overall progress [p].
  /// Each rung-to-rung hop is eased so the climb has a rhythm.
  Offset climbPositionAt(double p, double cellSize) {
    final wp = climbWaypoints(cellSize);
    final segments = wp.length - 1;
    final f = p.clamp(0.0, 1.0) * segments;
    final i = f.floor().clamp(0, segments - 1);
    final frac = Curves.easeInOut.transform((f - i).clamp(0.0, 1.0));
    return Offset.lerp(wp[i], wp[i + 1], frac)!;
  }

  /// Index of the rung the token is on (or just left) at progress [p], or
  /// null when still on the ground / already on top.
  int? activeRungAt(double p, double cellSize) {
    final rungs = rungPositions(cellSize).length;
    final segments = rungs + 1;
    final i = (p.clamp(0.0, 1.0) * segments).floor();
    if (i <= 0 || i > rungs) return null;
    return i - 1;
  }
}

/// Draws a ladder in the world's material: bamboo, ice, rope, steel or coral.
class LadderRenderer {
  const LadderRenderer([this.theme = BoardTheme.jungle]);

  final BoardTheme theme;

  void paint(Canvas canvas, LadderShape ladder, double cellSize) {
    if (ladder.length == 0) return;
    final normal = ladder.normal;
    final dir = ladder.direction;
    final railGap = cellSize * 0.18;
    final railWidth = cellSize * 0.075;
    final start = ladder.railStart(cellSize);
    final end = ladder.railEnd(cellSize);
    final rungs = ladder.rungPositions(cellSize);
    final style = theme.ladderStyle;

    final shadow = Paint()
      ..color = const Color(0x44000000)
      ..strokeWidth = railWidth + 2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    for (final sign in const [1.0, -1.0]) {
      canvas.drawLine(start + normal * (railGap * sign) + const Offset(2, 3), end + normal * (railGap * sign) + const Offset(2, 3), shadow);
    }

    switch (style) {
      case LadderStyle.rope:
        _rope(canvas, start, end, normal, dir, railGap, railWidth, rungs, cellSize);
      case LadderStyle.steel:
        _steel(canvas, start, end, normal, railGap, railWidth, rungs);
      case LadderStyle.ice:
        _ice(canvas, start, end, normal, dir, railGap, railWidth, rungs, cellSize);
      case LadderStyle.coral:
        _coral(canvas, start, end, normal, dir, railGap, railWidth, rungs, cellSize);
      case LadderStyle.bamboo:
        _bamboo(canvas, start, end, normal, dir, railGap, railWidth, rungs, cellSize);
    }
  }

  void _rails(Canvas c, Offset start, Offset end, Offset normal, double gap, double w, {required Color dark, required Color main, required Color light}) {
    for (final sign in const [1.0, -1.0]) {
      final a = start + normal * (gap * sign);
      final b = end + normal * (gap * sign);
      c.drawLine(a, b, Paint()..color = dark..strokeWidth = w + 2..strokeCap = StrokeCap.round);
      c.drawLine(a, b, Paint()..color = main..strokeWidth = w..strokeCap = StrokeCap.round);
      c.drawLine(a - normal * (w * 0.2), b - normal * (w * 0.2), Paint()..color = light..strokeWidth = w * 0.35..strokeCap = StrokeCap.round);
    }
  }

  void _rungsPlain(Canvas c, List<Offset> rungs, Offset normal, double gap, double w, {required Color dark, required Color main}) {
    for (final r in rungs) {
      c.drawLine(r + normal * gap, r - normal * gap, Paint()..color = dark..strokeWidth = w * 0.8 + 2..strokeCap = StrokeCap.round);
      c.drawLine(r + normal * gap, r - normal * gap, Paint()..color = main..strokeWidth = w * 0.8..strokeCap = StrokeCap.round);
    }
  }

  void _bamboo(Canvas c, Offset start, Offset end, Offset normal, Offset dir, double gap, double w, List<Offset> rungs, double cs) {
    const dark = Color(0xFF5B6B1E);
    const main = Color(0xFFB9C45A);
    const light = Color(0xFFE6EDA0);
    _rungsPlain(c, rungs, normal, gap, w, dark: dark, main: const Color(0xFFA4B04C));
    _rails(c, start, end, normal, gap, w, dark: dark, main: main, light: light);
    // Bamboo nodes along the rails.
    final len = (end - start).distance;
    for (var d = cs * 0.2; d < len; d += cs * 0.5) {
      for (final sign in const [1.0, -1.0]) {
        final p = start + dir * d + normal * (gap * sign);
        c.drawLine(p + normal * (w * 0.6), p - normal * (w * 0.6), Paint()..color = dark..strokeWidth = 2..strokeCap = StrokeCap.round);
      }
    }
  }

  void _ice(Canvas c, Offset start, Offset end, Offset normal, Offset dir, double gap, double w, List<Offset> rungs, double cs) {
    const dark = Color(0xFF5C8BC4);
    const main = Color(0xFFBFE0FF);
    const light = Color(0xFFFFFFFF);
    _rungsPlain(c, rungs, normal, gap, w, dark: dark, main: const Color(0xFFD6ECFF));
    _rails(c, start, end, normal, gap, w, dark: dark, main: main, light: light);
    // Icicles hanging off the rungs.
    for (final r in rungs) {
      for (final k in const [-0.5, 0.2]) {
        final base = r + normal * (gap * k);
        final tip = base + Offset(0, cs * 0.12);
        c.drawPath(Path()..moveTo(base.dx - 2, base.dy)..lineTo(base.dx + 2, base.dy)..lineTo(tip.dx, tip.dy)..close(), Paint()..color = const Color(0xCCE6F4FF));
      }
    }
  }

  void _rope(Canvas c, Offset start, Offset end, Offset normal, Offset dir, double gap, double w, List<Offset> rungs, double cs) {
    const dark = Color(0xFF7A5A2E);
    const rope = Color(0xFFC9A268);
    final len = (end - start).distance;
    // Twisted rope rails: a wavy line with a darker twin.
    for (final sign in const [1.0, -1.0]) {
      final path = Path();
      for (var d = 0.0; d <= len; d += 3) {
        final p = start + dir * d + normal * (gap * sign + math.sin(d / 5) * w * 0.25);
        if (d == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      c.drawPath(path, Paint()..color = dark..style = PaintingStyle.stroke..strokeWidth = w * 0.9 + 2..strokeCap = StrokeCap.round);
      c.drawPath(path, Paint()..color = rope..style = PaintingStyle.stroke..strokeWidth = w * 0.9..strokeCap = StrokeCap.round);
    }
    // Wooden rungs tied on with knots.
    for (final r in rungs) {
      c.drawLine(r + normal * (gap * 1.1), r - normal * (gap * 1.1), Paint()..color = const Color(0xFF5A3617)..strokeWidth = w * 0.9 + 2..strokeCap = StrokeCap.round);
      c.drawLine(r + normal * (gap * 1.1), r - normal * (gap * 1.1), Paint()..color = const Color(0xFF9C6A3A)..strokeWidth = w * 0.9..strokeCap = StrokeCap.round);
      for (final sign in const [1.0, -1.0]) {
        c.drawCircle(r + normal * (gap * sign), w * 0.75, Paint()..color = dark);
        c.drawCircle(r + normal * (gap * sign), w * 0.5, Paint()..color = rope);
      }
    }
  }

  void _steel(Canvas c, Offset start, Offset end, Offset normal, double gap, double w, List<Offset> rungs) {
    const dark = Color(0xFF3B4753);
    const main = Color(0xFF8E9BA8);
    const light = Color(0xFFD5DEE6);
    _rungsPlain(c, rungs, normal, gap, w, dark: dark, main: const Color(0xFF7C8996));
    _rails(c, start, end, normal, gap, w, dark: dark, main: main, light: light);
    // Rivets where rungs meet rails.
    for (final r in rungs) {
      for (final sign in const [1.0, -1.0]) {
        c.drawCircle(r + normal * (gap * sign), w * 0.3, Paint()..color = dark);
        c.drawCircle(r + normal * (gap * sign) - Offset(w * 0.08, w * 0.08), w * 0.14, Paint()..color = light);
      }
    }
  }

  void _coral(Canvas c, Offset start, Offset end, Offset normal, Offset dir, double gap, double w, List<Offset> rungs, double cs) {
    const dark = Color(0xFFB04A6C);
    const main = Color(0xFFFF8FA3);
    const light = Color(0xFFFFD1DA);
    _rungsPlain(c, rungs, normal, gap, w, dark: const Color(0xFF2A8C8C), main: const Color(0xFF5FD3C8));
    _rails(c, start, end, normal, gap, w, dark: dark, main: main, light: light);
    // Coral nubs along the rails and tiny shells on rungs.
    final len = (end - start).distance;
    for (var d = cs * 0.15; d < len; d += cs * 0.3) {
      for (final sign in const [1.0, -1.0]) {
        final p = start + dir * d + normal * (gap * sign + w * 0.55 * sign);
        c.drawCircle(p, w * 0.32, Paint()..color = light);
      }
    }
    for (final r in rungs) {
      c.drawCircle(r, w * 0.35, Paint()..color = const Color(0xFFFFF4D6));
    }
  }

  /// Glow drawn over the ladder while a token climbs it: the whole ladder
  /// gets a soft halo and the rung under the token lights up.
  void paintActive(Canvas canvas, LadderShape ladder, double cellSize, double progress) {
    final railGap = cellSize * 0.18;
    final halo = Paint()
      ..color = theme.accent.withValues(alpha: 0.28)
      ..strokeWidth = railGap * 2.6
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawLine(ladder.railStart(cellSize), ladder.railEnd(cellSize), halo);

    final rungIndex = ladder.activeRungAt(progress, cellSize);
    if (rungIndex == null) return;
    final c = ladder.rungPositions(cellSize)[rungIndex];
    final normal = ladder.normal;
    canvas.drawLine(
      c + normal * railGap,
      c - normal * railGap,
      Paint()
        ..color = theme.cellFinal
        ..strokeWidth = cellSize * 0.075
        ..strokeCap = StrokeCap.round,
    );
  }
}
