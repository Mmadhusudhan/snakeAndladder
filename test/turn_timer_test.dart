import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snakes_ladders/features/game/components/turn_countdown.dart';
import 'package:snakes_ladders/features/game/engine/dice.dart';
import 'package:snakes_ladders/features/game/engine/game_engine.dart';
import 'package:snakes_ladders/features/game/models/game_rules_config.dart';
import 'package:snakes_ladders/features/game/models/game_state.dart';
import 'package:snakes_ladders/features/game/models/player.dart';

const players = [Player(id: 'a', name: 'Ann', colorIndex: 0), Player(id: 'b', name: 'Ben', colorIndex: 1)];

void main() {
  group('turn countdown in the engine', () {
    test('a waiting human gets a deadline; rolling clears it; next turn re-arms', () async {
      final e = GameEngine(players: players, dice: FixedDice([3]), timings: EngineTimings.instant, autoPlayComputer: false)..start();
      expect(e.state.turnDeadline, isNotNull);
      expect(e.state.turnDeadline!.isAfter(DateTime.now().add(const Duration(seconds: 25))), isTrue);
      await e.rollDice();
      expect(e.state.currentPlayerIndex, 1);
      expect(e.state.turnDeadline, isNotNull);
      e.dispose();
    });

    test('no deadline when disabled, for bots, or while paused', () async {
      final off = GameEngine(players: players, rulesConfig: const GameRulesConfig(turnSeconds: 0), timings: EngineTimings.instant, autoPlayComputer: false)..start();
      expect(off.state.turnDeadline, isNull);
      off.dispose();

      final bots = GameEngine(
        players: const [Player(id: 'x', name: 'Bot', colorIndex: 0, type: PlayerType.computer), Player(id: 'b', name: 'Ben', colorIndex: 1)],
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      expect(bots.state.turnDeadline, isNull);
      bots.dispose();

      final e = GameEngine(players: players, timings: EngineTimings.instant, autoPlayComputer: false)..start();
      e.pause();
      expect(e.state.turnDeadline, isNull);
      e.resume();
      expect(e.state.turnDeadline, isNotNull);
      e.dispose();
    });

    test('when the countdown ends the dice are rolled for the player', () async {
      final e = GameEngine(
        players: players,
        rulesConfig: const GameRulesConfig(turnSeconds: 1),
        dice: FixedDice([2]),
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      await Future<void>.delayed(const Duration(milliseconds: 1300));
      expect(e.state.players[0].position, 2);
      expect(e.state.currentPlayerIndex, 1);
      expect(e.state.events.any((ev) => ev.type == GameEventType.timeout), isTrue);
      e.dispose();
    });
  });

  testWidgets('TurnCountdown shows seconds and turns urgent', (tester) async {
    final deadline = DateTime.now().add(const Duration(seconds: 4));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: TurnCountdown(deadline: deadline, totalSeconds: 30))));
    expect(find.text('4'), findsOneWidget);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: TurnCountdown(deadline: null, totalSeconds: 30, compact: true))));
    expect(find.text('—'), findsOneWidget);
  });
}
