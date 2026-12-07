import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snakes_ladders/app.dart';
import 'package:snakes_ladders/core/services/audio_service.dart';
import 'package:snakes_ladders/core/services/voice_service.dart';
import 'package:snakes_ladders/data/models/app_settings.dart';
import 'package:snakes_ladders/data/models/app_user.dart';
import 'package:snakes_ladders/data/models/cheer_message.dart';
import 'package:snakes_ladders/data/repositories/profile_repository.dart';
import 'package:snakes_ladders/data/services/auth_service.dart';
import 'package:snakes_ladders/data/services/firebase_bootstrap.dart';
import 'package:snakes_ladders/data/services/local_room_service.dart';
import 'package:snakes_ladders/data/services/settings_store.dart';
import 'package:snakes_ladders/features/game/components/cheer_bar.dart';
import 'package:snakes_ladders/features/game/components/game_audio_bridge.dart';
import 'package:snakes_ladders/features/game/models/game_state.dart';
import 'package:snakes_ladders/features/game/models/player.dart';
import 'package:snakes_ladders/features/settings/cheer_editor_screen.dart';
import 'package:snakes_ladders/providers/app_providers.dart';
import 'package:snakes_ladders/providers/settings_providers.dart';

void main() {
  group('CheerMessages', () {
    test('defaults are ten short messages', () {
      expect(CheerMessages.defaults.length, 10);
      for (final m in CheerMessages.defaults) {
        expect(m.length, lessThanOrEqualTo(CheerMessages.maxLength));
      }
    });

    test('normalize trims, caps, drops blanks and pads to ten', () {
      final out = CheerMessages.normalize(['  hi   there ', '', 'x' * 80, ...List.filled(3, 'go')]);
      expect(out.length, 10);
      expect(out[0], 'hi there');
      expect(out[1].length, CheerMessages.maxLength);
      expect(out.sublist(5).every(CheerMessages.defaults.contains), isTrue);
    });

    test('spoken text drops emoji', () {
      expect(CheerMessages.spoken('Oh no, a snake! 🐍'), 'Oh no, a snake!');
      expect(CheerMessages.spoken('Lucky six! 6️⃣'), 'Lucky six! 6');
      expect(CheerMessages.spoken("Let's go! 🚀"), "Let's go!");
    });

    test('Cheer round-trips', () {
      final c = Cheer(id: 'a', playerIndex: 1, playerName: 'Ben', avatar: 'B', colorIndex: 1, text: 'Hi', sentAt: DateTime.fromMillisecondsSinceEpoch(1000));
      final back = Cheer.fromMap('a', c.toMap());
      expect(back.playerName, 'Ben');
      expect(back.sentAt.millisecondsSinceEpoch, 1000);
    });

    test('settings persist cheers and voice', () async {
      const s = AppSettings(voice: false, cheers: ['a', 'b']);
      final back = AppSettings.fromMap(s.toMap());
      expect(back.voice, isFalse);
      expect(back.cheers.length, 10);
      expect(back.cheers.first, 'a');
    });
  });

  group('announcer', () {
    const players = [Player(id: 'a', name: 'You', colorIndex: 0), Player(id: 'b', name: 'Ben', colorIndex: 1)];
    GameState st({GamePhase phase = GamePhase.waiting, int current = 0, List<GameEvent> events = const []}) =>
        GameState(players: players, phase: phase, currentPlayerIndex: current, events: events);

    test('speaks snakes, ladders, sixes, wins and turns', () {
      expect(announcementFor(st(), st(events: [const GameEvent(type: GameEventType.snake, playerIndex: 1, message: '')])), contains('Ben got bitten'));
      expect(announcementFor(st(), st(events: [const GameEvent(type: GameEventType.ladder, playerIndex: 0, message: '')])), contains('climbed'));
      expect(announcementFor(st(), st(events: [const GameEvent(type: GameEventType.won, playerIndex: 1, message: '')])), 'Ben wins! Congratulations!');
      expect(announcementFor(st(phase: GamePhase.switchingTurn, current: 1), st(current: 0)), 'Your turn!');
      expect(announcementFor(st(phase: GamePhase.switchingTurn, current: 0), st(current: 1)), "Ben, it's your turn!");
      expect(announcementFor(st(), st(events: [const GameEvent(type: GameEventType.moved, playerIndex: 0, message: '')])), isNull);
    });
  });

  group('LocalRoomService cheers', () {
    test('cheers are delivered and a bot answers', () async {
      final sim = LocalRoomService(uid: 'me', simulateOpponents: true, random: Random(3), botDelay: Duration.zero);
      final r = await sim.createRoom(maxPlayers: 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final received = <Cheer>[];
      final sub = sim.watchCheers(r.id).listen(received.add);
      await sim.sendCheer(r.id, Cheer(id: '', playerIndex: 0, playerName: 'me', avatar: 'A', colorIndex: 0, text: 'Hi!', sentAt: DateTime.now()));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(received.length, 2);
      expect(received.first.text, 'Hi!');
      expect(received.last.playerName, 'Mango');
      await sub.cancel();
      sim.dispose();
    });
  });

  group('in-game cheers', () {
    Widget app(SilentVoiceService voice) => ProviderScope(
          overrides: [
            firebaseStatusProvider.overrideWith((ref) async => const FirebaseStatus.unavailable('test')),
            authServiceProvider.overrideWithValue(LocalAuthService(uid: 'me', initialUser: const AppUser(uid: 'me', isGuest: true, isOffline: true))),
            profileRepositoryProvider.overrideWithValue(InMemoryProfileRepository()),
            audioServiceProvider.overrideWithValue(SilentAudioService()),
            voiceServiceProvider.overrideWithValue(voice),
            settingsStoreProvider.overrideWithValue(InMemorySettingsStore(const AppSettings(onboardingDone: true))),
          ],
          child: const SnakesLaddersApp(),
        );

    testWidgets('tap 💬, pick a cheer: bubble shows and the voice reads it', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final voice = SilentVoiceService();
      await tester.pumpWidget(app(voice));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.tap(find.text('Local Multiplayer'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('START GAME'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('START GAME'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byType(CheerButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Send a cheer'), findsOneWidget);
      await tester.tap(find.text('Good luck! 🍀'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CheerBubble), findsOneWidget);
      expect(find.text('Good luck! 🍀'), findsOneWidget);
      expect(voice.spoken, ['Good luck!']);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('cheer editor saves edits', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final store = InMemorySettingsStore(const AppSettings(onboardingDone: true));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          audioServiceProvider.overrideWithValue(SilentAudioService()),
          voiceServiceProvider.overrideWithValue(SilentVoiceService()),
          settingsStoreProvider.overrideWithValue(store),
        ],
        child: const MaterialApp(home: CheerEditorScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField).first, 'Go team go! 🎉');
      await tester.tap(find.text('SAVE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(store.current!.cheers.first, 'Go team go! 🎉');
      expect(store.current!.cheers.length, 10);
    });
  });
}
