import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/game_ui.dart';
import '../../../data/models/cheer_message.dart';
import '../../../providers/settings_providers.dart';

/// Round "💬" button that opens the cheer picker.
class CheerButton extends ConsumerWidget {
  const CheerButton({super.key, required this.onSend, this.enabled = true});

  final ValueChanged<String> onSend;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = context.accent;
    return Tooltip(
      message: 'Send a cheer',
      child: BouncyTap(
        onTap: enabled
            ? () {
                ref.read(audioServiceProvider).play(Sfx.click);
                showCheerPicker(context, onSend: onSend);
              }
            : null,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.12 : 0.8),
            border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.4),
          ),
          child: Icon(Icons.chat_bubble_rounded, color: accent, size: 24),
        ),
      ),
    );
  }
}

/// Bottom sheet with the player's ten cheers.
Future<void> showCheerPicker(BuildContext context, {required ValueChanged<String> onSend}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        final cheers = ref.watch(settingsProvider.select((s) => s.cheers));
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Gap.md),
            child: GlassCard(
              padding: const EdgeInsets.all(Gap.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.campaign_rounded, color: context.accent),
                      const SizedBox(width: Gap.sm),
                      Text('Send a cheer', style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                  const SizedBox(height: Gap.sm),
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    children: [
                      for (final c in cheers)
                        BouncyTap(
                          onTap: () {
                            Navigator.pop(context);
                            onSend(c);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: LinearGradient(colors: [context.boardTheme.accent.withValues(alpha: 0.9), context.boardTheme.accentDark]),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 3))],
                            ),
                            child: Text(c, style: TextStyle(fontWeight: FontWeight.w800, color: context.boardTheme.bgBottom)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Gap.sm),
                  Text('Edit these in Settings → Cheer messages', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Speech bubble that pops in for the latest cheer and fades out.
/// Place inside a [Stack]; it positions itself at the top.
class CheerBubble extends StatefulWidget {
  const CheerBubble({super.key, required this.cheer, this.duration = const Duration(seconds: 4)});

  final Cheer? cheer;
  final Duration duration;

  @override
  State<CheerBubble> createState() => _CheerBubbleState();
}

class _CheerBubbleState extends State<CheerBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Cheer? _shown;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    _show(widget.cheer);
  }

  @override
  void didUpdateWidget(CheerBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cheer?.id != oldWidget.cheer?.id) _show(widget.cheer);
  }

  void _show(Cheer? c) {
    if (c == null) return;
    _shown = c;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _shown;
    if (c == null) return const SizedBox.shrink();
    final color = AppColors.players[c.colorIndex % AppColors.players.length];
    return Positioned(
      left: Gap.lg,
      right: Gap.lg,
      top: 100,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final t = _c.value;
            if (!_c.isAnimating && t >= 1) return const SizedBox.shrink();
            final enter = Curves.elasticOut.transform((t / 0.2).clamp(0, 1));
            final exit = t > 0.8 ? Curves.easeIn.transform((t - 0.8) / 0.2) : 0.0;
            return Opacity(
              opacity: (1 - exit).clamp(0, 1),
              child: Transform.scale(scale: 0.7 + 0.3 * enter, child: child),
            );
          },
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.sm, Gap.lg, Gap.sm),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: color, width: 3),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                    alignment: Alignment.center,
                    child: Text(c.avatar, style: const TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: Gap.md),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.playerName, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 12)),
                        Text(c.text, style: const TextStyle(color: Color(0xFF1B1B1B), fontWeight: FontWeight.w800, fontSize: 17)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
