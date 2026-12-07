import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../live_animations.dart';
import '../theme/board_theme.dart';

/// Full-screen ambient animation: falling snow, blowing sand, rain with
/// splashes, rising bubbles with caustic light, or drifting leaves with
/// fireflies. One ticker, plain shapes, its own repaint boundary.
class AmbientLayer extends StatefulWidget {
  const AmbientLayer({super.key, required this.kind, this.intensity = 1.0, this.color});

  final ParticleKind kind;
  final double intensity;

  /// Tint for the particles; defaults per kind.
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
    _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 20));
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
      ParticleKind.rain => 140,
      ParticleKind.snow => 90,
      ParticleKind.sand => 110,
      ParticleKind.bubbles => 60,
      ParticleKind.leaves => 28,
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
            painter: AmbientPainter(kind: widget.kind, particles: _particles, t: _ticker.value, color: widget.color),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

/// One particle's fixed random properties (position is derived from time).
class AmbientParticle {
  AmbientParticle(this.x, this.y, this.speed, this.size, this.phase, this.spin, this.hue);

  final double x, y, speed, size, phase, spin, hue;

  static List<AmbientParticle> spawn(int count, math.Random r) => List.generate(
        count,
        (_) => AmbientParticle(
          r.nextDouble(),
          r.nextDouble(),
          0.5 + r.nextDouble(),
          r.nextDouble(),
          r.nextDouble() * math.pi * 2,
          (r.nextDouble() - 0.5) * 2,
          r.nextDouble(),
        ),
      );
}

/// Draws one frame of the ambient effect.
class AmbientPainter extends CustomPainter {
  AmbientPainter({required this.kind, required this.particles, required this.t, this.color});

  final ParticleKind kind;
  final List<AmbientParticle> particles;
  final double t;
  final Color? color;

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

  void _snow(Canvas c, Size s) {
    final base = color ?? Colors.white;
    final paint = Paint();
    for (final p in particles) {
      final y = ((p.y + t * p.speed * 1.6) % 1.1) - 0.05;
      final x = p.x + math.sin(t * 8 * math.pi * p.speed + p.phase) * 0.02;
      final r = 1.5 + p.size * 3.5;
      final center = Offset(x * s.width, y * s.height);
      paint.color = base.withValues(alpha: 0.35 + 0.55 * p.size);
      c.drawCircle(center, r, paint);
      if (p.size > 0.7) c.drawCircle(center, r * 2.2, Paint()..color = Colors.white.withValues(alpha: 0.08));
    }
  }

  void _sand(Canvas c, Size s) {
    final base = color ?? const Color(0xFFFFD9A0);
    for (var i = 0; i < 3; i++) {
      final y = s.height * (0.25 + i * 0.25) + math.sin(t * 2 * math.pi + i) * 10;
      final rect = Rect.fromLTWH(0, y, s.width, 40);
      c.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: [base.withValues(alpha: 0), base.withValues(alpha: 0.05), base.withValues(alpha: 0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(rect),
      );
    }
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final p in particles) {
      final x = ((p.x + t * p.speed * 2.4) % 1.2) - 0.1;
      final y = p.y + math.sin(t * 6 * math.pi * p.speed + p.phase) * 0.03;
      final len = 4 + p.size * 14;
      paint
        ..color = base.withValues(alpha: 0.15 + 0.45 * p.size)
        ..strokeWidth = 1 + p.size * 1.5;
      c.drawLine(Offset(x * s.width, y * s.height), Offset(x * s.width + len, y * s.height - len * 0.15), paint);
    }
  }

  void _rain(Canvas c, Size s) {
    final base = color ?? const Color(0xFFBFE8FF);
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final p in particles) {
      final y = ((p.y + t * p.speed * 7) % 1.15) - 0.1;
      final x = (p.x - t * p.speed * 0.6) % 1.0;
      final len = 10 + p.size * 18;
      paint
        ..color = base.withValues(alpha: 0.12 + 0.3 * p.size)
        ..strokeWidth = 1 + p.size;
      c.drawLine(Offset(x * s.width, y * s.height), Offset(x * s.width - len * 0.18, y * s.height + len), paint);
      if (y > 0.96) {
        final k = (y - 0.96) / 0.19;
        c.drawOval(
          Rect.fromCenter(center: Offset(x * s.width, s.height - 6), width: 6 + 24 * k, height: 2 + 6 * k),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = base.withValues(alpha: 0.35 * (1 - k)),
        );
      }
    }
  }

  void _bubbles(Canvas c, Size s) {
    final base = color ?? const Color(0xFFBFF6FF);
    for (var i = 0; i < 5; i++) {
      final off = ((t * 0.6 + i * 0.2) % 1.0) * (s.width + s.height);
      final path = Path()
        ..moveTo(off - s.height, 0)
        ..lineTo(off - s.height + 60, 0)
        ..lineTo(off + 60, s.height)
        ..lineTo(off, s.height)
        ..close();
      c.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.035 + 0.02 * math.sin(t * 2 * math.pi + i)));
    }
    for (final p in particles) {
      final y = 1.1 - ((p.y + t * p.speed * 1.2) % 1.2);
      final x = p.x + math.sin(t * 6 * math.pi * p.speed + p.phase) * 0.015;
      final r = 2 + p.size * 7;
      final center = Offset(x * s.width, y * s.height);
      c.drawCircle(
        center,
        r,
        Paint()
          ..color = base.withValues(alpha: 0.12 + 0.2 * p.size)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      c.drawCircle(center + Offset(-r * 0.35, -r * 0.35), r * 0.3, Paint()..color = Colors.white.withValues(alpha: 0.5));
    }
  }

  void _leaves(Canvas c, Size s) {
    const palette = [Color(0xFF7CB342), Color(0xFFC0CA33), Color(0xFF8BC34A), Color(0xFFFF8F00)];
    for (final p in particles) {
      final y = ((p.y + t * p.speed * 0.9) % 1.15) - 0.1;
      final x = p.x + math.sin(t * 4 * math.pi * p.speed + p.phase) * 0.06;
      final size = 6 + p.size * 10;
      final col = (color ?? palette[(p.hue * palette.length).floor() % palette.length]).withValues(alpha: 0.35 + 0.4 * p.size);
      c.save();
      c.translate(x * s.width, y * s.height);
      c.rotate(t * 10 * p.spin + p.phase);
      final leaf = Path()
        ..moveTo(0, -size)
        ..quadraticBezierTo(size * 0.9, -size * 0.2, 0, size)
        ..quadraticBezierTo(-size * 0.9, -size * 0.2, 0, -size)
        ..close();
      c.drawPath(leaf, Paint()..color = col);
      c.drawLine(Offset(0, -size * 0.8), Offset(0, size * 0.8), Paint()..color = col.withValues(alpha: 0.6)..strokeWidth = 1);
      c.restore();
    }
    for (var i = 0; i < 12 && particles.isNotEmpty; i++) {
      final p = particles[i % particles.length];
      final glow = (math.sin(t * 2 * math.pi * 3 + p.phase * 7) + 1) / 2;
      final pos = Offset((p.x + math.sin(t * 2 * math.pi + i) * 0.03) * s.width, (p.hue * 0.8 + 0.1) * s.height);
      c.drawCircle(pos, 6, Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.12 * glow));
      c.drawCircle(pos, 1.8, Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.9 * glow));
    }
  }

  @override
  bool shouldRepaint(AmbientPainter old) => old.t != t || old.kind != kind;
}
