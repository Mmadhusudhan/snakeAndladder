import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/live_animations.dart';
import '../../../core/theme/app_colors.dart';

/// What the character is doing; drives the animation.
enum TokenPose { idle, walking, climbing, sliding, cheering, dizzy, waiting }

/// A little explorer character: head with a hat, body in the player's
/// colour, swinging arms and legs. Walks when moving, climbs ladders hand
/// over hand, flails while sliding down a snake, cheers when winning.
///
/// Keeps the old name so every caller (and test) still works.
class PlayerToken extends StatefulWidget {
  const PlayerToken({
    super.key,
    required this.size,
    required this.colorIndex,
    required this.avatar,
    this.isCurrent = false,
    this.pose = TokenPose.idle,
    this.facingLeft = false,
  });

  final double size;
  final int colorIndex;
  final String avatar;
  final bool isCurrent;
  final TokenPose pose;
  final bool facingLeft;

  @override
  State<PlayerToken> createState() => _PlayerTokenState();
}

class _PlayerTokenState extends State<PlayerToken> with SingleTickerProviderStateMixin {
  late final AnimationController _cycle;

  @override
  void initState() {
    super.initState();
    _cycle = AnimationController(vsync: this, duration: _durationFor(widget.pose));
    if (LiveAnimations.enabled) _cycle.repeat();
  }

  static Duration _durationFor(TokenPose p) => switch (p) {
        TokenPose.walking => const Duration(milliseconds: 420),
        TokenPose.climbing => const Duration(milliseconds: 520),
        TokenPose.sliding => const Duration(milliseconds: 300),
        TokenPose.cheering => const Duration(milliseconds: 700),
        TokenPose.dizzy => const Duration(milliseconds: 900),
        TokenPose.idle || TokenPose.waiting => const Duration(milliseconds: 1800),
      };

  @override
  void didUpdateWidget(PlayerToken oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pose != widget.pose && LiveAnimations.enabled) {
      _cycle
        ..duration = _durationFor(widget.pose)
        ..repeat();
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.players[widget.colorIndex % AppColors.players.length];
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s * 1.25,
      child: AnimatedBuilder(
        animation: _cycle,
        builder: (_, _) => CustomPaint(
          painter: CharacterPainter(
            color: color,
            avatar: widget.avatar,
            pose: widget.pose,
            phase: _cycle.value,
            facingLeft: widget.facingLeft,
            highlight: widget.isCurrent,
          ),
        ),
      ),
    );
  }
}

/// Draws the character. Public for tests and the result screen.
class CharacterPainter extends CustomPainter {
  CharacterPainter({
    required this.color,
    required this.avatar,
    required this.pose,
    required this.phase,
    this.facingLeft = false,
    this.highlight = false,
  });

  final Color color;
  final String avatar;
  final TokenPose pose;

  /// 0..1 looping animation value.
  final double phase;
  final bool facingLeft;
  final bool highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = w / 100; // design unit: character drawn in a 100x125 box
    final t = phase;
    final wave = math.sin(t * 2 * math.pi);

    // Pose-specific body transforms.
    double bob = 0, lean = 0, legL = 0, legR = 0, armL = 0, armR = 0, headTilt = 0;
    switch (pose) {
      case TokenPose.idle:
      case TokenPose.waiting:
        bob = wave * 1.5 * u;
        armL = 0.15 + wave * 0.05;
        armR = -0.15 - wave * 0.05;
      case TokenPose.walking:
        bob = wave.abs() * 3 * u;
        lean = 0.12;
        legL = wave * 0.7;
        legR = -wave * 0.7;
        armL = -wave * 0.9;
        armR = wave * 0.9;
      case TokenPose.climbing:
        bob = 0;
        legL = 0.5 + wave * 0.45;
        legR = 0.5 - wave * 0.45;
        armL = -2.6 - wave * 0.4;
        armR = -2.6 + wave * 0.4;
      case TokenPose.sliding:
        lean = -0.35;
        armL = -2.4 + wave * 0.5;
        armR = -2.4 - wave * 0.5;
        legL = 0.4 + wave * 0.3;
        legR = 0.4 - wave * 0.3;
        headTilt = wave * 0.2;
      case TokenPose.cheering:
        bob = (wave > 0 ? wave : 0) * 6 * u;
        armL = -2.7 + math.sin(t * 4 * math.pi) * 0.3;
        armR = -2.7 - math.sin(t * 4 * math.pi) * 0.3;
        legL = -0.1;
        legR = 0.1;
      case TokenPose.dizzy:
        headTilt = wave * 0.45;
        lean = math.sin(t * 2 * math.pi + 1) * 0.15;
        armL = 0.6;
        armR = -0.6;
    }

