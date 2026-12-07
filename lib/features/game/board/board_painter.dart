import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'dart:math' as math;

import '../../../core/constants/board_constants.dart';
import '../../../core/theme/board_theme.dart';
import '../../../core/utils/board_geometry.dart';
import '../models/board_config.dart';
import 'ladder_renderer.dart';
import 'snake_renderer.dart';

/// Caches everything that does not change frame to frame: the cell grid,
/// numbers and ladders are recorded into a [ui.Picture]; snake spines are
/// sampled once per board size.
class BoardLayout {
  BoardLayout({required this.size, required this.board, this.theme = BoardTheme.jungle})
      : geometry = BoardGeometry(size) {
    var seed = 0;
    for (final e in board.snakes.entries) {
      snakes.add(SnakeShape.build(
        head: e.key,
        tail: e.value,
        headCenter: geometry.centerOf(e.key),
        tailCenter: geometry.centerOf(e.value),
        cellSize: geometry.cellSize,
        seed: seed++,
        palette: theme.snakes,
      ));
    }
    for (final e in board.ladders.entries) {
      ladders.add(LadderShape(
        bottom: e.key,
        top: e.value,
        bottomCenter: geometry.centerOf(e.key),
        topCenter: geometry.centerOf(e.value),
      ));
    }
  }

  final double size;
  final BoardConfig board;
  final BoardTheme theme;
  final BoardGeometry geometry;
  final List<SnakeShape> snakes = [];
  final List<LadderShape> ladders = [];
  ui.Picture? _staticLayer;

  SnakeShape? snakeAt(int head) {
    for (final s in snakes) {
      if (s.head == head) return s;
    }
    return null;
  }

  LadderShape? ladderAt(int bottom) {
    for (final l in ladders) {
      if (l.bottom == bottom) return l;
    }
    return null;
  }

  ui.Picture staticLayer() {
    final existing = _staticLayer;
    if (existing != null) return existing;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _paintCells(canvas);
    final ladderRenderer = LadderRenderer(theme);
    for (final l in ladders) {
      ladderRenderer.paint(canvas, l, geometry.cellSize);
    }
    return _staticLayer = recorder.endRecording();
  }

