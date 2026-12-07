import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../live_animations.dart';
import '../theme/board_theme.dart';

/// Full-screen weather: layered particles with depth (far ones small, slow
/// and faint; near ones big, fast and sharp), wind that gusts over time,
/// and per-world extras: lightning and fog for rain, heat shimmer and dust
/// for the desert, god-rays and plankton under water, light shafts and
/// fireflies in the jungle, drifting snow banks.
class AmbientLayer extends StatefulWidget {
  const AmbientLayer({super.key, required this.kind, this.intensity = 1.0, this.color});

  final ParticleKind kind;
  final double intensity;
  final Color? color;

  @override
  State<AmbientLayer> createState() => _AmbientLayerState();
}

class _AmbientLayerState extends State<AmbientLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  late List<AmbientParticle> _particles;
  final _rng = math.Random(7);

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 60));
    if (LiveAnimations.enabled) _ticker.repeat();
    _particles = _spawn();
  }

  @override
  void didUpdateWidget(AmbientLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind || oldWidget.intensity != widget.intensity) _particles = _spawn();
  }

  List<AmbientParticle> _spawn() {
    final count = switch (widget.kind) {
      ParticleKind.rain => 160,
      ParticleKind.snow => 120,
      ParticleKind.sand => 120,
      ParticleKind.bubbles => 70,
      ParticleKind.leaves => 36,
    };
    return AmbientParticle.spawn((count * widget.intensity).round(), _rng);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _ticker,
          builder: (_, _) => CustomPaint(
            painter: AmbientPainter(kind: widget.kind, particles: _particles, t: _ticker.value * 60, color: widget.color),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

/// One particle's fixed random properties. `depth` 0 = far, 1 = near.
class AmbientParticle {
  AmbientParticle(this.x, this.y, this.speed, this.size, this.phase, this.spin, this.hue, this.depth);

  final double x, y, speed, size, phase, spin, hue, depth;

  static List<AmbientParticle> spawn(int count, math.Random r) => List.generate(
        count,
        (_) => AmbientParticle(
          r.nextDouble(),
          r.nextDouble(),
          0.6 + r.nextDouble(),
          r.nextDouble(),
          r.nextDouble() * math.pi * 2,
          (r.nextDouble() - 0.5) * 2,
          r.nextDouble(),
          math.pow(r.nextDouble(), 1.6).toDouble(),
        ),
      );
}

/// Draws one frame. [t] is seconds (continuous), not a 0..1 loop, so slow
/// weather cycles (gusts, lightning) can live on their own periods.
class AmbientPainter extends CustomPainter {
  AmbientPainter({required this.kind, required this.particles, required this.t, this.color});

  final ParticleKind kind;
  final List<AmbientParticle> particles;
  final double t;
  final Color? color;

  /// Slow, irregular wind: sum of two sines, in [-1, 1].
  double get _wind => 0.6 * math.sin(t * 0.21) + 0.4 * math.sin(t * 0.57 + 1.3);

  /// Occasional gust envelope 0..1 (peaks roughly every 11 s).
  double get _gust {
    final phase = (t % 11) / 11;
    return phase < 0.25 ? math.sin(phase / 0.25 * math.pi) : 0.0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    switch (kind) {
      case ParticleKind.snow:
        _snow(canvas, size);
      case ParticleKind.sand:
        _sand(canvas, size);
      case ParticleKind.rain:
        _rain(canvas, size);
      case ParticleKind.bubbles:
        _bubbles(canvas, size);
      case ParticleKind.leaves:
        _leaves(canvas, size);
    }
  }

  // Vertical light shafts that slowly sway; used by jungle and water.
  void _shafts(Canvas c, Size s, Color col, {int count = 4, double alpha = 0.06}) {
    for (var i = 0; i < count; i++) {
      final x = s.width * (0.1 + i * 0.8 / count) + math.sin(t * 0.3 + i) * 30;
      final w = 50.0 + 30 * math.sin(t * 0.2 + i * 2);
      final a = alpha * (0.6 + 0.4 * math.sin(t * 0.5 + i));
      final path = Path()
        ..moveTo(x - w * 0.3, 0)
        ..lineTo(x + w * 0.3, 0)
        ..lineTo(x + w + 120, s.height)
        ..lineTo(x - w + 120, s.height)
        ..close();
      c.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [col.withValues(alpha: a), col.withValues(alpha: 0)]).createShader(Offset.zero & s),
      );
    }
  }

  // Soft drifting fog bands.
  void _fog(Canvas c, Size s, Color col, {double alpha = 0.08}) {
    for (var i = 0; i < 3; i++) {
      final y = s.height * (0.55 + i * 0.15) + math.sin(t * 0.15 + i) * 12;
      final x = ((t * (6 + i * 3) + i * 300) % (s.width + 600)) - 300;
      final rect = Rect.fromCenter(center: Offset(x, y), width: 520, height: 90 + i * 30);
      c.drawOval(rect, Paint()..color = col.withValues(alpha: alpha)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30));
    }
  }

  void _snow(Canvas c, Size s) {
    final base = color ?? Colors.white;
    final wind = _wind * 0.08 + _gust * 0.12;
    // Far layer: soft, slow, blurred.
    final soft = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    for (final p in particles) {
      final depth = p.depth;
      final fall = 0.35 + depth * 1.3;
      final y = ((p.y + t * 0.03 * fall * p.speed) % 1.1) - 0.05;
      final x = (p.x + t * 0.01 * wind * (0.5 + depth) + math.sin(t * 0.8 * p.speed + p.phase) * 0.012 * (0.4 + depth)) % 1.05;
      final r = 0.8 + depth * 4.2 + p.size * 1.5;
      final paint = depth < 0.4 ? soft : Paint();
      paint.color = base.withValues(alpha: 0.25 + 0.65 * depth);
      final center = Offset(x * s.width, y * s.height);
      c.drawCircle(center, r, paint);
      if (depth > 0.8 && p.size > 0.6) {
        // Big near flakes: six-point sparkle.
        for (var k = 0; k < 3; k++) {
          final a = k * math.pi / 3 + p.spin * t;
          c.drawLine(center + Offset(math.cos(a), math.sin(a)) * r * 1.6, center - Offset(math.cos(a), math.sin(a)) * r * 1.6, Paint()..color = base.withValues(alpha: 0.5)..strokeWidth = 1);
        }
      }
    }
    // Snow banks at the bottom edge.
    final bank = Path()..moveTo(0, s.height);
    for (var x = 0.0; x <= s.width; x += 40) {
      bank.lineTo(x, s.height - 18 - 10 * math.sin(x / 90 + 1) - 4 * math.sin(x / 23));
    }
    bank
      ..lineTo(s.width, s.height)
      ..close();
    c.drawPath(bank, Paint()..color = base.withValues(alpha: 0.22));
  }

  void _sand(Canvas c, Size s) {
    final base = color ?? const Color(0xFFFFD9A0);
    final wind = 0.6 + 0.4 * _wind + _gust * 1.2;
    // Sun glare top-right.
    c.drawCircle(Offset(s.width * 0.85, s.height * 0.08), 90, Paint()..color = const Color(0xFFFFE6B0).withValues(alpha: 0.12)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40));
    // Heat shimmer bands.
    for (var i = 0; i < 4; i++) {
      final y = s.height * (0.3 + i * 0.18) + math.sin(t * 1.7 + i) * 6;
      final rect = Rect.fromLTWH(0, y, s.width, 26);
      c.drawRect(rect, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [base.withValues(alpha: 0), base.withValues(alpha: 0.06 + 0.03 * math.sin(t * 3 + i)), base.withValues(alpha: 0)]).createShader(rect));
    }
    // Dust clouds drifting with the wind.
    for (var i = 0; i < 3; i++) {
      final x = ((t * (25 + i * 10) * wind + i * 400) % (s.width + 500)) - 250;
      final y = s.height * (0.65 + i * 0.1) + math.sin(t * 0.4 + i) * 10;
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 380, height: 70), Paint()..color = base.withValues(alpha: 0.07 + 0.05 * _gust)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26));
    }
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final p in particles) {
      final depth = p.depth;
      final x = ((p.x + t * 0.05 * wind * (0.3 + depth) * p.speed) % 1.2) - 0.1;
      final y = p.y + math.sin(t * 1.2 * p.speed + p.phase) * 0.015 * (0.5 + depth);
      final len = 3 + depth * 16 + p.size * 4;
      paint
        ..color = base.withValues(alpha: 0.12 + 0.5 * depth)
        ..strokeWidth = 0.8 + depth * 1.8;
      c.drawLine(Offset(x * s.width, y * s.height), Offset(x * s.width + len, y * s.height - len * 0.12), paint);
    }
  }

  void _rain(Canvas c, Size s) {
    final base = color ?? const Color(0xFFBFE8FF);
    final wind = 0.25 + 0.2 * _wind + 0.3 * _gust;
    // Lightning: a flash every ~9 s with a quick double pulse.
    final lt = t % 9.3;
    final flash = lt < 0.12 ? 1 - lt / 0.12 : (lt > 0.2 && lt < 0.28 ? 1 - (lt - 0.2) / 0.08 : 0.0);
    if (flash > 0) {
      c.drawRect(Offset.zero & s, Paint()..color = Colors.white.withValues(alpha: 0.18 * flash));
      final bolt = Path()..moveTo(s.width * 0.62, 0);
      var x = s.width * 0.62;
      var y = 0.0;
      final r = math.Random(((t ~/ 9.3)).toInt());
      while (y < s.height * 0.45) {
        x += (r.nextDouble() - 0.5) * 60;
        y += 25 + r.nextDouble() * 30;
        bolt.lineTo(x, y);
      }
      c.drawPath(bolt, Paint()..color = Colors.white.withValues(alpha: 0.9 * flash)..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1));
      c.drawPath(bolt, Paint()..color = base.withValues(alpha: 0.5 * flash)..style = PaintingStyle.stroke..strokeWidth = 8..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    }
    _fog(c, s, base, alpha: 0.05);
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final p in particles) {
      final depth = p.depth;
      final fall = 0.6 + depth * 1.6;
      final y = ((p.y + t * 0.22 * fall * p.speed) % 1.15) - 0.1;
      final x = (p.x - t * 0.03 * wind * (0.3 + depth)) % 1.0;
      final len = 6 + depth * 26;
      paint
        ..color = base.withValues(alpha: 0.08 + 0.35 * depth)
        ..strokeWidth = 0.7 + depth * 1.3;
      c.drawLine(Offset(x * s.width, y * s.height), Offset(x * s.width - len * wind, y * s.height + len), paint);
      if (y > 0.96 && depth > 0.5) {
        final k = (y - 0.96) / 0.19;
        c.drawOval(Rect.fromCenter(center: Offset(x * s.width, s.height - 6), width: 6 + 26 * k, height: 2 + 7 * k), Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = base.withValues(alpha: 0.4 * (1 - k)));
        if (k < 0.3) c.drawCircle(Offset(x * s.width, s.height - 8 - 14 * k), 1.2, Paint()..color = base.withValues(alpha: 0.6));
      }
    }
  }

  void _bubbles(Canvas c, Size s) {
    final base = color ?? const Color(0xFFBFF6FF);
    _shafts(c, s, Colors.white, count: 5, alpha: 0.07);
    // Caustic ripples near the top.
    for (var i = 0; i < 6; i++) {
      final y = s.height * 0.08 + i * 14 + math.sin(t * 1.5 + i) * 6;
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= s.width; x += 24) {
        path.lineTo(x, y + math.sin(x / 40 + t * 2 + i) * 4);
      }
      c.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.05)..style = PaintingStyle.stroke..strokeWidth = 2);
    }
    final current = _wind * 0.02;
    for (final p in particles) {
      final depth = p.depth;
      final rise = 0.25 + depth * 0.9;
      final y = 1.1 - ((p.y + t * 0.04 * rise * p.speed) % 1.2);
      final x = (p.x + t * current * (0.5 + depth) + math.sin(t * 1.3 * p.speed + p.phase) * 0.01 * (0.5 + depth)) % 1.0;
      if (p.hue < 0.35) {
        // Plankton specks.
        c.drawCircle(Offset(x * s.width, y * s.height), 0.8 + depth * 1.2, Paint()..color = base.withValues(alpha: 0.15 + 0.25 * depth));
        continue;
      }
      final r = 1.5 + depth * 7 + p.size * 2;
      final center = Offset(x * s.width, y * s.height);
      final wobble = 1 + 0.08 * math.sin(t * 6 + p.phase);
      c.drawOval(Rect.fromCenter(center: center, width: r * 2 * wobble, height: r * 2 / wobble), Paint()..color = base.withValues(alpha: 0.1 + 0.25 * depth)..style = PaintingStyle.stroke..strokeWidth = 1 + depth);
      c.drawCircle(center + Offset(-r * 0.35, -r * 0.35), r * 0.3, Paint()..color = Colors.white.withValues(alpha: 0.3 + 0.4 * depth));
    }
  }

  void _leaves(Canvas c, Size s) {
    const palette = [Color(0xFF7CB342), Color(0xFFC0CA33), Color(0xFF8BC34A), Color(0xFFFF8F00), Color(0xFFE65100)];
    _shafts(c, s, const Color(0xFFFFF6C2), count: 3, alpha: 0.08);
    final wind = _wind * 0.05 + _gust * 0.09;
    for (final p in particles) {
      final depth = p.depth;
      final y = ((p.y + t * 0.02 * (0.4 + depth) * p.speed) % 1.15) - 0.1;
      final x = (p.x + t * 0.012 * wind * (0.3 + depth) * 10 + math.sin(t * 0.7 * p.speed + p.phase) * 0.05 * (0.4 + depth)) % 1.05;
      final size = 3 + depth * 11 + p.size * 3;
      final col = (color ?? palette[(p.hue * palette.length).floor() % palette.length]).withValues(alpha: 0.25 + 0.55 * depth);
      c.save();
      c.translate(x * s.width, y * s.height);
      // Flutter: rotate and flip in 3D-ish by squashing width.
      c.rotate(t * 1.5 * p.spin + p.phase);
      final squash = 0.35 + 0.65 * math.sin(t * 2.2 * p.speed + p.phase).abs();
      c.scale(squash, 1);
      final leaf = Path()
        ..moveTo(0, -size)
        ..quadraticBezierTo(size * 0.9, -size * 0.2, 0, size)
        ..quadraticBezierTo(-size * 0.9, -size * 0.2, 0, -size)
        ..close();
      c.drawPath(leaf, Paint()..color = col);
      c.drawLine(Offset(0, -size * 0.8), Offset(0, size * 0.8), Paint()..color = col.withValues(alpha: 0.6)..strokeWidth = 1);
      c.restore();
    }
    // Fireflies: slow wander with a soft pulse.
    for (var i = 0; i < 14 && particles.isNotEmpty; i++) {
      final p = particles[i % particles.length];
      final glow = (math.sin(t * 2.5 + p.phase * 7) + 1) / 2;
      final pos = Offset((p.x + math.sin(t * 0.3 + i) * 0.04) * s.width, (p.hue * 0.8 + 0.1 + math.cos(t * 0.25 + i * 1.7) * 0.03) * s.height);
      c.drawCircle(pos, 7, Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.12 * glow)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      c.drawCircle(pos, 1.8, Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.95 * glow));
    }
  }

  @override
  bool shouldRepaint(AmbientPainter old) => old.t != t || old.kind != kind;
}
