import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../../core/theme/board_theme.dart';

/// A pre-computed snake: its curved spine sampled into points, ready to be
/// drawn and followed by a sliding token.
class SnakeShape {
  SnakeShape._({
    required this.head,
    required this.tail,
    required this.path,
    required this.points,
    required this.tangents,
    required this.colorIndex,
    required this.seed,
    required this.palette,
  });

  final int head;
  final int tail;
  final Path path;

  /// Sampled spine from head (index 0) to tail.
  final List<Offset> points;

  /// Unit tangent at each sample, pointing from head towards tail.
  final List<Offset> tangents;
  final int colorIndex;
  final int seed;

  /// Body / belly colour pairs from the active theme.
  final List<(Color, Color)> palette;

  Color get bodyColor => palette[colorIndex % palette.length].$1;
  Color get bellyColor => palette[colorIndex % palette.length].$2;

  Offset get headCenter => points.first;
  Offset get tailCenter => points.last;

  /// Point on the un-swayed spine at fraction [t] (0 = head, 1 = tail).
  Offset pointAt(double t) => _lerpSamples(points, t);

  /// Unit tangent at fraction [t].
  Offset tangentAt(double t) {
    final v = _lerpSamples(tangents, t);
    final d = v.distance;
    return d == 0 ? const Offset(0, 1) : v / d;
  }

  /// Lateral sway of sample [i] at animation [time] (0..1 looping).
  /// Zero at both ends so the head and tail stay inside their cells.
  Offset swayAt(int i, double time, double cellSize, {double intensity = 1}) {
    final t = points.length == 1 ? 0.0 : i / (points.length - 1);
    final tan = tangents[i];
    final normal = Offset(-tan.dy, tan.dx);
    final envelope = 4 * t * (1 - t);
    final wave = math.sin(time * 2 * math.pi + seed + t * 7) *
        cellSize *
        0.07 *
        envelope *
        intensity;
    return normal * wave;
  }

  /// All spine samples with sway applied.
  List<Offset> swayedPoints(double time, double cellSize, {double intensity = 1}) {
    return List<Offset>.generate(
      points.length,
      (i) => points[i] + swayAt(i, time, cellSize, intensity: intensity),
    );
  }

  /// Point on the swayed spine at fraction [t]; this is what a sliding token
  /// follows so it stays glued to the drawn body.
  Offset swayedPointAt(double t, double time, double cellSize, {double intensity = 1}) {
    final clamped = t.clamp(0.0, 1.0);
    final f = clamped * (points.length - 1);
    final i = f.floor();
    final j = math.min(i + 1, points.length - 1);
    final a = points[i] + swayAt(i, time, cellSize, intensity: intensity);
    final b = points[j] + swayAt(j, time, cellSize, intensity: intensity);
    return Offset.lerp(a, b, f - i)!;
  }

  Offset _lerpSamples(List<Offset> list, double t) {
    final clamped = t.clamp(0.0, 1.0);
    final f = clamped * (list.length - 1);
    final i = f.floor();
    final j = math.min(i + 1, list.length - 1);
    return Offset.lerp(list[i], list[j], f - i)!;
  }

  /// Builds a snake between two cell centres. [seed] varies the curve so
  /// every snake looks different.
  factory SnakeShape.build({
    required int head,
    required int tail,
    required Offset headCenter,
    required Offset tailCenter,
    required double cellSize,
    required int seed,
    List<(Color, Color)>? palette,
  }) {
    final rng = math.Random(seed * 7919 + head * 31 + tail);
    final delta = tailCenter - headCenter;
    final length = delta.distance;
    final dir = length == 0 ? const Offset(0, 1) : delta / length;
    final normal = Offset(-dir.dy, dir.dx);
    final side = rng.nextBool() ? 1.0 : -1.0;
    final amp1 = cellSize * (0.9 + rng.nextDouble() * 0.9) * side;
    final amp2 = cellSize * (0.9 + rng.nextDouble() * 0.9) * -side;
    final c1 = headCenter + dir * (length * 0.3) + normal * amp1;
    final c2 = headCenter + dir * (length * 0.7) + normal * amp2;

    final path = Path()
      ..moveTo(headCenter.dx, headCenter.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, tailCenter.dx, tailCenter.dy);

    final points = <Offset>[];
    final tangents = <Offset>[];
    final step = math.max(2.0, cellSize * 0.11);
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d <= metric.length; d += step) {
        final t = metric.getTangentForOffset(d);
        if (t == null) continue;
        points.add(t.position);
        tangents.add(t.vector);
      }
      final end = metric.getTangentForOffset(metric.length);
      if (end != null && (points.isEmpty || points.last != end.position)) {
        points.add(end.position);
        tangents.add(end.vector);
      }
    }
    return SnakeShape._(
      head: head,
      tail: tail,
      path: path,
      points: points,
      tangents: tangents,
      colorIndex: seed,
      seed: seed,
      palette: palette ?? BoardTheme.jungle.snakes,
    );
  }
}

