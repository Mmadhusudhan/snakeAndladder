import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snakes_ladders/app.dart';
import 'package:snakes_ladders/core/services/audio_service.dart';
import 'package:snakes_ladders/core/services/voice_service.dart';
import 'package:snakes_ladders/core/theme/app_theme.dart';
import 'package:snakes_ladders/core/theme/board_theme.dart';
import 'package:snakes_ladders/core/widgets/ambient_layer.dart';
import 'package:snakes_ladders/data/models/app_settings.dart';
import 'package:snakes_ladders/data/models/app_user.dart';
import 'package:snakes_ladders/data/repositories/profile_repository.dart';
import 'package:snakes_ladders/data/services/auth_service.dart';
import 'package:snakes_ladders/data/services/firebase_bootstrap.dart';
import 'package:snakes_ladders/data/services/settings_store.dart';
import 'package:snakes_ladders/features/game/board/board_painter.dart';
import 'package:snakes_ladders/features/game/components/player_token.dart';
import 'package:snakes_ladders/features/game/models/board_config.dart';
import 'package:snakes_ladders/features/home/home_screen.dart';
import 'package:snakes_ladders/providers/app_providers.dart';
import 'package:snakes_ladders/providers/settings_providers.dart';

void main() {
  group('BoardTheme', () {
    test('five distinct themes with unique ids and particle kinds', () {
      expect(BoardTheme.all.length, 5);
      expect(BoardTheme.all.map((t) => t.id).toSet().length, 5);
      expect(BoardTheme.all.map((t) => t.particle).toSet().length, 5);
      expect(BoardTheme.byId('snow').name, 'Snow');
      expect(BoardTheme.byId('nope').id, 'jungle');
      for (final t in BoardTheme.all) {
        expect(t.snakes.length, greaterThanOrEqualTo(4));
        expect(t.background(Brightness.dark).colors.length, 2);
      }
    });

    test('app theme carries the board theme as an extension', () {
      final theme = AppTheme.dark(BoardTheme.desert);
      expect(theme.extension<GameTheme>()!.board.id, 'desert');
      expect(theme.colorScheme.primary, BoardTheme.desert.accent);
      expect(AppTheme.light(BoardTheme.water).brightness, Brightness.light);
    });
  });

  group('painters', () {
    test('ambient painter draws every kind without throwing', () {
      final particles = AmbientParticle.spawn(40, Random(1));
      for (final kind in ParticleKind.values) {
        for (final t in [0.0, 0.33, 0.97]) {
          final rec = ui.PictureRecorder();
          final canvas = Canvas(rec);
          AmbientPainter(kind: kind, particles: particles, t: t).paint(canvas, const Size(300, 500));
          rec.endRecording().dispose();
        }
      }
    });

    test('character painter draws every pose, both facings', () {
      for (final pose in TokenPose.values) {
        for (final left in [false, true]) {
          final rec = ui.PictureRecorder();
          CharacterPainter(color: Colors.red, avatar: 'A', pose: pose, phase: 0.3, facingLeft: left, highlight: true)
              .paint(Canvas(rec), const Size(40, 50));
          rec.endRecording().dispose();
        }
      }
    });

    test('board layout renders its static layer for every theme', () {
      for (final theme in BoardTheme.all) {
        final layout = BoardLayout(size: 300, board: BoardConfig.classic, theme: theme);
        expect(layout.snakes.first.bodyColor, theme.snakes.first.$1);
        layout.staticLayer();
        layout.dispose();
      }
    });
  });

  group('theme switching', () {
    testWidgets('home theme tiles change the app theme and persist', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final store = InMemorySettingsStore(const AppSettings(onboardingDone: true));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          firebaseStatusProvider.overrideWith((ref) async => const FirebaseStatus.unavailable('test')),
          authServiceProvider.overrideWithValue(
            LocalAuthService(uid: 'me', initialUser: const AppUser(uid: 'me', isGuest: true, isOffline: true)),
          ),
          profileRepositoryProvider.overrideWithValue(InMemoryProfileRepository()),
          audioServiceProvider.overrideWithValue(SilentAudioService()),
        voiceServiceProvider.overrideWithValue(SilentVoiceService()),
          settingsStoreProvider.overrideWithValue(store),
        ],
        child: const SnakesLaddersApp(),
      ));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Jungle Edition'), findsOneWidget);
      await tester.tap(find.text('Snow'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Snow Edition'), findsOneWidget);
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.darkTheme!.extension<GameTheme>()!.board.id, 'snow');
      expect(store.current!.boardThemeId, 'snow');
    });
  });
}
