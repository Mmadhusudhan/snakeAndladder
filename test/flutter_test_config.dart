import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:snakes_ladders/core/live_animations.dart';
import 'package:snakes_ladders/core/theme/app_theme.dart';

/// Runs before every test file: never fetch fonts from the network in tests
/// (the bundled files in assets/google_fonts are used when available).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  // Perpetual ambient loops would keep pumpAndSettle from ever settling.
  LiveAnimations.enabled = false;
  AppTheme.fontsEnabled = false;
  await testMain();
}
