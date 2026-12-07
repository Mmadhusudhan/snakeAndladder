import 'package:flutter_test/flutter_test.dart';
import 'package:snakes_ladders/data/models/online_room.dart';
import 'package:snakes_ladders/data/services/room_logic.dart';
import 'package:snakes_ladders/features/game/engine/dice.dart';
import 'package:snakes_ladders/features/game/engine/game_engine.dart';
import 'package:snakes_ladders/features/game/models/game_rules_config.dart';
import 'package:snakes_ladders/features/game/models/game_state.dart';
import 'package:snakes_ladders/features/game/models/player.dart';

void main() {
  group('duel in the engine', () {
    test('landing on an opponent duels; ties re-roll; loser goes back to start', () async {
      final e = GameEngine(
        players: const [Player(id: 'a', name: 'Ann', colorIndex: 0, position: 10), Player(id: 'b', name: 'Ben', colorIndex: 1, position: 13)],
        rulesConfig: const GameRulesConfig(turnSeconds: 0),
        // Ann rolls 3 -> 13 (Ben's cell). Duel: 4 vs 4 tie, then 2 vs 5: Ann loses.
        dice: FixedDice([3, 4, 4, 2, 5]),
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      final phases = <GamePhase>[];
      e.stream.listen((s) => phases.add(s.phase));
      await e.rollDice();
      expect(phases, contains(GamePhase.dueling));
      expect(e.state.players[0].position, 0);
      expect(e.state.players[1].position, 13);
      expect(e.state.duel, isNull);
      expect(e.state.phase, GamePhase.waiting);
      expect(e.state.currentPlayerIndex, 1);
      final duelEvents = e.state.events.where((ev) => ev.type == GameEventType.duelRoll).length;
      expect(duelEvents, 3); // intro + tie + decisive
      expect(e.state.events.last.type, GameEventType.duel);
      expect(e.state.events.last.message, contains('Ben wins the duel'));
      e.dispose();
    });

    test('attacker can win the duel and the defender is sent home', () async {
      final e = GameEngine(
        players: const [Player(id: 'a', name: 'Ann', colorIndex: 0, position: 10), Player(id: 'b', name: 'Ben', colorIndex: 1, position: 13)],
        rulesConfig: const GameRulesConfig(turnSeconds: 0),
        dice: FixedDice([3, 6, 1]),
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      await e.rollDice();
      expect(e.state.players[0].position, 13);
      expect(e.state.players[1].position, 0);
      e.dispose();
    });

    test('no duel when disabled, at the start, or on 100', () async {
      final off = GameEngine(
        players: const [Player(id: 'a', name: 'Ann', colorIndex: 0, position: 10), Player(id: 'b', name: 'Ben', colorIndex: 1, position: 13)],
        rulesConfig: const GameRulesConfig(turnSeconds: 0, duelOnSameCell: false),
        dice: FixedDice([3]),
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      await off.rollDice();
      expect(off.state.players[0].position, 13);
      expect(off.state.players[1].position, 13);
      off.dispose();

      final win = GameEngine(
        players: const [Player(id: 'a', name: 'Ann', colorIndex: 0, position: 97), Player(id: 'b', name: 'Ben', colorIndex: 1, position: 100)],
        rulesConfig: const GameRulesConfig(turnSeconds: 0),
        dice: FixedDice([3]),
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      await win.rollDice();
      expect(win.state.phase, GamePhase.completed);
      win.dispose();
    });
  });

  group('duel in RoomLogic', () {
    test('records defender, rolls and loser; replays through the engine identically', () async {
      final now = DateTime(2026, 12, 7);
      var room = RoomLogic.create(id: 'r', code: 'ABCDEF', hostUid: 'ann', hostName: 'Ann', hostAvatar: 'A');
      room = RoomLogic.join(room, uid: 'ben', name: 'Ben', avatar: 'B');
      room = RoomLogic.start(room, by: 'ann', now: now);
      // Put both near each other.
      room = room.copyWith(state: OnlineState(currentSeat: 0, positions: {0: 10, 1: 13}, turnDeadlineMs: now.millisecondsSinceEpoch + 30000));
      final script = [4, 4, 2, 5];
      var i = 0;
      final (after, move) = RoomLogic.roll(room, actor: 'ann', roll: 3, now: now, nextRoll: () => script[i++]);
      expect(move.duelDefender, 1);
      expect(move.duelRolls, [4, 4, 2, 5]);
      expect(move.duelLoser, 0);
      expect(after.state!.positions, {0: 0, 1: 13});
      // Round-trip through the map keeps the duel.
      final back = OnlineRoom.fromMap('r', after.toMap());
      expect(back.moves.last.duelRolls, [4, 4, 2, 5]);
      expect(back.rules.duelOnSameCell, isTrue);

      // Replay: the engine fed the same dice reaches the same positions.
      final dice = ScriptedDice();
      final e = GameEngine(
        players: const [Player(id: 'ann', name: 'Ann', colorIndex: 0, position: 10), Player(id: 'ben', name: 'Ben', colorIndex: 1, position: 13)],
        rulesConfig: const GameRulesConfig(turnSeconds: 0),
        dice: dice,
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      dice.enqueue(move.roll);
      for (final r in move.duelRolls) {
        dice.enqueue(r);
      }
      await e.rollDice();
      expect(e.state.players.map((p) => p.position), [0, 13]);
      e.dispose();
    });
  });
}