  void _paintCells(Canvas canvas) {
    final cs = geometry.cellSize;
    final numberStyle = TextStyle(
      color: theme.cellNumber,
      fontSize: cs * 0.27,
      fontWeight: FontWeight.w800,
    );
    final border = Paint()
      ..color = theme.cellBorder.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rng = math.Random(11);

    for (var cell = 1; cell <= BoardConstants.cellCount; cell++) {
      final rect = geometry.rectOf(cell);
      final (row, col) = BoardGeometry.rowColOf(cell);
      Color fill = (row + col).isEven ? theme.cellA : theme.cellB;
      if (theme.cellTints.isNotEmpty) {
        // Diagonal bands of extra tints so the board is not a flat checkerboard.
        final band = ((row + col) ~/ 2) % (theme.cellTints.length + 1);
        if (band > 0) fill = Color.lerp(fill, theme.cellTints[band - 1], 0.6)!;
      }
      if (board.isSnakeHead(cell)) {
        fill = Color.lerp(fill, theme.snakeCellTint, 0.55)!;
      } else if (board.isLadderBottom(cell)) {
        fill = Color.lerp(fill, theme.ladderCellTint, 0.6)!;
      } else if (cell == BoardConstants.finalCell) {
        fill = theme.cellFinal;
      }
      final rrect = RRect.fromRectAndRadius(rect.deflate(0.8), Radius.circular(cs * 0.14));
      // Subtle top-light so cells read as tiles, not flat squares.
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(fill, const Color(0xFFFFFFFF), 0.18)!, fill, Color.lerp(fill, const Color(0xFF000000), 0.06)!],
          ).createShader(rect),
      );
      canvas.drawRRect(rrect, border);
      _decorateCell(canvas, rect, cs, rng);
      if (board.isMystery(cell)) _paintMystery(canvas, rect, cs);

      final tp = TextPainter(
        text: TextSpan(text: '$cell', style: numberStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, rect.topLeft + Offset(cs * 0.09, cs * 0.05));
    }

    _paintFinishFlag(canvas, geometry.rectOf(BoardConstants.finalCell), cs);
  }

  /// Golden question-mark tile for a mystery cell.
  void _paintMystery(Canvas canvas, Rect cell, double cs) {
    final c = cell.center + Offset(cs * 0.12, cs * 0.14);
    final r = cs * 0.2;
    canvas.drawCircle(c, r + 2, Paint()..color = const Color(0x44000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.drawCircle(c, r, Paint()..shader = RadialGradient(colors: const [Color(0xFFFFE28A), Color(0xFFE09A1B)]).createShader(Rect.fromCircle(center: c, radius: r)));
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF7A4B00)..style = PaintingStyle.stroke..strokeWidth = 1.5);
    final tp = TextPainter(
      text: TextSpan(text: '?', style: TextStyle(color: const Color(0xFF5C2E00), fontSize: r * 1.5, fontWeight: FontWeight.w900)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  /// Checkered finish flag on a pole, planted in cell 100.
  void _paintFinishFlag(Canvas canvas, Rect cell, double cs) {
    final base = Offset(cell.left + cs * 0.3, cell.bottom - cs * 0.1);
    final top = Offset(cell.left + cs * 0.3, cell.top + cs * 0.28);
    canvas.drawLine(base + const Offset(1.5, 1.5), top + const Offset(1.5, 1.5), Paint()..color = const Color(0x55000000)..strokeWidth = cs * 0.05..strokeCap = StrokeCap.round);
    canvas.drawLine(base, top, Paint()..color = const Color(0xFF4A3B2A)..strokeWidth = cs * 0.05..strokeCap = StrokeCap.round);
    canvas.drawCircle(top, cs * 0.05, Paint()..color = const Color(0xFFFFC857));
    final w = cs * 0.5;
    final h = cs * 0.34;
    final flag = Path()
      ..moveTo(top.dx, top.dy)
      ..quadraticBezierTo(top.dx + w * 0.5, top.dy - h * 0.12, top.dx + w, top.dy + h * 0.05)
      ..lineTo(top.dx + w, top.dy + h * 1.05)
      ..quadraticBezierTo(top.dx + w * 0.5, top.dy + h * 0.9, top.dx, top.dy + h)
      ..close();
    canvas.save();
    canvas.clipPath(flag);
    const rows = 3;
    const cols = 5;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(top.dx + c * w / cols, top.dy - h * 0.12 + r * h * 1.2 / rows, w / cols + 0.5, h * 1.2 / rows + 0.5);
        canvas.drawRect(rect, Paint()..color = (r + c).isEven ? const Color(0xFF1B1B1B) : const Color(0xFFFFFFFF));
      }
    }
    canvas.restore();
    canvas.drawPath(flag, Paint()..color = const Color(0xFF1B1B1B)..style = PaintingStyle.stroke..strokeWidth = 1.2);
  }

  /// Per-theme texture: snow caps, sand grains, rain gloss, water ripples,
  /// jungle grass tufts. Deterministic so the cached layer is stable.
  void _decorateCell(Canvas canvas, Rect rect, double cs, math.Random rng) {
    switch (theme.particle) {
      case ParticleKind.snow:
        final cap = Path()
          ..moveTo(rect.left + cs * 0.1, rect.top + cs * 0.12)
          ..quadraticBezierTo(rect.left + cs * 0.3, rect.top + cs * 0.02, rect.left + cs * 0.5, rect.top + cs * 0.1)
          ..quadraticBezierTo(rect.left + cs * 0.7, rect.top + cs * 0.18, rect.right - cs * 0.1, rect.top + cs * 0.08)
          ..lineTo(rect.right - cs * 0.1, rect.top + cs * 0.03)
          ..lineTo(rect.left + cs * 0.1, rect.top + cs * 0.03)
          ..close();
        canvas.drawPath(cap, Paint()..color = const Color(0xAAFFFFFF));
      case ParticleKind.sand:
        final paint = Paint()..color = theme.cellBorder.withValues(alpha: 0.18);
        for (var i = 0; i < 5; i++) {
          canvas.drawCircle(Offset(rect.left + cs * (0.15 + rng.nextDouble() * 0.7), rect.top + cs * (0.45 + rng.nextDouble() * 0.45)), cs * 0.018, paint);
        }
      case ParticleKind.rain:
        canvas.drawLine(
          Offset(rect.left + cs * 0.15, rect.bottom - cs * 0.14),
          Offset(rect.right - cs * 0.15, rect.bottom - cs * 0.14),
          Paint()
            ..color = const Color(0x55FFFFFF)
            ..strokeWidth = cs * 0.04
            ..strokeCap = StrokeCap.round,
        );
      case ParticleKind.bubbles:
        final paint = Paint()
          ..color = theme.cellBorder.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        final path = Path()..moveTo(rect.left + cs * 0.1, rect.bottom - cs * 0.22);
        for (var i = 1; i <= 4; i++) {
          final x = rect.left + cs * (0.1 + 0.2 * i);
          path.quadraticBezierTo(x - cs * 0.1, rect.bottom - cs * (i.isOdd ? 0.3 : 0.14), x, rect.bottom - cs * 0.22);
        }
        canvas.drawPath(path, paint);
      case ParticleKind.leaves:
        final paint = Paint()
          ..color = theme.cellBorder.withValues(alpha: 0.22)
          ..strokeWidth = cs * 0.03
          ..strokeCap = StrokeCap.round;
        final bx = rect.left + cs * (0.6 + rng.nextDouble() * 0.25);
        final by = rect.bottom - cs * 0.1;
        for (final dx in [-0.06, 0.0, 0.06]) {
          canvas.drawLine(Offset(bx, by), Offset(bx + cs * dx, by - cs * 0.14), paint);
        }
    }
  }

  void dispose() {
    _staticLayer?.dispose();
    _staticLayer = null;
  }
}

