import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

/// Shortcut: `context.l10n.playVsComputer`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Languages the app ships with. `system` follows the device.
class AppLanguages {
  AppLanguages._();

  static const List<(String code, String label)> all = [
    ('system', 'System'),
    ('en', 'English'),
    ('hi', 'हिन्दी'),
    ('te', 'తెలుగు'),
    ('ta', 'தமிழ்'),
  ];

  static Locale? localeFor(String code) => code == 'system' ? null : Locale(code);

  static String labelFor(String code) => all.firstWhere((e) => e.$1 == code, orElse: () => all.first).$2;
}
