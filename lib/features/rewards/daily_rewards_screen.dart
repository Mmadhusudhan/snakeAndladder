import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/responsive.dart';
import '../../core/services/audio_service.dart';
import '../../core/spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_ui.dart';
import '../../core/widgets/themed_background.dart';
import '../../data/models/rewards.dart';
import '../../providers/app_providers.dart';
import '../../providers/settings_providers.dart';

/// Seven-day coin ladder: claim once per day, streak resets if you miss one.
class DailyRewardsScreen extends ConsumerStatefulWidget {
  const DailyRewardsScreen({super.key});

  @override
  ConsumerState<DailyRewardsScreen> createState() => _DailyRewardsScreenState();
}

class _DailyRewardsScreenState extends ConsumerState<DailyRewardsScreen> {
  bool _busy = false;

  Future<void> _claim() async {
    final profile = ref.read(profileProvider).value;
    if (profile == null || _busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    final earned = await ref.read(profileRepositoryProvider).claimDailyReward(profile.uid);
    if (!mounted) return;
    setState(() => _busy = false);
    if (earned == null) return;
    ref.read(audioServiceProvider).play(Sfx.win);
    final day = ref.read(profileProvider).value?.dailyStreak ?? 1;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.rewardClaimed(earned, day))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final now = DateTime.now();
    final canClaim = profile != null && Rewards.canClaim(profile.lastDailyClaim, now);
    final nextDay = profile == null ? 1 : Rewards.nextStreakDay(profile.lastDailyClaim, profile.dailyStreak, now);
    final claimedToday = profile != null && !canClaim;
    // Which days are lit: every day up to the current streak when the streak
    // is alive; only the upcoming day otherwise.
    final streakAlive = claimedToday || nextDay > 1;
    final litThrough = claimedToday ? profile.dailyStreak : (streakAlive ? nextDay - 1 : 0);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailyRewards.toUpperCase())),
      extendBodyBehindAppBar: true,
      body: ThemedBackground(
        child: SafeArea(
          child: Center(
            child: ResponsiveCenter(
              maxWidth: 520,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, Gap.xl),
                children: [
                  GlassCard(
                    glow: true,
                    child: Row(
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 40)),
                        const SizedBox(width: Gap.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.coinsN(profile?.coins ?? 0), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: context.accent)),
                              Text(l10n.streakDays(profile?.dailyStreak ?? 0), style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var d = 1; d <= 7; d++)
                        _DayTile(
                          day: d,
                          coins: Rewards.coinsForDay(d),
                          label: l10n.dayN(d),
                          claimed: d <= litThrough,
                          next: canClaim && d == nextDay,
                        ),
                    ],
                  ),
                  const SizedBox(height: Gap.lg),
                  GlassButton.icon(
                    onPressed: canClaim && !_busy ? _claim : null,
                    icon: Icon(claimedToday ? Icons.check_circle_rounded : Icons.card_giftcard_rounded),
                    label: Text(claimedToday ? l10n.claimed.toUpperCase() : l10n.claim.toUpperCase()),
                  ),
                  if (claimedToday)
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.sm),
                      child: Text(l10n.comeBackTomorrow, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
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

class _DayTile extends StatelessWidget {
  const _DayTile({required this.day, required this.coins, required this.label, required this.claimed, required this.next});

  final int day;
  final int coins;
  final String label;
  final bool claimed;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final accent = context.accent;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 104,
      padding: const EdgeInsets.symmetric(vertical: Gap.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: claimed ? accent.withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.07),
        border: Border.all(color: next ? accent : accent.withValues(alpha: 0.35), width: next ? 3 : 1),
        boxShadow: next ? [BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 16)] : null,
      ),
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: Gap.xs),
          Text(day == 7 ? '🎁' : '🪙', style: const TextStyle(fontSize: 26)),
          const SizedBox(height: Gap.xs),
          Text('+$coins', style: TextStyle(fontWeight: FontWeight.w900, color: accent)),
          if (claimed) Icon(Icons.check_rounded, size: 16, color: accent),
        ],
      ),
    );
  }
}