/// Paints the whole board: cached static layer, animated snakes and the
/// glow under the current player's cell.
class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.layout,
    required this.time,
    this.highlightCell,
    this.highlightColor,
    this.activeSnakeHead,
    this.activeLadderBottom,
    this.transitionProgress = 0,
  });

  final BoardLayout layout;

  /// Looping animation value in 0..1.
  final double time;
  final int? highlightCell;
  final Color? highlightColor;

  /// Head cell of the snake currently swallowing a token, if any.
  final int? activeSnakeHead;

  /// Bottom cell of the ladder currently being climbed, if any.
  final int? activeLadderBottom;

  /// Progress (0..1) of the active slide / climb.
  final double transitionProgress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPicture(layout.staticLayer());
    if (layout.theme.glow.a > 0) {
      // Slow-moving light sweep (caustics / haze / aurora) over the board.
      final x = (math.sin(time * 2 * math.pi) * 0.5 + 0.5) * size.width;
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            center: Alignment(x / size.width * 2 - 1, -0.6),
            radius: 1.1,
            colors: [layout.theme.glow, layout.theme.glow.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }

    final hc = highlightCell;
    if (hc != null && hc >= 1 && hc <= BoardConstants.cellCount) {
      final rect = layout.geometry.rectOf(hc);
      final pulse = 0.5 + 0.5 * ((time * 4) % 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(1.5), Radius.circular(layout.geometry.cellSize * 0.14)),
        Paint()
          ..color = (highlightColor ?? layout.theme.accent).withValues(alpha: 0.35 + 0.3 * pulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    final lb = activeLadderBottom;
    if (lb != null) {
      final ladder = layout.ladderAt(lb);
      if (ladder != null) {
        LadderRenderer(layout.theme).paintActive(canvas, ladder, layout.geometry.cellSize, transitionProgress);
      }
    }

    const renderer = SnakeRenderer();
    for (final snake in layout.snakes) {
      renderer.paint(
        canvas,
        snake,
        layout.geometry.cellSize,
        time,
        bite: snake.head == activeSnakeHead ? transitionProgress : null,
      );
    }
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.layout != layout ||
      old.time != time ||
      old.highlightCell != highlightCell ||
      old.highlightColor != highlightColor ||
      old.activeSnakeHead != activeSnakeHead ||
      old.activeLadderBottom != activeLadderBottom ||
      old.transitionProgress != transitionProgress;
}
