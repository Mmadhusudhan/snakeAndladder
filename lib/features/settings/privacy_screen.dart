import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/responsive.dart';
import '../../core/spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_ui.dart';
import '../../core/widgets/themed_background.dart';

/// In-app copy of the privacy policy (the hosted version is web/privacy.html).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const hostedUrl = 'https://car-game-e403f.web.app/privacy.html';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy.toUpperCase())),
      extendBodyBehindAppBar: true,
      body: ThemedBackground(
        child: SafeArea(
          child: Center(
            child: ResponsiveCenter(
              maxWidth: 560,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, Gap.xl),
                children: [
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.privacyPolicy, style: theme.textTheme.titleLarge?.copyWith(color: context.accent, fontWeight: FontWeight.w900)),
                        const SizedBox(height: Gap.sm),
                        Text(l10n.privacyBody, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                        const SizedBox(height: Gap.md),
                        SelectableText(hostedUrl, style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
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
