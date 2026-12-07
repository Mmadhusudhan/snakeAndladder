import '../../features/game/engine/game_rules.dart';
import '../../features/game/models/board_config.dart';
import '../../core/constants/board_constants.dart';
import '../../features/game/models/game_rules_config.dart';
import '../models/online_room.dart';

/// Pure room state machine shared by every online implementation (the
/// offline simulation and the Realtime Database rooms). Mirrors the Node
/// backend's `rooms.service.js`. Throws [StateError] with a player-facing
/// message when an action is not allowed.
class RoomLogic {
  RoomLogic._();

  static const int turnSeconds = 30;
  static const String alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static OnlineRoom create({
    required String id,
    required String code,
    required String hostUid,
    required String hostName,
    required String hostAvatar,
    int maxPlayers = 2,
    GameRulesConfig? rules,
    bool quick = false,
  }) {
    return OnlineRoom(
      id: id,
      code: code,
      hostUid: hostUid,
      status: RoomStatus.open,
      maxPlayers: maxPlayers.clamp(2, 4),
      rules: rules ?? GameRulesConfig.classic,
      seats: [OnlineSeat(seat: 0, uid: hostUid, name: hostName, avatar: hostAvatar, colorIndex: 0)],
      quick: quick,
    );
  }

  static OnlineRoom join(OnlineRoom room, {required String uid, required String name, required String avatar}) {
    if (room.seatOf(uid) != null) return room;
    if (!room.isOpen) throw StateError('Game already started');
    if (room.isFull) throw StateError('Room is full');
    var seat = 0;
    while (room.seatAt(seat) != null) {
      seat++;
    }
    final seats = [...room.seats, OnlineSeat(seat: seat, uid: uid, name: name, avatar: avatar, colorIndex: seat)]
      ..sort((a, b) => a.seat.compareTo(b.seat));
    return room.copyWith(seats: seats);
  }

  static OnlineRoom start(OnlineRoom room, {required String by, required DateTime now}) {
    if (!room.isHost(by)) throw StateError('Only the host can start');
    if (!room.isOpen) throw StateError('Game already started');
    if (room.seats.length < 2) throw StateError('Need at least 2 players');
    return startNow(room, now: now);
  }

  /// Starts without the host check (quick match).
  static OnlineRoom startNow(OnlineRoom room, {required DateTime now}) {
    final seats = [
      for (final (i, s) in room.seats.indexed) OnlineSeat(seat: i, uid: s.uid, name: s.name, avatar: s.avatar, colorIndex: i),
    ];
    final mystery = room.rules.mysteryCells ? BoardConfig.classic.withMysteryCells(seed: now.millisecondsSinceEpoch ~/ 1000).mysteryCells : const <int>[];
    return room.copyWith(
      status: RoomStatus.playing,
      seats: seats,
      mysteryCells: mystery,
      shields: const {},
      frozen: const {},
      state: OnlineState(
        currentSeat: 0,
        positions: {for (final s in seats) s.seat: 0},
        turnDeadlineMs: now.millisecondsSinceEpoch + turnSeconds * 1000,
      ),
    );
  }

  static int nextActive(OnlineRoom room, int from) {
    final n = room.seats.length;
    for (var i = 1; i <= n; i++) {
      final cand = (from + i) % n;
      final s = room.seatAt(cand);
      if (s != null && !s.forfeited) return cand;
    }
    return from;
  }

