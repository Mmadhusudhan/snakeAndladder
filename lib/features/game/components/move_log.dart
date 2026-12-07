import 'package:material_ui/material_ui.dart';

import '../../../core/spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../models/game_state.dart';

/// The last few things that happened, newest first, as compact chips.
/// Fills the space between the board and the controls on tall phones.
class MoveLog extends StatelessWidget {
  const MoveLog({super.key, required this.state, this.max = 4, this.axis = Axis.vertical});

  final GameState state;
  final int max;
  final Axis axis;

  static IconData iconFor(GameEventType t) => switch (t) {
        GameEventType.rolled => Icons.casino_rounded,
        GameEventType.moved => Icons.directions_walk_rounded,
        GameEventType.blocked => Icons.block_rounded,
        GameEventType.snake => Icons.warning_amber_rounded,
        GameEventType.ladder => Icons.stairs_rounded,
        GameEventType.landed => Icons.flag_rounded,
        GameEventType.extraTurn => Icons.replay_rounded,
        GameEventType.forfeit => Icons.do_not_disturb_on_rounded,
        GameEventType.timeout => Icons.timer_off_rounded,
        GameEventType.duelRoll => Icons.sports_kabaddi_rounded,
        GameEventType.duel => Icons.military_tech_rounded,
        GameEventType.mystery => Icons.auto_awesome_rounded,
        GameEventType.shieldUsed => Icons.shield_rounded,
        GameEventType.frozenSkip => Icons.ac_unit_rounded,
        GameEventType.won => Icons.emoji_events_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = state.events.reversed.where((e) => e.type != GameEventType.rolled).take(max).toList();
    if (events.isEmpty) {
      return Center(
        child: Text('Roll to start the race!', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
      );
    }
    final chips = [
      for (final (i, e) in events.indexed)
        AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: 1 - i * 0.18,
          child: _Chip(event: e, color: AppColors.players[state.players[e.playerIndex].colorIndex % AppColors.players.length]),
        ),
    ];
    if (axis == Axis.horizontal) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
        child: Row(children: [for (final c in chips) Padding(padding: const EdgeInsets.only(right: Gap.sm), child: c)]),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.xs),
      children: [for (final c in chips) Padding(padding: const EdgeInsets.only(bottom: Gap.xs), child: c)],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.event, required this.color});

  final GameEvent event;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: Gap.sm),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.white).withValues(alpha: isDark ? 0.08 : 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(MoveLog.iconFor(event.type), size: 16, color: event.type == GameEventType.snake ? AppColors.sunset : context.accent),
          const SizedBox(width: Gap.sm),
          Flexible(
            child: Text(
              event.message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
