import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n.dart';
import '../../core/responsive.dart';
import '../../core/services/audio_service.dart';
import '../../core/spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_ui.dart';
import '../../core/widgets/themed_background.dart';
import '../../data/models/rewards.dart';
import '../../data/repositories/profile_repository.dart';
import '../../providers/app_providers.dart';
import '../../providers/settings_providers.dart';

/// Share your code, redeem a friend's.
class ReferralScreen extends ConsumerStatefulWidget {
  const ReferralScreen({super.key});

  @override
  ConsumerState<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends ConsumerState<ReferralScreen> {
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _redeem() async {
    final profile = ref.read(profileProvider).value;
    if (profile == null || _busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(profileRepositoryProvider).redeemReferral(profile.uid, _code.text);
      ref.read(audioServiceProvider).play(Sfx.win);
      messenger.showSnackBar(SnackBar(content: Text(l10n.referralRedeemed(Rewards.referralBonus))));
      _code.clear();
    } on ReferralException catch (e) {
      final msg = switch (e.reason) {
        'self' => l10n.referralSelf,
        'already' => l10n.referralAlready,
        _ => l10n.referralInvalid,
      };
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final code = profile?.referralCode ?? (profile == null ? '------' : Rewards.referralCodeFor(profile.uid));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.referral.toUpperCase())),
      extendBodyBehindAppBar: true,
      body: ThemedBackground(
        child: SafeArea(
          child: Center(
            child: ResponsiveCenter(
              maxWidth: 520,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, Gap.xl),
                children: [
                  Text(l10n.yourReferralCode, style: theme.textTheme.titleMedium?.copyWith(color: context.accent, fontWeight: FontWeight.w800)),
                  const SizedBox(height: Gap.sm),
                  GlassCard(
                    glow: true,
                    child: Column(
                      children: [
                        SelectableText(
                          code,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 8, color: context.accent),
                        ),
                        const SizedBox(height: Gap.sm),
                        Text(l10n.shareWithFriends, style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
                        const SizedBox(height: Gap.md),
                        Row(
                          children: [
                            Expanded(
                              child: GlassButton.icon(
                                primary: false,
                                onPressed: () async {
                                  await Clipboard.setData(ClipboardData(text: code));
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
                                },
                                icon: const Icon(Icons.copy_rounded),
                                label: Text(l10n.copied.split('!').first == l10n.copied ? 'COPY' : 'COPY'),
                              ),
                            ),
                            const SizedBox(width: Gap.sm),
                            Expanded(
                              child: GlassButton.icon(
                                onPressed: () => SharePlus.instance.share(ShareParams(text: l10n.referralShareText(code))),
                                icon: const Icon(Icons.share_rounded),
                                label: Text(l10n.shareCode.toUpperCase()),
                              ),
                            ),
                          ],
                        ),
                        if ((profile?.referralCount ?? 0) > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: Gap.md),
                            child: Text('👥 ${profile!.referralCount} · 🪙 ${profile.referralCount * Rewards.referralBonus}', style: theme.textTheme.bodyMedium),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.xl),
                  Text(l10n.enterFriendCode, style: theme.textTheme.titleMedium?.copyWith(color: context.accent, fontWeight: FontWeight.w800)),
                  const SizedBox(height: Gap.sm),
                  if (profile?.referredBy != null)
                    GlassCard(child: Text('✅ ${l10n.referralAlready}', style: theme.textTheme.bodyMedium))
                  else
                    GlassCard(
                      child: Column(
                        children: [
                          TextField(
                            controller: _code,
                            maxLength: 6,
                            textCapitalization: TextCapitalization.characters,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 22, letterSpacing: 6, fontWeight: FontWeight.w800),
                            decoration: InputDecoration(hintText: l10n.enterCode6, counterText: ''),
                            onSubmitted: (_) => _redeem(),
                          ),
                          const SizedBox(height: Gap.sm),
                          GlassButton.icon(
                            onPressed: _busy ? null : _redeem,
                            icon: const Icon(Icons.redeem_rounded),
                            label: Text(l10n.redeem.toUpperCase()),
                          ),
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