  /// Applies a roll by [actor]. Anyone seated may roll for the current
  /// player once their deadline has passed. [nextRoll] supplies dice for a
  /// duel if one follows the move.
  static (OnlineRoom, OnlineMove) roll(OnlineRoom room, {required String actor, required int roll, required DateTime now, int Function()? nextRoll}) {
    if (!room.isPlaying) throw StateError('Game is not in progress');
    final mine = room.seatOf(actor);
    if (mine == null) throw StateError('You are not in this room');
    final st = room.state!;
    final auto = mine.seat != st.currentSeat;
    if (auto && now.millisecondsSinceEpoch < st.turnDeadlineMs) throw StateError('Not your turn');

    final rules = GameRules(config: room.rules, board: BoardConfig(snakes: BoardConfig.classic.snakes, ladders: BoardConfig.classic.ladders, mysteryCells: room.mysteryCells));
    final seat = st.currentSeat;
    final sixes = roll == rules.config.diceSides ? st.consecutiveSixes + 1 : 0;
    final positions = Map<int, int>.of(st.positions);
    final n = st.moveCount;
    final deadline = now.millisecondsSinceEpoch + turnSeconds * 1000;
    OnlineMove move;
    OnlineState next;
    var status = room.status;
    int? winnerSeat;
    final shields = Set<int>.of(room.shields);
    final frozen = Set<int>.of(room.frozen);
    if (frozen.contains(seat)) {
      // Frozen: this turn is skipped (the client engine does the same without consuming dice).
      frozen.remove(seat);
      move = OnlineMove(n: n, seat: seat, roll: 0, from: positions[seat]!, landing: positions[seat]!, to: positions[seat]!, outcome: 'blocked', frozenSkip: true, auto: auto);
      next = OnlineState(currentSeat: nextActive(room, seat), positions: positions, lastRoll: st.lastRoll, turn: st.turn + 1, moveCount: n + 1, turnDeadlineMs: deadline);
      return (room.copyWith(state: next, moves: [...room.moves, move], frozen: frozen), move);
    }
    if (rules.forfeitsTurn(sixes)) {
      move = OnlineMove(n: n, seat: seat, roll: roll, from: positions[seat]!, landing: positions[seat]!, to: positions[seat]!, outcome: 'blocked', forfeit: true, auto: auto);
      next = OnlineState(currentSeat: nextActive(room, seat), positions: positions, lastRoll: roll, turn: st.turn + 1, moveCount: n + 1, turnDeadlineMs: deadline);
    } else {
      var res = rules.resolve(from: positions[seat]!, roll: roll);
      var shieldUsed = false;
      if (res.outcome == MoveOutcome.snake && shields.contains(seat)) {
        shields.remove(seat);
        shieldUsed = true;
        res = MoveResolution(from: res.from, roll: roll, path: res.path, landing: res.landing, finalPosition: res.landing, outcome: MoveOutcome.normal);
      }
      positions[seat] = res.finalPosition;
      var extra = res.outcome != MoveOutcome.win && rules.grantsExtraTurn(roll);
      // Mystery cell (same order as GameEngine: after snakes/ladders, before duels).
      String? mystery;
      int? boostTo;
      int? frozeSeat;
      var finalCell = res.finalPosition;
      if (room.rules.mysteryCells && res.outcome != MoveOutcome.win && rules.board.isMystery(finalCell)) {
        final effect = BoardConfig.mysteryEffectFor(finalCell);
        mystery = effect.name;
        switch (effect) {
          case MysteryEffect.shield:
            shields.add(seat);
          case MysteryEffect.extraRoll:
            extra = true;
          case MysteryEffect.boost:
            final target = (finalCell + 5).clamp(0, BoardConstants.finalCell - 1);
            final after = rules.resolve(from: target, roll: 0);
            finalCell = after.finalPosition;
            boostTo = finalCell;
            positions[seat] = finalCell;
          case MysteryEffect.freeze:
            final victim = nextActive(room, seat);
            if (victim != seat) {
              frozen.add(victim);
              frozeSeat = victim;
            }
        }
      }
      // Duel if someone else already stands on the landing cell.
      int? duelDefender;
      final duelRolls = <int>[];
      int? duelLoser;
      if (room.rules.duelOnSameCell && res.outcome != MoveOutcome.win && finalCell > 0 && nextRoll != null) {
        for (final s in room.seats) {
          if (s.seat != seat && !s.forfeited && positions[s.seat] == finalCell) {
            duelDefender = s.seat;
            break;
          }
        }
        if (duelDefender != null) {
          for (var i = 0; i < 20; i++) {
            final ra = nextRoll();
            final rd = nextRoll();
            duelRolls.addAll([ra, rd]);
            if (ra == rd) continue;
            duelLoser = ra > rd ? duelDefender : seat;
            positions[duelLoser] = 0;
            break;
          }
        }
      }
      move = OnlineMove(
        n: n, seat: seat, roll: roll, from: res.from, landing: res.landing, to: finalCell, outcome: res.outcome.name, extraTurn: extra, auto: auto,
        duelDefender: duelDefender, duelRolls: duelRolls, duelLoser: duelLoser,
        mystery: mystery, boostTo: boostTo, shieldUsed: shieldUsed, frozeSeat: frozeSeat,
      );
      if (res.outcome == MoveOutcome.win) {
        status = RoomStatus.finished;
        winnerSeat = seat;
        next = OnlineState(currentSeat: seat, positions: positions, phase: 'finished', lastRoll: roll, turn: st.turn, winnerSeat: seat, moveCount: n + 1, turnDeadlineMs: st.turnDeadlineMs);
      } else {
        next = OnlineState(
          currentSeat: extra ? seat : nextActive(room, seat),
          positions: positions,
          lastRoll: roll,
          turn: st.turn + 1,
          consecutiveSixes: extra ? sixes : 0,
          moveCount: n + 1,
          turnDeadlineMs: deadline,
        );
      }
    }
    return (room.copyWith(status: status, state: next, moves: [...room.moves, move], winnerSeat: winnerSeat, shields: shields, frozen: frozen), move);
  }

  static OnlineRoom leave(OnlineRoom room, {required String uid, required DateTime now}) {
    final mine = room.seatOf(uid);
    if (mine == null) return room;
    if (room.isOpen) {
      final seats = room.seats.where((s) => s.uid != uid).toList();
      if (seats.isEmpty) return room.copyWith(status: RoomStatus.closed, seats: const []);
      return room.copyWith(seats: seats, hostUid: room.hostUid == uid ? seats.first.uid : room.hostUid);
    }
    if (!room.isPlaying) return room;
    final seats = [
      for (final s in room.seats)
        s.uid == uid ? OnlineSeat(seat: s.seat, uid: s.uid, name: s.name, avatar: s.avatar, colorIndex: s.colorIndex, forfeited: true) : s,
    ];
    var updated = room.copyWith(seats: seats);
    final active = seats.where((s) => !s.forfeited).toList();
    final st = room.state!;
    if (active.length <= 1) {
      final winner = active.isEmpty ? null : active.first.seat;
      return updated.copyWith(
        status: RoomStatus.finished,
        winnerSeat: winner,
        endedBy: 'forfeit',
        state: OnlineState(currentSeat: st.currentSeat, positions: st.positions, phase: 'finished', lastRoll: st.lastRoll, turn: st.turn, winnerSeat: winner, moveCount: st.moveCount, turnDeadlineMs: st.turnDeadlineMs),
      );
    }
    if (st.currentSeat == mine.seat) {
      updated = updated.copyWith(
        state: OnlineState(
          currentSeat: nextActive(updated, mine.seat),
          positions: st.positions,
          lastRoll: st.lastRoll,
          turn: st.turn,
          moveCount: st.moveCount,
          turnDeadlineMs: now.millisecondsSinceEpoch + turnSeconds * 1000,
        ),
      );
    }
    return updated;
  }
}
