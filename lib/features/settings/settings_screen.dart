import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/services/audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/board_theme.dart';
import '../../core/widgets/themed_background.dart';
import '../../providers/settings_providers.dart';
import '../home/rules_screen.dart';
import '../onboarding/onboarding_screen.dart';
import 'cheer_editor_screen.dart';
import 'privacy_screen.dart';
import '../../core/widgets/game_ui.dart';
import '../../core/responsive.dart';

/// Sound, music, vibration, theme, rules and tutorial.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final audio = ref.read(audioServiceProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings.toUpperCase())),
      extendBodyBehindAppBar: true,
      body: ThemedBackground(
        child: SafeArea(
          child: Center(
            child: ResponsiveCenter(maxWidth: 520, child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  _Section(l10n.audio),
                  _Switch(
                    icon: Icons.volume_up_rounded,
                    title: l10n.soundEffects,
                    subtitle: l10n.soundEffectsSub,
                    value: settings.sound,
                    onChanged: (v) {
                      notifier.setSound(v);
                      if (v) audio.play(Sfx.click);
                    },
                  ),
                  _Switch(
                    icon: Icons.music_note_rounded,
                    title: l10n.music,
                    subtitle: l10n.musicSub,
                    value: settings.music,
                    onChanged: notifier.setMusic,
                  ),
                  _Switch(
                    icon: Icons.record_voice_over_rounded,
                    title: l10n.announcerVoice,
                    subtitle: l10n.announcerVoiceSub,
                    value: settings.voice,
                    onChanged: notifier.setVoice,
                  ),
                  _Switch(
                    icon: Icons.vibration_rounded,
                    title: l10n.vibration,
                    subtitle: l10n.vibrationSub,
                    value: settings.haptics,
                    onChanged: notifier.setHaptics,
                  ),
                  const SizedBox(height: 16),
                  _Section(l10n.world),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final t in BoardTheme.all)
                        _ThemeTile(
                          theme: t,
                          selected: settings.boardThemeId == t.id,
                          onTap: () {
                            audio.play(Sfx.click);
                            notifier.setBoardTheme(t.id);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Section(l10n.appearance),
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(value: ThemeMode.system, label: Text(l10n.system), icon: const Icon(Icons.brightness_auto_rounded)),
                      ButtonSegment(value: ThemeMode.light, label: Text(l10n.light), icon: const Icon(Icons.light_mode_rounded)),
                      ButtonSegment(value: ThemeMode.dark, label: Text(l10n.dark), icon: const Icon(Icons.dark_mode_rounded)),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (s) => notifier.setThemeMode(s.first),
                  ),
                  const SizedBox(height: 24),
                  _Section(l10n.language),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (code, label) in AppLanguages.all)
                        ChoiceChip(
                          key: ValueKey('lang-$code'),
                          label: Text(code == 'system' ? l10n.system : label),
                          selected: settings.languageCode == code,
                          onSelected: (_) {
                            audio.play(Sfx.click);
                            notifier.setLanguage(code);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _Section(l10n.help),
                  GlassCard(padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.menu_book_rounded, color: context.accent),
                          title: Text(l10n.howToPlay, style: const TextStyle(fontWeight: FontWeight.w700)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(AppRoute(builder: (_) => const RulesScreen())),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.chat_bubble_rounded, color: context.accent),
                          title: Text(l10n.cheerMessages, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(l10n.cheerMessagesSub),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(AppRoute(builder: (_) => const CheerEditorScreen())),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.replay_rounded, color: context.accent),
                          title: Text(l10n.replayIntro, style: const TextStyle(fontWeight: FontWeight.w700)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(
                            AppRoute(builder: (_) => const OnboardingScreen(replay: true)),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.privacy_tip_rounded, color: context.accent),
                          title: Text(l10n.privacyPolicy, style: const TextStyle(fontWeight: FontWeight.w700)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(AppRoute(builder: (_) => const PrivacyScreen())),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      l10n.versionLine('1.1.0'),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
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

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.theme, required this.selected, required this.onTap});

  final BoardTheme theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${theme.name} world',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 150,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(colors: [theme.bgTop, theme.bgBottom], begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: selected ? theme.accent : Colors.white24, width: selected ? 3 : 1),
            boxShadow: selected ? [BoxShadow(color: theme.accent.withValues(alpha: 0.5), blurRadius: 16)] : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(theme.emoji, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      theme.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: theme.accent, fontWeight: FontWeight.w900, fontSize: 15),
                    ),
                  ),
                  if (selected) Icon(Icons.check_circle_rounded, color: theme.accent, size: 18),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final c in [theme.cellA, theme.cellB, theme.wood, theme.snakes.first.$1])
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(5), border: Border.all(color: Colors.black26)),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(theme.tagline, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 8),
        child: Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.accent, fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
      );
}

class _Switch extends StatelessWidget {
  const _Switch({required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => GlassCard(padding: EdgeInsets.zero,
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: SwitchListTile.adaptive(
          secondary: Icon(icon, color: context.accent),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          value: value,
          activeThumbColor: Theme.of(context).colorScheme.primary,
          onChanged: onChanged,
        ),
      );
}
