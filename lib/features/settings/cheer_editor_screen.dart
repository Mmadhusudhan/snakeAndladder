import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_ui.dart';
import '../../core/widgets/themed_background.dart';
import '../../data/models/cheer_message.dart';
import '../../providers/settings_providers.dart';

/// Edit the ten quick cheer messages.
class CheerEditorScreen extends ConsumerStatefulWidget {
  const CheerEditorScreen({super.key});

  @override
  ConsumerState<CheerEditorScreen> createState() => _CheerEditorScreenState();
}

class _CheerEditorScreenState extends ConsumerState<CheerEditorScreen> {
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    final cheers = ref.read(settingsProvider).cheers;
    _controllers = [for (var i = 0; i < CheerMessages.count; i++) TextEditingController(text: i < cheers.length ? cheers[i] : '')];
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    await ref.read(settingsProvider.notifier).setCheers([for (final c in _controllers) c.text]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cheer messages saved')));
    Navigator.of(context).pop();
  }

  void _reset() {
    for (var i = 0; i < _controllers.length; i++) {
      _controllers[i].text = CheerMessages.defaults[i];
    }
    ref.read(settingsProvider.notifier).resetCheers();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('CHEER MESSAGES'),
        actions: [TextButton(onPressed: _reset, child: const Text('Reset'))],
      ),
      extendBodyBehindAppBar: true,
      body: ThemedBackground(
        child: SafeArea(
          child: ResponsiveCenter(
            maxWidth: 520,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, Gap.xl),
              children: [
                Text(
                  'Tap 💬 during a game to send one of these. Everyone at the table sees it and the announcer reads it out.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                ),
                const SizedBox(height: Gap.md),
                for (final (i, c) in _controllers.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.sm),
                    child: TextField(
                      controller: c,
                      maxLength: CheerMessages.maxLength,
                      decoration: InputDecoration(
                        counterText: '',
                        prefixIcon: SizedBox(
                          width: 40,
                          child: Center(child: Text('${i + 1}', style: TextStyle(color: context.accent, fontWeight: FontWeight.w900))),
                        ),
                        hintText: CheerMessages.defaults[i],
                      ),
                    ),
                  ),
                const SizedBox(height: Gap.md),
                GlassButton.icon(onPressed: _save, icon: const Icon(Icons.save_rounded), label: const Text('SAVE'), expand: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