/// Draws a [SnakeShape] with a tapering, shaded 3D-style body, an animated
/// head, eyes and a flicking tongue. [time] is 0..1 and loops.
///
/// While a token slides down the snake, pass [bite] (0..1 progress of the
/// slide): the snake lunges and opens wide at the start, thrashes harder,
/// and a swallow bulge travels down the body with the token.
class SnakeRenderer {
  const SnakeRenderer();

  void paint(
    Canvas canvas,
    SnakeShape snake,
    double cellSize,
    double time, {
    double? bite,
  }) {
    final n = snake.points.length;
    if (n < 2) return;

    final body = snake.bodyColor;
    final belly = snake.bellyColor;
    final outline = Color.lerp(body, const Color(0xFF000000), 0.5)!;
    final dark = Color.lerp(body, const Color(0xFF000000), 0.28)!;
    final light = Color.lerp(body, const Color(0xFFFFFFFF), 0.25)!;

    // Lunge envelope: strong at the start of a bite, fading by a third in.
    final lunge = bite == null ? 0.0 : (bite < 0.35 ? math.sin(math.pi * bite / 0.35) : 0.0);
    final thrash = bite == null ? 1.0 : 1 + 1.6 * math.sin(math.pi * bite);
    final pts = snake.swayedPoints(time, cellSize, intensity: thrash);

    double radiusAt(int i) {
      final t = i / (n - 1);
      // Thin neck, thick middle, slim tail — like a real snake.
      final profile = math.sin(math.pi * (0.12 + 0.88 * t)).clamp(0.0, 1.0);
      var r = cellSize * (0.07 + 0.13 * profile) * (1 - 0.55 * t * t);
      if (bite != null) {
        final d = t - bite;
        r *= 1 + 0.55 * math.exp(-(d * d) / 0.0025);
      }
      return r;
    }

    // Build a closed outline: left edge head->tail, right edge tail->head.
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i < n; i++) {
      final tan = i < n - 1 ? pts[i + 1] - pts[i] : pts[i] - pts[i - 1];
      final len = tan.distance;
      final nrm = len == 0 ? const Offset(0, 1) : Offset(-tan.dy / len, tan.dx / len);
      final r = radiusAt(i);
      left.add(pts[i] + nrm * r);
      right.add(pts[i] - nrm * r);
    }
    final bodyPath = Path()..moveTo(left.first.dx, left.first.dy);
    for (final p in left.skip(1)) {
      bodyPath.lineTo(p.dx, p.dy);
    }
    for (final p in right.reversed) {
      bodyPath.lineTo(p.dx, p.dy);
    }
    bodyPath.close();

