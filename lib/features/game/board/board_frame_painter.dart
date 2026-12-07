import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/board_theme.dart';

/// Textured frame around the board: wooden planks with grain, cracked ice,
/// sandstone blocks, riveted steel, or coral with shells. Painted behind
/// the (inset) board.
class BoardFramePainter extends CustomPainter {
  BoardFramePainter({required this.theme, required this.cellSize});

  final BoardTheme theme;
  final double cellSize;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(cellSize * 0.3));
    final border = cellSize * 0.09;
    final inner = RRect.fromRectAndRadius((Offset.zero & size).deflate(border), Radius.circular(cellSize * 0.22));

    canvas.drawRRect(outer.shift(const Offset(0, 6)), Paint()..color = Colors.black.withValues(alpha: 0.3)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.save();
    canvas.clipRRect(outer);
    canvas.drawRRect(outer, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [theme.frameLight, theme.frame]).createShader(Offset.zero & size));
    final rng = math.Random(3);
    switch (theme.frameStyle) {
      case FrameStyle.planks:
        _planks(canvas, size, rng);
      case FrameStyle.ice:
        _ice(canvas, size, rng);
      case FrameStyle.sandstone:
        _sandstone(canvas, size, rng);
      case FrameStyle.steel:
        _steel(canvas, size);
      case FrameStyle.coral:
        _coral(canvas, size, rng);
    }
    // Bevel: light on top-left, dark on bottom-right.
    canvas.drawRRect(outer.deflate(1), Paint()..color = Colors.white.withValues(alpha: 0.25)..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawRRect(inner, Paint()..color = Colors.black.withValues(alpha: 0.35)..style = PaintingStyle.stroke..strokeWidth = 3);
    canvas.restore();
    // Clear the inside so the board shows through cleanly.
    canvas.drawRRect(inner, Paint()..blendMode = BlendMode.clear);
    canvas.drawRRect(inner, Paint()..color = theme.frame..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }

  void _planks(Canvas c, Size s, math.Random rng) {
    final grain = Paint()..color = Colors.black.withValues(alpha: 0.18)..strokeWidth = 1;
    for (var i = 0; i < 70; i++) {
      final horizontal = rng.nextBool();
      final x = rng.nextDouble() * s.width;
      final y = rng.nextDouble() * s.height;
      final len = 20 + rng.nextDouble() * 60;
      if (horizontal) {
        c.drawLine(Offset(x, y), Offset(x + len, y + rng.nextDouble() * 2 - 1), grain);
      } else {
        c.drawLine(Offset(x, y), Offset(x + rng.nextDouble() * 2 - 1, y + len), grain);
      }
    }
    // Corner leaves in the accent colour.
    for (final corner in [Offset.zero, Offset(s.width, 0), Offset(0, s.height), Offset(s.width, s.height)]) {
      final sx = corner.dx == 0 ? 1.0 : -1.0;
      final sy = corner.dy == 0 ? 1.0 : -1.0;
      final leaf = Path()
        ..moveTo(corner.dx, corner.dy)
        ..quadraticBezierTo(corner.dx + sx * cellSize * 0.5, corner.dy + sy * cellSize * 0.05, corner.dx + sx * cellSize * 0.3, corner.dy + sy * cellSize * 0.35)
        ..quadraticBezierTo(corner.dx + sx * cellSize * 0.05, corner.dy + sy * cellSize * 0.5, corner.dx, corner.dy)
        ..close();
      c.drawPath(leaf, Paint()..color = theme.secondary.withValues(alpha: 0.7));
    }
  }

  void _ice(Canvas c, Size s, math.Random rng) {
    final crack = Paint()..color = Colors.white.withValues(alpha: 0.45)..strokeWidth = 1;
    for (var i = 0; i < 24; i++) {
      var p = Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height);
      final path = Path()..moveTo(p.dx, p.dy);
      for (var k = 0; k < 4; k++) {
        p += Offset(rng.nextDouble() * 30 - 15, rng.nextDouble() * 30 - 15);
        path.lineTo(p.dx, p.dy);
      }
      c.drawPath(path, crack..style = PaintingStyle.stroke);
    }
    c.drawRect(Offset.zero & s, Paint()..shader = LinearGradient(colors: [Colors.white.withValues(alpha: 0.35), Colors.white.withValues(alpha: 0)], begin: Alignment.topLeft, end: Alignment.center).createShader(Offset.zero & s));
  }

  void _sandstone(Canvas c, Size s, math.Random rng) {
    final mortar = Paint()..color = Colors.black.withValues(alpha: 0.25)..strokeWidth = 1.5;
    final block = cellSize * 0.5;
    for (var y = 0.0; y < s.height; y += block * 0.6) {
      c.drawLine(Offset(0, y), Offset(s.width, y), mortar);
      final off = ((y / (block * 0.6)).round().isEven) ? 0.0 : block / 2;
      for (var x = off; x < s.width; x += block) {
        c.drawLine(Offset(x, y), Offset(x, y + block * 0.6), mortar);
      }
    }
    final grain = Paint()..color = Colors.white.withValues(alpha: 0.12);
    for (var i = 0; i < 120; i++) {
      c.drawCircle(Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height), 1, grain);
    }
  }

  void _steel(Canvas c, Size s) {
    final step = cellSize * 0.5;
    final rivet = Paint()..color = Colors.black.withValues(alpha: 0.4);
    final shine = Paint()..color = Colors.white.withValues(alpha: 0.5);
    final inset = cellSize * 0.045;
    for (var x = step / 2; x < s.width; x += step) {
      for (final y in [inset, s.height - inset]) {
        c.drawCircle(Offset(x, y), 2.2, rivet);
        c.drawCircle(Offset(x - 0.7, y - 0.7), 0.9, shine);
      }
    }
    for (var y = step / 2; y < s.height; y += step) {
      for (final x in [inset, s.width - inset]) {
        c.drawCircle(Offset(x, y), 2.2, rivet);
        c.drawCircle(Offset(x - 0.7, y - 0.7), 0.9, shine);
      }
    }
    c.drawRect(Offset.zero & s, Paint()..shader = LinearGradient(colors: [Colors.white.withValues(alpha: 0.18), Colors.transparent, Colors.black.withValues(alpha: 0.15)], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(Offset.zero & s));
  }

  void _coral(Canvas c, Size s, math.Random rng) {
    const colors = [Color(0xFFFF8FA3), Color(0xFFFFC857), Color(0xFF5FE3D0), Color(0xFFFFD1DA)];
    for (var i = 0; i < 90; i++) {
      final onTop = rng.nextBool();
      final p = onTop
          ? Offset(rng.nextDouble() * s.width, rng.nextBool() ? rng.nextDouble() * cellSize * 0.09 : s.height - rng.nextDouble() * cellSize * 0.09)
          : Offset(rng.nextBool() ? rng.nextDouble() * cellSize * 0.09 : s.width - rng.nextDouble() * cellSize * 0.09, rng.nextDouble() * s.height);
      c.drawCircle(p, 1.5 + rng.nextDouble() * 2.5, Paint()..color = colors[rng.nextInt(colors.length)].withValues(alpha: 0.75));
    }
  }

  @override
  bool shouldRepaint(BoardFramePainter old) => old.theme != theme || old.cellSize != cellSize;
}
