import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/board_theme.dart';
import 'features/authentication/splash_screen.dart';
import 'providers/settings_providers.dart';

class SnakesLaddersApp extends ConsumerStatefulWidget {
  const SnakesLaddersApp({super.key});

  @override
  ConsumerState<SnakesLaddersApp> createState() => _SnakesLaddersAppState();
}

class _SnakesLaddersAppState extends ConsumerState<SnakesLaddersApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Pause the music when the app goes to the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = ref.read(audioServiceProvider);
    switch (state) {
      case AppLifecycleState.resumed:
        audio.resume();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        audio.suspend();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final board = BoardTheme.byId(ref.watch(settingsProvider.select((s) => s.boardThemeId)));
    final language = ref.watch(settingsProvider.select((s) => s.languageCode));
    return MaterialApp(
      title: 'Snakes & Ladders',
      debugShowCheckedModeBanner: false,
      locale: AppLanguages.localeFor(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(board),
      darkTheme: AppTheme.dark(board),
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 500),
      home: const SplashScreen(),
    );
  }
}