    // Shadow, outline, body gradient.
    canvas.save();
    canvas.translate(cellSize * 0.05, cellSize * 0.09);
    canvas.drawPath(bodyPath, Paint()..color = const Color(0x44000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.restore();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    final bounds = bodyPath.getBounds();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, body, dark],
          stops: const [0, 0.45, 1],
        ).createShader(bounds),
    );

    // Belly stripe: a thinner band along the spine, lighter colour.
    final bellyPath = Path();
    for (var i = 0; i < n; i++) {
      final tan = i < n - 1 ? pts[i + 1] - pts[i] : pts[i] - pts[i - 1];
      final len = tan.distance;
      final nrm = len == 0 ? const Offset(0, 1) : Offset(-tan.dy / len, tan.dx / len);
      final r = radiusAt(i) * 0.42;
      final p = pts[i] + nrm * (radiusAt(i) * 0.25);
      if (i == 0) {
        bellyPath.moveTo(p.dx + nrm.dx * r, p.dy + nrm.dy * r);
      } else {
        bellyPath.lineTo(p.dx + nrm.dx * r, p.dy + nrm.dy * r);
      }
    }
    for (var i = n - 1; i >= 0; i--) {
      final tan = i < n - 1 ? pts[i + 1] - pts[i] : pts[i] - pts[i - 1];
      final len = tan.distance;
      final nrm = len == 0 ? const Offset(0, 1) : Offset(-tan.dy / len, tan.dx / len);
      final r = radiusAt(i) * 0.42;
      final p = pts[i] + nrm * (radiusAt(i) * 0.25);
      bellyPath.lineTo(p.dx - nrm.dx * r, p.dy - nrm.dy * r);
    }
    bellyPath.close();
    canvas.drawPath(bellyPath, Paint()..color = belly.withValues(alpha: 0.55));

    // Scale pattern: little diamonds along the back, two rows, alternating.
    final scalePaint = Paint()..color = dark.withValues(alpha: 0.55);
    final scaleLight = Paint()..color = light.withValues(alpha: 0.35);
    final step = math.max(2, (n / 28).round());
    for (var i = step; i < n - step; i += step) {
      final tan = pts[i + 1] - pts[i - 1];
      final len = tan.distance;
      if (len == 0) continue;
      final dir = tan / len;
      final nrm = Offset(-dir.dy, dir.dx);
      final r = radiusAt(i);
      final size = r * 0.42;
      for (final side in [-0.45, 0.45]) {
        final c = pts[i] - nrm * (r * side) - nrm * (r * 0.1);
        final diamond = Path()
          ..moveTo(c.dx + dir.dx * size, c.dy + dir.dy * size)
          ..lineTo(c.dx + nrm.dx * size * 0.6, c.dy + nrm.dy * size * 0.6)
          ..lineTo(c.dx - dir.dx * size, c.dy - dir.dy * size)
          ..lineTo(c.dx - nrm.dx * size * 0.6, c.dy - nrm.dy * size * 0.6)
          ..close();
        canvas.drawPath(diamond, (i ~/ step).isEven ? scalePaint : scaleLight);
      }
    }

    _paintHead(canvas, snake, pts, cellSize, time, body, outline, lunge);
  }

  void _paintHead(
    Canvas canvas,
    SnakeShape snake,
    List<Offset> pts,
    double cellSize,
    double time,
    Color body,
    Color outline,
    double lunge,
  ) {
    final toBody = snake.tangents.first;
    final facing = -toBody;
    final angle = math.atan2(facing.dy, facing.dx);
    final bob = math.sin(time * 2 * math.pi * 2 + snake.seed) * cellSize * 0.03;
    final headPos = pts.first + facing * (cellSize * 0.16 * lunge);
    final headScale = 1 + 0.3 * lunge;
    final w = cellSize * 0.58 * headScale; // snout length
    final h = cellSize * 0.40 * headScale; // head width
    final light = Color.lerp(body, const Color(0xFFFFFFFF), 0.3)!;
    final dark = Color.lerp(body, const Color(0xFF000000), 0.25)!;

    canvas.save();
    canvas.translate(headPos.dx, headPos.dy);
    canvas.rotate(angle + bob * 0.4 - lunge * 0.15);

    // Head shape: wide at the jaw, rounding to a blunt snout.
    final head = Path()
      ..moveTo(-w * 0.25, -h * 0.5)
      ..cubicTo(w * 0.25, -h * 0.62, w * 0.75, -h * 0.4, w * 0.82, 0)
      ..cubicTo(w * 0.75, h * 0.4, w * 0.25, h * 0.62, -w * 0.25, h * 0.5)
      ..cubicTo(-w * 0.45, h * 0.3, -w * 0.45, -h * 0.3, -w * 0.25, -h * 0.5)
      ..close();
    canvas.drawPath(head, Paint()..color = outline..style = PaintingStyle.stroke..strokeWidth = 3..strokeJoin = StrokeJoin.round);
    canvas.drawPath(
      head,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light, body, dark],
        ).createShader(Rect.fromLTWH(-w * 0.45, -h * 0.62, w * 1.3, h * 1.24)),
    );
    // Brow ridge highlight.
    canvas.drawPath(
      Path()
        ..moveTo(-w * 0.1, -h * 0.42)
        ..quadraticBezierTo(w * 0.35, -h * 0.5, w * 0.65, -h * 0.2),
      Paint()..color = const Color(0x55FFFFFF)..style = PaintingStyle.stroke..strokeWidth = cellSize * 0.03..strokeCap = StrokeCap.round,
    );

    // Mouth line, or a gaping jaw with fangs while biting.
    final idleOpen = (math.sin(time * 2 * math.pi * 1.5 + snake.seed * 2) + 1) / 2;
    if (lunge > 0.05) {
      final jaw = Path()
        ..moveTo(w * 0.3, 0)
        ..lineTo(w * 0.78, -h * 0.42 * lunge)
        ..lineTo(w * 0.78, h * 0.42 * lunge)
        ..close();
      canvas.drawPath(jaw, Paint()..color = const Color(0xFF5A0F1C));
      final fang = Paint()..color = const Color(0xFFFFFFFF);
      for (final sign in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.62, sign * h * 0.34 * lunge)
            ..lineTo(w * 0.68, sign * h * 0.12 * lunge)
            ..lineTo(w * 0.72, sign * h * 0.36 * lunge)
            ..close(),
          fang,
        );
      }
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.35, h * 0.12)
          ..quadraticBezierTo(w * 0.6, h * (0.2 + 0.08 * idleOpen), w * 0.78, h * 0.05),
        Paint()..color = outline..style = PaintingStyle.stroke..strokeWidth = cellSize * 0.025..strokeCap = StrokeCap.round,
      );
    }
    // Nostrils.
    for (final sign in const [-1.0, 1.0]) {
      canvas.drawCircle(Offset(w * 0.66, sign * h * 0.14), cellSize * 0.016, Paint()..color = outline);
    }

    // Tongue flicks in and out (hidden while biting).
    if (lunge < 0.3) {
      final flick = (math.sin(time * 2 * math.pi * 3 + snake.seed) + 1) / 2;
      final tongueLen = cellSize * (0.1 + 0.22 * flick);
      final tonguePaint = Paint()
        ..color = const Color(0xFFE53950)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.03
        ..strokeCap = StrokeCap.round;
      final base = Offset(w * 0.8, 0);
      final tip = base + Offset(tongueLen, 0);
      canvas.drawLine(base, tip, tonguePaint);
      canvas.drawLine(tip, tip + Offset(cellSize * 0.07, -cellSize * 0.06), tonguePaint);
      canvas.drawLine(tip, tip + Offset(cellSize * 0.07, cellSize * 0.06), tonguePaint);
    }

    // Eyes: almond shaped with a slit pupil; blink now and then; angry brow when biting.
    final blink = ((time * 4 + snake.seed * 0.37) % 1.0) > 0.92 && lunge < 0.1;
    final eyeX = w * 0.3;
    final eyeY = h * 0.3;
    final eyeR = cellSize * 0.07 * (1 + 0.2 * lunge);
    for (final sign in const [-1.0, 1.0]) {
      final c = Offset(eyeX, eyeY * sign);
      if (blink) {
        canvas.drawLine(c + Offset(-eyeR, 0), c + Offset(eyeR, 0), Paint()..color = outline..strokeWidth = 2..strokeCap = StrokeCap.round);
        continue;
      }
      final eye = Rect.fromCenter(center: c, width: eyeR * 2.2, height: eyeR * 1.7);
      canvas.drawOval(eye.inflate(1.2), Paint()..color = outline);
      canvas.drawOval(eye, Paint()..color = Color.lerp(const Color(0xFFFFF4C2), const Color(0xFFFFB3A7), lunge)!);
      canvas.drawOval(
        Rect.fromCenter(center: c + Offset(eyeR * 0.3, 0), width: eyeR * (0.55 - 0.15 * lunge), height: eyeR * 1.4),
        Paint()..color = const Color(0xFF1B1B1B),
      );
      canvas.drawCircle(c + Offset(eyeR * 0.05, -eyeR * 0.4), eyeR * 0.22, Paint()..color = const Color(0xFFFFFFFF));
      if (lunge > 0.2) {
        canvas.drawLine(
          c + Offset(-eyeR * 1.1, sign * -eyeR * 1.2),
          c + Offset(eyeR * 1.1, sign * -eyeR * 0.5),
          Paint()..color = outline..strokeWidth = 2.5..strokeCap = StrokeCap.round,
        );
      }
    }

    canvas.restore();
  }
}