    canvas.save();
    canvas.translate(w / 2, h);
    if (facingLeft) canvas.scale(-1, 1);
    canvas.translate(0, -bob);
    canvas.rotate(lean);

    final outline = Color.lerp(color, Colors.black, 0.45)!;
    final skin = const Color(0xFFFFD2A8);
    final dark = Color.lerp(color, Colors.black, 0.25)!;
    final light = Color.lerp(color, Colors.white, 0.35)!;

    // Shadow on the ground.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, 2 * u), width: 46 * u, height: 10 * u),
      Paint()..color = Colors.black.withValues(alpha: 0.28)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    if (highlight) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, 2 * u), width: 62 * u, height: 16 * u),
        Paint()..color = AppColors.gold.withValues(alpha: 0.55)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    final hip = Offset(0, -34 * u);
    final shoulder = Offset(0, -66 * u);

    // Legs (drawn first so the body overlaps them).
    void leg(double angle, double sideSign) {
      final paint = Paint()
        ..color = dark
        ..strokeWidth = 11 * u
        ..strokeCap = StrokeCap.round;
      final start = hip + Offset(sideSign * 7 * u, 0);
      final knee = start + Offset(math.sin(angle) * 16 * u, math.cos(angle) * 16 * u);
      final foot = knee + Offset(math.sin(angle * 0.5) * 12 * u, 16 * u);
      canvas.drawLine(start, knee, paint..color = outline..strokeWidth = 13 * u);
      canvas.drawLine(knee, foot, paint);
      canvas.drawLine(start, knee, paint..color = dark..strokeWidth = 10 * u);
      canvas.drawLine(knee, foot, paint);
      // Shoe.
      canvas.drawOval(Rect.fromCenter(center: foot + Offset(3 * u, 2 * u), width: 16 * u, height: 9 * u), Paint()..color = outline);
    }

    leg(legR, 1);
    leg(legL, -1);

    // Body.
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, -50 * u), width: 38 * u, height: 40 * u),
      Radius.circular(14 * u),
    );
    canvas.drawRRect(body.inflate(2 * u), Paint()..color = outline);
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(colors: [light, color, dark], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(body.outerRect),
    );
    // Backpack strap + badge with the avatar emoji.
    canvas.drawLine(Offset(-12 * u, -68 * u), Offset(-4 * u, -34 * u), Paint()..color = outline..strokeWidth = 4 * u);

    // Arms.
    void arm(double angle, double sideSign) {
      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 9 * u;
      final start = shoulder + Offset(sideSign * 16 * u, 0);
      final a = angle + sideSign * 0.25;
      final elbow = start + Offset(math.sin(a) * 14 * u * sideSign, math.cos(a) * 14 * u);
      final hand = elbow + Offset(math.sin(a + 0.3) * 13 * u * sideSign, math.cos(a + 0.3) * 13 * u);
      canvas.drawLine(start, elbow, paint..color = outline..strokeWidth = 11 * u);
      canvas.drawLine(elbow, hand, paint);
      canvas.drawLine(start, elbow, paint..color = color..strokeWidth = 8 * u);
      canvas.drawLine(elbow, hand, paint);
      canvas.drawCircle(hand, 5.5 * u, Paint()..color = outline);
      canvas.drawCircle(hand, 4.5 * u, Paint()..color = skin);
    }

    arm(armR, 1);
    arm(armL, -1);

    // Head.
    canvas.save();
    canvas.translate(0, -82 * u);
    canvas.rotate(headTilt);
    canvas.drawCircle(Offset.zero, 17 * u, Paint()..color = outline);
    canvas.drawCircle(Offset.zero, 15.5 * u, Paint()..color = skin);
    // Eyes.
    final eyeY = -2 * u;
    for (final sx in [-5.5, 5.5]) {
      canvas.drawCircle(Offset(sx * u + 2 * u, eyeY), 2.6 * u, Paint()..color = const Color(0xFF1B1B1B));
      canvas.drawCircle(Offset(sx * u + 3 * u, eyeY - 1 * u), 0.9 * u, Paint()..color = Colors.white);
    }
    // Mouth.
    final mouth = Path();
    if (pose == TokenPose.dizzy || pose == TokenPose.sliding) {
      mouth.addOval(Rect.fromCenter(center: Offset(2 * u, 6 * u), width: 6 * u, height: 7 * u));
      canvas.drawPath(mouth, Paint()..color = const Color(0xFF7A1F2B));
    } else {
      mouth.moveTo(-3 * u, 5 * u);
      mouth.quadraticBezierTo(2 * u, (pose == TokenPose.cheering ? 11 : 8) * u, 7 * u, 5 * u);
      canvas.drawPath(mouth, Paint()..color = const Color(0xFF7A1F2B)..style = PaintingStyle.stroke..strokeWidth = 2 * u..strokeCap = StrokeCap.round);
    }
    // Explorer hat in the player's colour.
    final hat = Path()
      ..moveTo(-22 * u, -8 * u)
      ..lineTo(22 * u, -8 * u)
      ..lineTo(18 * u, -12 * u)
      ..lineTo(12 * u, -26 * u)
      ..lineTo(-12 * u, -26 * u)
      ..lineTo(-18 * u, -12 * u)
      ..close();
    canvas.drawPath(hat, Paint()..color = outline..style = PaintingStyle.stroke..strokeWidth = 2.5 * u..strokeJoin = StrokeJoin.round);
    canvas.drawPath(hat, Paint()..color = color);
    canvas.drawRect(Rect.fromLTWH(-13 * u, -16 * u, 26 * u, 4 * u), Paint()..color = dark);
    if (pose == TokenPose.dizzy) {
      // Stars circling the head.
      for (var i = 0; i < 3; i++) {
        final a = phase * 2 * math.pi + i * 2.1;
        final p = Offset(math.cos(a) * 20 * u, -28 * u + math.sin(a) * 6 * u);
        _star(canvas, p, 3.5 * u, const Color(0xFFFFE066));
      }
    }
    canvas.restore();

    // Avatar badge on the chest (an emoji identifies the player).
    final tp = TextPainter(
      text: TextSpan(text: avatar, style: TextStyle(fontSize: 16 * u)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    if (facingLeft) canvas.scale(-1, 1); // keep the emoji readable
    canvas.drawCircle(Offset(0, -50 * u), 11 * u, Paint()..color = Colors.white.withValues(alpha: 0.9));
    tp.paint(canvas, Offset(-tp.width / 2, -50 * u - tp.height / 2));
    canvas.restore();

    canvas.restore();
  }

  void _star(Canvas c, Offset center, double r, Color color) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = center + Offset(math.cos(a) * rr, math.sin(a) * rr);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    c.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(CharacterPainter old) =>
      old.phase != phase || old.pose != pose || old.color != color || old.facingLeft != facingLeft || old.highlight != highlight || old.avatar != avatar;
}
