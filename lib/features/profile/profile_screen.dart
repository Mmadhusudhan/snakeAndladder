import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_profile.dart';
import '../../providers/app_providers.dart';
import '../authentication/login_screen.dart';
import 'history_screen.dart';
import '../rewards/daily_rewards_screen.dart';
import '../rewards/referral_screen.dart';
import '../../core/widgets/themed_background.dart';
import '../../core/widgets/game_ui.dart';
import '../../core/responsive.dart';

/// Name, avatar, lifetime stats, history link and sign-out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const avatars = ['🦁', '🐵', '🦜', '🐸', '🐯', '🐘', '🦊', '🐼', '🦋', '🐢', '🦓', '🐨'];

  Future<void> _rename(BuildContext context, WidgetRef ref, UserProfile profile) async {
    final controller = TextEditingController(text: profile.displayName);
    final l10n = context.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.yourName),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 16,
          decoration: InputDecoration(hintText: l10n.displayName),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          GlassButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.save)),
        ],
      ),
    );
    final trimmed = name?.trim();
    if (trimmed == null || trimmed.isEmpty || trimmed == profile.displayName) return;
    await ref.read(profileRepositoryProvider).updateProfile(profile.uid, displayName: trimmed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authStateProvider).value;
    final profile = ref.watch(profileProvider).value;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile.toUpperCase())),
      extendBodyBehindAppBar: true,
      body: ThemedBackground(
        child: SafeArea(
          child: profile == null
              ? Center(child: CircularProgressIndicator(color: context.accent))
              : Center(
                  child: ResponsiveCenter(maxWidth: 520, child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: [
                        Center(
                          child: PopupMenuButton<String>(
                            tooltip: 'Change avatar',
                            onSelected: (a) => ref.read(profileRepositoryProvider).updateProfile(profile.uid, avatar: a),
                            itemBuilder: (_) => [
                              for (final a in avatars) PopupMenuItem(value: a, child: Text(a, style: const TextStyle(fontSize: 26))),
                            ],
                            child: Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(colors: [AppColors.jungleLight, AppColors.jungleDark]),
                                border: Border.all(color: context.accent, width: 4),
                              ),
                              alignment: Alignment.center,
                              child: Text(profile.avatar, style: const TextStyle(fontSize: 54)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton.icon(
                            onPressed: () => _rename(context, ref, profile),
                            icon: Icon(Icons.edit_rounded, size: 18, color: context.accent),
                            label: Text(
                              profile.displayName,
                              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                        Center(
                          child: Text(
                            user?.isOffline == true
                                ? l10n.offlineGuest
                                : profile.isGuest
                                    ? l10n.guestAccount
                                    : (user?.email ?? l10n.signedIn),
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _StatsGrid(stats: profile.stats, coins: profile.coins),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: GlassButton.icon(
                                key: const ValueKey('profile-rewards'),
                                onPressed: () => Navigator.of(context).push(AppRoute(builder: (_) => const DailyRewardsScreen())),
                                icon: const Icon(Icons.card_giftcard_rounded),
                                label: Text(l10n.dailyRewards),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: GlassButton.icon(
                                key: const ValueKey('profile-referral'),
                                onPressed: () => Navigator.of(context).push(AppRoute(builder: (_) => const ReferralScreen())),
                                icon: const Icon(Icons.group_add_rounded),
                                label: Text(l10n.referral),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GlassButton.icon(primary: false, 
                          onPressed: () => Navigator.of(context).push(AppRoute(builder: (_) => const HistoryScreen())),
                          icon: const Icon(Icons.history_rounded),
                          label: Text(l10n.gameHistory),
                        ),
                        const SizedBox(height: 10),
                        if (profile.isGuest && ref.read(authServiceProvider).supportsGoogle)
                          GlassButton.icon(
                            onPressed: () async {
                              final ok = await ref.read(authControllerProvider.notifier).signInWithGoogle();
                              if (!context.mounted) return;
                              final err = ref.read(authControllerProvider).error;
                              if (!ok && err != null) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$err')));
                              }
                            },
                            icon: const Icon(Icons.link_rounded),
                            label: Text(l10n.linkGoogle.toUpperCase()),
                          ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: () async {
                            await ref.read(authControllerProvider.notifier).signOut();
                            if (!context.mounted) return;
                            Navigator.of(context).pushAndRemoveUntil(
                              AppRoute(builder: (_) => const LoginScreen()),
                              (_) => false,
                            );
                          },
                          icon: const Icon(Icons.logout_rounded, color: AppColors.sunset),
                          label: Text(l10n.signOut, style: const TextStyle(color: AppColors.sunset)),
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

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, this.coins = 0});

  final ProfileStats stats;
  final int coins;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (l10n.games, '${stats.games}'),
      (l10n.winsLabel, '${stats.wins}'),
      (l10n.winRate, '${(stats.winRate * 100).round()}%'),
      (l10n.rating, '${stats.rating}'),
      (l10n.streak, '${stats.winStreak}'),
      (l10n.bestWin, stats.bestWinTurns == null ? '—' : l10n.turnsN(stats.bestWinTurns!)),
      (l10n.ladders, '${stats.ladders}'),
      (l10n.snakes, '${stats.snakes}'),
      (l10n.coins, '🪙 $coins'),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.1,
      children: [
        for (final (label, value) in items)
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.accent.withValues(alpha: 0.35)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  child: Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: context.accent)),
                ),
                Text(label, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
      ],
    );
  }
}
