import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/live_animations.dart';
import '../../core/responsive.dart';
import '../../core/services/audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/board_theme.dart';
import '../../core/widgets/game_ui.dart';
import '../../core/widgets/themed_background.dart';
import '../../providers/app_providers.dart';
import '../../providers/game_providers.dart';
import '../../providers/settings_providers.dart';
import '../game/components/player_token.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../multiplayer/online_lobby_screen.dart';
import '../../data/models/rewards.dart';
import '../profile/profile_screen.dart';
import '../rewards/daily_rewards_screen.dart';
import '../settings/settings_screen.dart';
import 'game_setup_screen.dart';
import 'rules_dialog.dart';

/// Landing screen: animated hero, theme switcher and the game modes.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static void _tap(WidgetRef ref) {
    final audio = ref.read(audioServiceProvider);
    audio.play(Sfx.click);
    audio.startMusic();
  }

  void _open(BuildContext context, WidgetRef ref, GameMode mode) {
    _tap(ref);
    ref.read(gameSetupProvider.notifier).setMode(mode, playerCount: 2);
    Navigator.of(context)
        .push(AppRoute(builder: (_) => const GameSetupScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final board = context.boardTheme;
    final profile = ref.watch(profileProvider).value;
    final l10n = context.l10n;
    final rewardReady = profile != null && Rewards.canClaim(profile.lastDailyClaim, DateTime.now());
    ref.listen(settingsProvider.select((s) => s.loaded), (_, loaded) {
      if (loaded) ref.read(audioServiceProvider).startMusic();
    });
    if (ref.read(settingsProvider).loaded) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(audioServiceProvider).startMusic(),
      );
    }

    return Scaffold(
      body: ThemedBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 64, 16, 16),
                  child: ResponsiveCenter(
                    maxWidth: 440,
                    wideMaxWidth: 820,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _Hero(),
                        const SizedBox(height: 8),
                        const OutlinedTitle('SNAKES & LADDERS', fontSize: 36),
                        Text(
                          l10n.editionOf(board.localizedName(l10n)),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: board.secondary,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const ThemeSwitcher(),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, c) {
                            final twoCols = c.maxWidth >= 640;
                            final w = twoCols
                                ? (c.maxWidth - 12) / 2
                                : c.maxWidth;
                            return Wrap(
                              spacing: 12,
                              children: [
                                for (final b in [
                                  _ModeButton(
                                    icon: Icons.smart_toy_rounded,
                                    title: l10n.playVsComputer,
                                    subtitle: l10n.playVsComputerSub,
                                    onTap: () => _open(
                                      context,
                                      ref,
                                      GameMode.vsComputer,
                                    ),
                                  ),
                                  _ModeButton(
                                    icon: Icons.groups_rounded,
                                    title: l10n.localMultiplayer,
                                    subtitle: l10n.localMultiplayerSub,
                                    onTap: () => _open(
                                      context,
                                      ref,
                                      GameMode.localMultiplayer,
                                    ),
                                  ),
                                  _ModeButton(
                                    icon: Icons.public_rounded,
                                    title: l10n.playOnline,
                                    subtitle: l10n.playOnlineSub,
                                    onTap: () {
                                      _tap(ref);
                                      Navigator.of(context).push(
                                        AppRoute(
                                          builder: (_) =>
                                              const OnlineLobbyScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                  _ModeButton(
                                    icon: Icons.school_rounded,
                                    title: l10n.practice,
                                    subtitle: l10n.practiceSub,
                                    onTap: () =>
                                        _open(context, ref, GameMode.practice),
                                  ),
                                ])
                                  SizedBox(width: w, child: b),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () => showRulesDialog(context),
                          icon: Icon(
                            Icons.help_outline_rounded,
                            color: context.accent,
                          ),
                          label: Text(
                            l10n.howToPlay,
                            style: TextStyle(color: context.accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                top: 8,
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _ProfileChip(
                          avatar: profile?.avatar ?? '🙂',
                          name: profile?.displayName ?? l10n.guest,
                          rating: profile?.stats.rating,
                          coins: profile?.coins ?? 0,
                          onTap: () => Navigator.of(context).push(
                            AppRoute(builder: (_) => const ProfileScreen()),
                          ),
                        ),
                      ),
                    ),
                    _RoundIcon(
                      key: const ValueKey('home-rewards'),
                      tooltip: l10n.dailyRewards,
                      icon: Icons.card_giftcard_rounded,
                      badge: rewardReady,
                      onTap: () {
                        _tap(ref);
                        Navigator.of(context).push(
                          AppRoute(builder: (_) => const DailyRewardsScreen()),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _RoundIcon(
                      tooltip: l10n.settings,
                      icon: Icons.settings_rounded,
                      onTap: () {
                        _tap(ref);
                        Navigator.of(context).push(
                          AppRoute(builder: (_) => const SettingsScreen()),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _RoundIcon(
                      tooltip: l10n.leaderboard,
                      icon: Icons.emoji_events_rounded,
                      onTap: () => Navigator.of(context).push(
                        AppRoute(builder: (_) => const LeaderboardScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated hero: the four explorers walking in place on a glowing disc.
class _Hero extends StatefulWidget {
  const _Hero();

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    if (LiveAnimations.enabled) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final board = context.boardTheme;
    return SizedBox(
      height: 170,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      context.accent.withValues(alpha: 0.35),
                      context.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              Transform.scale(
                scale: 1 + 0.02 * math.sin(t * 2 * math.pi),
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        board.secondary.withValues(alpha: 0.9),
                        board.surface,
                      ],
                    ),
                    border: Border.all(color: context.accent, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: context.accent.withValues(alpha: 0.45),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                ),
              ),
              for (var i = 0; i < 4; i++)
                Transform.translate(
                  offset: Offset(
                    -66.0 + i * 44 + math.sin((t + i * 0.25) * 2 * math.pi) * 3,
                    18 + (i.isEven ? 6 : -4),
                  ),
                  child: PlayerToken(
                    size: 46,
                    colorIndex: i,
                    avatar: const ['🦁', '🐸', '🦊', '🐼'][i],
                    pose: TokenPose.walking,
                  ),
                ),
              Positioned(
                top: 8,
                child: Text(board.emoji, style: const TextStyle(fontSize: 34)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Horizontal row of theme tiles; tapping switches the whole app's look.
class ThemeSwitcher extends ConsumerWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(settingsProvider.select((s) => s.boardThemeId));
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: BoardTheme.all.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final t = BoardTheme.all[i];
          final selected = t.id == current;
          return Semantics(
            button: true,
            selected: selected,
            label: '${t.name} theme',
            child: GestureDetector(
              onTap: () {
                ref.read(audioServiceProvider).play(Sfx.click);
                ref.read(settingsProvider.notifier).setBoardTheme(t.id);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 76,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [t.bgTop, t.bgBottom],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: selected ? t.accent : Colors.white24,
                    width: selected ? 3 : 1,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: t.accent.withValues(alpha: 0.6),
                            blurRadius: 16,
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(t.emoji, style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 2),
                    Text(
                      t.name,
                      style: TextStyle(
                        color: t.accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.badge = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  /// Shows a small pulsing dot (e.g. a reward is waiting).
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.08),
        shape: CircleBorder(
          side: BorderSide(color: context.accent.withValues(alpha: 0.6)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: context.accent, size: 26),
                if (badge)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFF5252),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({
    required this.avatar,
    required this.name,
    required this.rating,
    required this.onTap,
    this.coins = 0,
  });

  final String avatar;
  final String name;
  final int? rating;
  final int coins;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final board = context.boardTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: context.accent.withValues(alpha: 0.6)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: board.secondary,
                ),
                alignment: Alignment.center,
                child: Text(avatar, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge,
                    ),
                    if (rating != null)
                      Text(
                        '$rating pts · 🪙 $coins',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatefulWidget {
  const _ModeButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_ModeButton> createState() => _ModeButtonState();
}

class _ModeButtonState extends State<_ModeButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final board = context.boardTheme;
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        board.surface.withValues(alpha: 0.95),
                        board.bgBottom.withValues(alpha: 0.9),
                      ]
                    : [Colors.white, board.bgBottomLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: context.accent.withValues(alpha: 0.7),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: context.accent.withValues(alpha: 0.12),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [context.accent, board.accentDark],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.accent.withValues(alpha: 0.5),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Icon(widget.icon, color: board.bgBottom, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 20,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: context.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
