import 'package:flutter_test/flutter_test.dart';
import 'package:snakes_ladders/data/models/online_room.dart';
import 'package:snakes_ladders/data/services/room_logic.dart';
import 'package:snakes_ladders/features/game/engine/dice.dart';
import 'package:snakes_ladders/features/game/engine/game_engine.dart';
import 'package:snakes_ladders/features/game/models/board_config.dart';
import 'package:snakes_ladders/features/game/models/game_rules_config.dart';
import 'package:snakes_ladders/features/game/models/game_state.dart';
import 'package:snakes_ladders/features/game/models/player.dart';

void main() {
  group('BoardConfig mystery cells', () {
    test('withMysteryCells is deterministic and avoids snakes, ladders, 1 and 100', () {
      final a = BoardConfig.classic.withMysteryCells(count: 8, seed: 7);
      final b = BoardConfig.classic.withMysteryCells(count: 8, seed: 7);
      expect(a.mysteryCells, b.mysteryCells);
      expect(a.mysteryCells.length, 8);
      for (final c in a.mysteryCells) {
        expect(c, inInclusiveRange(2, 99));
        expect(BoardConfig.classic.snakes.containsKey(c), isFalse);
        expect(BoardConfig.classic.snakes.containsValue(c), isFalse);
        expect(BoardConfig.classic.ladders.containsKey(c), isFalse);
        expect(BoardConfig.classic.ladders.containsValue(c), isFalse);
      }
      expect(BoardConfig.classic.withMysteryCells(seed: 8).mysteryCells, isNot(a.mysteryCells));
    });

    test('effect is decided by the cell number', () {
      expect(BoardConfig.mysteryEffectFor(12), MysteryEffect.shield);
      expect(BoardConfig.mysteryEffectFor(13), MysteryEffect.extraRoll);
      expect(BoardConfig.mysteryEffectFor(14), MysteryEffect.boost);
      expect(BoardConfig.mysteryEffectFor(15), MysteryEffect.freeze);
    });
  });

  GameEngine engine({required List<int> dice, required List<int> mystery, List<Player>? players, bool duels = false}) => GameEngine(
        players: players ?? const [Player(id: 'a', name: 'Ann', colorIndex: 0, position: 10), Player(id: 'b', name: 'Ben', colorIndex: 1, position: 50)],
        rulesConfig: GameRulesConfig(turnSeconds: 0, duelOnSameCell: duels),
        board: BoardConfig(snakes: BoardConfig.classic.snakes, ladders: BoardConfig.classic.ladders, mysteryCells: mystery),
        dice: FixedDice(dice),
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();

  group('mystery cells in the engine', () {
    test('shield: the next snake does not bite', () async {
      // 12 -> shield (12 % 4 == 0). 16 is a snake head on the classic board (16 -> 6).
      expect(BoardConfig.classic.snakes[16], 6);
      final e = engine(dice: [2, 1, 4, 1], mystery: const [12]);
      await e.rollDice(); // Ann 10 -> 12: shield
      expect(e.state.players[0].shield, isTrue);
      expect(e.state.events.last.type, GameEventType.mystery);
      await e.rollDice(); // Ben
      await e.rollDice(); // Ann 12 -> 16 snake head, shielded
      expect(e.state.players[0].position, 16);
      expect(e.state.players[0].shield, isFalse);
      expect(e.state.events.any((ev) => ev.type == GameEventType.shieldUsed), isTrue);
      e.dispose();
    });

    test('extra roll: the same player rolls again', () async {
      final e = engine(dice: [3, 2], mystery: const [13]); // 13 % 4 == 1 -> extraRoll
      await e.rollDice(); // Ann 10 -> 13
      expect(e.state.currentPlayerIndex, 0);
      await e.rollDice(); // Ann again 13 -> 15
      expect(e.state.players[0].position, 15);
      expect(e.state.currentPlayerIndex, 1);
      e.dispose();
    });

    test('boost: jumps 5 cells ahead and then obeys snakes and ladders', () async {
      // 22 % 4 == 2 -> boost; 27 is nothing special, so Ann ends on 27.
      final e = engine(dice: [2], mystery: const [22], players: const [Player(id: 'a', name: 'Ann', colorIndex: 0, position: 20), Player(id: 'b', name: 'Ben', colorIndex: 1, position: 50)]);
      await e.rollDice();
      expect(e.state.players[0].position, 27);
      expect(e.state.currentPlayerIndex, 1);
      e.dispose();
    });

    test('freeze: the next player misses one turn', () async {
      final e = engine(dice: [5, 1, 1], mystery: const [15]); // 15 % 4 == 3 -> freeze
      await e.rollDice(); // Ann 10 -> 15, freezes Ben
      expect(e.state.players[1].frozen, isTrue);
      expect(e.state.currentPlayerIndex, 1);
      await e.rollDice(); // Ben is frozen: skipped without using the dice
      expect(e.state.players[1].position, 50);
      expect(e.state.players[1].frozen, isFalse);
      expect(e.state.events.last.type, GameEventType.frozenSkip);
      expect(e.state.currentPlayerIndex, 0);
      await e.rollDice(); // Ann 15 -> 16 is a snake head... use roll 1: 16 -> 6
      expect(e.state.players[0].position, 6);
      e.dispose();
    });

    test('mystery cells can be switched off by the rules', () async {
      final e = GameEngine(
        players: const [Player(id: 'a', name: 'Ann', colorIndex: 0, position: 10), Player(id: 'b', name: 'Ben', colorIndex: 1)],
        rulesConfig: const GameRulesConfig(turnSeconds: 0, mysteryCells: false),
        board: BoardConfig(snakes: BoardConfig.classic.snakes, ladders: BoardConfig.classic.ladders, mysteryCells: const [13]),
        dice: FixedDice([3]),
        timings: EngineTimings.instant,
        autoPlayComputer: false,
      )..start();
      await e.rollDice();
      expect(e.state.currentPlayerIndex, 1);
      expect(e.state.events.any((ev) => ev.type == GameEventType.mystery), isFalse);
      e.dispose();
    });
  });

  group('mystery cells online (RoomLogic mirrors the engine)', () {
    final now = DateTime(2026, 12, 7, 12);
    OnlineRoom playing(List<int> mystery, {Map<int, int> positions = const {0: 10, 1: 50}}) {
      var r = RoomLogic.create(id: 'r', code: 'ABCDEF', hostUid: 'ann', hostName: 'Ann', hostAvatar: 'A', rules: const GameRulesConfig(duelOnSameCell: false));
      r = RoomLogic.join(r, uid: 'ben', name: 'Ben', avatar: 'B');
      r = RoomLogic.start(r, by: 'ann', now: now);
      return r.copyWith(mysteryCells: mystery, state: OnlineState(currentSeat: 0, positions: positions, turnDeadlineMs: r.state!.turnDeadlineMs));
    }

    test('starting a room with mystery cells picks them and they round-trip through the map', () {
      var r = RoomLogic.create(id: 'r', code: 'ABCDEF', hostUid: 'ann', hostName: 'Ann', hostAvatar: 'A');
      r = RoomLogic.join(r, uid: 'ben', name: 'Ben', avatar: 'B');
      r = RoomLogic.start(r, by: 'ann', now: now);
      expect(r.mysteryCells.length, 8);
      final back = OnlineRoom.fromMap('r', r.toMap());
      expect(back.mysteryCells, r.mysteryCells);
      expect(back.rules.mysteryCells, isTrue);
    });

    test('shield is stored on the room and absorbs the next snake', () {
      var r = playing(const [12]);
      var (next, move) = RoomLogic.roll(r, actor: 'ann', roll: 2, now: now);
      expect(move.mystery, 'shield');
      expect(next.shields, {0});
      r = next.copyWith(state: OnlineState(currentSeat: 0, positions: next.state!.positions, turnDeadlineMs: 0, moveCount: 1));
      (next, move) = RoomLogic.roll(r, actor: 'ann', roll: 4, now: now); // 12 -> 16 (snake head)
      expect(move.shieldUsed, isTrue);
      expect(move.to, 16);
      expect(next.state!.positions[0], 16);
      expect(next.shields, isEmpty);
      final back = OnlineRoom.fromMap('r', next.toMap());
      expect(back.moves.last.shieldUsed, isTrue);
    });

    test('extra roll keeps the seat; boost jumps; freeze skips the next seat', () {
      var (next, move) = RoomLogic.roll(playing(const [13]), actor: 'ann', roll: 3, now: now);
      expect(move.mystery, 'extraRoll');
      expect(next.state!.currentSeat, 0);

      (next, move) = RoomLogic.roll(playing(const [22], positions: const {0: 20, 1: 50}), actor: 'ann', roll: 2, now: now);
      expect(move.mystery, 'boost');
      expect(move.boostTo, 27);
      expect(next.state!.positions[0], 27);

      (next, move) = RoomLogic.roll(playing(const [15]), actor: 'ann', roll: 5, now: now);
      expect(move.mystery, 'freeze');
      expect(move.frozeSeat, 1);
      expect(next.frozen, {1});
      expect(next.state!.currentSeat, 1);
      // Ben's turn is skipped.
      (next, move) = RoomLogic.roll(next, actor: 'ben', roll: 6, now: now);
      expect(move.frozenSkip, isTrue);
      expect(next.state!.positions[1], 50);
      expect(next.state!.currentSeat, 0);
      expect(next.frozen, isEmpty);
    });
  });
}
