import 'package:material_ui/material_ui.dart';

import '../../../core/spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/game_ui.dart';
import '../models/game_state.dart';

/// Overlay shown while two tokens duel: both avatars, their dice, and the
/// verdict. Place inside a [Stack].
class DuelBanner extends StatelessWidget {
  const DuelBanner({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final duel = state.duel;
    if (duel == null || state.phase != GamePhase.dueling) return const SizedBox.shrink();
    final a = state.players[duel.attackerIndex];
    final d = state.players[duel.defenderIndex];
    final ca = AppColors.players[a.colorIndex % AppColors.players.length];
    final cd = AppColors.players[d.colorIndex % AppColors.players.length];
    final verdict = duel.isDecided
        ? '${state.players[duel.loserIndex == duel.attackerIndex ? duel.defenderIndex : duel.attackerIndex].name} wins! ${state.players[duel.loserIndex!].name} goes back to start'
        : duel.attackerRoll == null
            ? 'Same cell — duel!'
            : duel.isTie
                ? 'Tie! Roll again…'
                : '';
    return Positioned(
      left: Gap.lg,
      right: Gap.lg,
      top: 90,
      child: IgnorePointer(
        child: Center(
          child: TweenAnimationBuilder<double>(
            key: ValueKey('${duel.round}-${duel.attackerRoll}-${duel.loserIndex}'),
            tween: Tween(begin: 0.7, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: GlassCard(
              glow: true,
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Fighter(name: a.name, avatar: a.avatar, color: ca, roll: duel.attackerRoll, lost: duel.loserIndex == duel.attackerIndex),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: Gap.md),
                        child: Text('⚔️', style: TextStyle(fontSize: 30)),
                      ),
                      _Fighter(name: d.name, avatar: d.avatar, color: cd, roll: duel.defenderRoll, lost: duel.loserIndex == duel.defenderIndex),
                    ],
                  ),
                  if (verdict.isNotEmpty) ...[
                    const SizedBox(height: Gap.sm),
                    Text(verdict, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Fighter extends StatelessWidget {
  const _Fighter({required this.name, required this.avatar, required this.color, required this.roll, required this.lost});

  final String name;
  final String avatar;
  final Color color;
  final int? roll;
  final bool lost;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: lost ? 0.5 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color, border: Border.all(color: Colors.white, width: 2)),
            alignment: Alignment.center,
            child: Text(avatar, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(height: Gap.xs),
          Text(name, style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 12)),
          const SizedBox(height: Gap.xs),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF9E9E9E)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2))],
            ),
            child: roll == null
                ? const Center(child: Text('?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Color(0xFF1B1B1B))))
                : CustomPaint(painter: _Pips(roll!)),
          ),
        ],
      ),
    );
  }
}

class _Pips extends CustomPainter {
  const _Pips(this.face);
  final int face;

  static const Map<int, List<Offset>> pips = {
    1: [Offset(0.5, 0.5)],
    2: [Offset(0.25, 0.25), Offset(0.75, 0.75)],
    3: [Offset(0.25, 0.25), Offset(0.5, 0.5), Offset(0.75, 0.75)],
    4: [Offset(0.25, 0.25), Offset(0.75, 0.25), Offset(0.25, 0.75), Offset(0.75, 0.75)],
    5: [Offset(0.25, 0.25), Offset(0.75, 0.25), Offset(0.5, 0.5), Offset(0.25, 0.75), Offset(0.75, 0.75)],
    6: [Offset(0.25, 0.22), Offset(0.75, 0.22), Offset(0.25, 0.5), Offset(0.75, 0.5), Offset(0.25, 0.78), Offset(0.75, 0.78)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 0.09;
    for (final p in pips[face.clamp(1, 6)]!) {
      canvas.drawCircle(Offset(p.dx * size.width, p.dy * size.height), r, Paint()..color = const Color(0xFF1B1B1B));
    }
  }

  @override
  bool shouldRepaint(_Pips old) => old.face != face;
}
