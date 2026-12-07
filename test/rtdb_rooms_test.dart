import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:snakes_ladders/data/models/cheer_message.dart';
import 'package:snakes_ladders/data/models/online_room.dart';
import 'package:snakes_ladders/data/services/room_logic.dart';
import 'package:snakes_ladders/data/services/room_store.dart';
import 'package:snakes_ladders/data/services/rtdb_room_service.dart';
import 'package:snakes_ladders/features/game/models/game_rules_config.dart';

void main() {
  group('RoomLogic', () {
    final now = DateTime(2026, 12, 7, 10);
    OnlineRoom fresh() => RoomLogic.create(id: 'r1', code: 'ABC123', hostUid: 'ann', hostName: 'Ann', hostAvatar: 'A', maxPlayers: 2);

    test('join, start, roll, win', () {
      var r = fresh();
      r = RoomLogic.join(r, uid: 'ben', name: 'Ben', avatar: 'B');
      expect(r.seats.length, 2);
      expect(() => RoomLogic.join(r, uid: 'cat', name: 'Cat', avatar: 'C'), throwsStateError); // full
      expect(() => RoomLogic.start(r, by: 'ben', now: now), throwsStateError); // not host
      r = RoomLogic.start(r, by: 'ann', now: now);
      expect(r.isPlaying, isTrue);
      expect(() => RoomLogic.roll(r, actor: 'ben', roll: 3, now: now), throwsStateError); // not Ben's turn
      final (r2, m) = RoomLogic.roll(r, actor: 'ann', roll: 4, now: now);
      expect(m.outcome, 'ladder');
      expect(r2.state!.positions[0], 14);
      expect(r2.state!.currentSeat, 1);
      // Idle takeover after the deadline.
      final late = now.add(const Duration(seconds: 31));
      final (r3, m3) = RoomLogic.roll(r2, actor: 'ann', roll: 2, now: late);
      expect(m3.auto, isTrue);
      expect(m3.seat, 1);
      expect(r3.state!.positions[1], 2);
      // Win from 97.
      final near = r3.copyWith(state: OnlineState(currentSeat: 0, positions: {0: 97, 1: 2}, turnDeadlineMs: late.millisecondsSinceEpoch + 30000, moveCount: 2));
      final (r4, m4) = RoomLogic.roll(near, actor: 'ann', roll: 3, now: late);
      expect(m4.outcome, 'win');
      expect(r4.isFinished, isTrue);
      expect(r4.effectiveWinnerSeat, 0);
    });

    test('leave: host transfer while open, forfeit while playing', () {
      var r = RoomLogic.join(fresh(), uid: 'ben', name: 'Ben', avatar: 'B');
      final left = RoomLogic.leave(r, uid: 'ann', now: now);
      expect(left.hostUid, 'ben');
      expect(left.seats.length, 1);
      expect(RoomLogic.leave(left, uid: 'ben', now: now).status, RoomStatus.closed);
      r = RoomLogic.start(r, by: 'ann', now: now);
      final f = RoomLogic.leave(r, uid: 'ann', now: now);
      expect(f.isFinished, isTrue);
      expect(f.endedBy, 'forfeit');
      expect(f.effectiveWinnerSeat, 1);
    });

    test('rules round-trip through the room map', () {
      final r = RoomLogic.create(id: 'x', code: 'ABCDEF', hostUid: 'u', hostName: 'U', hostAvatar: 'U', rules: const GameRulesConfig(exactRollToWin: false, maxConsecutiveSixes: 0));
      final back = OnlineRoom.fromMap('x', r.toMap());
      expect(back.rules.exactRollToWin, isFalse);
      expect(back.rules.maxConsecutiveSixes, 0);
      expect((r.toMap()['members'] as Map).keys, ['u']);
    });
  });

  group('RtdbRoomService over a shared store (two phones)', () {
    late MemoryRoomStore store;
    late RtdbRoomService ann;
    late RtdbRoomService ben;
    var clock = DateTime(2026, 12, 7, 10);

    setUp(() {
      store = MemoryRoomStore();
      ann = RtdbRoomService(store: store, uid: 'ann', name: 'Ann', avatar: 'A', random: Random(1), now: () => clock);
      ben = RtdbRoomService(store: store, uid: 'ben', name: 'Ben', avatar: 'B', random: Random(2), now: () => clock);
    });
    tearDown(() => store.dispose());

    test('private room: create, join by code, start, roll, leave', () async {
      final room = await ann.createRoom(maxPlayers: 2);
      expect(room.code.length, 6);
      expect(await ann.currentRoomId(), room.id);
      expect(await store.read('codes/${room.code}'), room.id);
      expect(() => ann.createRoom(), throwsStateError);

      final seen = <OnlineRoom?>[];
      final sub = ben.watchRoom(room.id).listen(seen.add);
      final joined = await ben.joinByCode(room.code.toLowerCase());
      expect(joined.seats.map((s) => s.uid), ['ann', 'ben']);
      expect(await ben.currentRoomId(), room.id);
      expect(() => ben.joinByCode('ZZZZZZ'), throwsStateError);
      expect(() => ben.startRoom(room.id), throwsStateError);

      final started = await ann.startRoom(room.id);
      expect(started.isPlaying, isTrue);
      expect(() => ben.roll(room.id), throwsStateError); // Ann's turn
      await ann.roll(room.id);
      await Future<void>.delayed(Duration.zero);
      final after = OnlineRoom.fromMap(room.id, await store.read('rooms/${room.id}'));
      expect(after.moves.length, 1);
      expect(after.moves.first.seat, 0);
      expect(seen.last!.moves.length, 1); // Ben's phone saw the move
      // Ben leaves mid-game: Ann wins by forfeit and both are released.
      await ben.leaveRoom(room.id);
      final done = OnlineRoom.fromMap(room.id, await store.read('rooms/${room.id}'));
      expect(done.isFinished, isTrue);
      expect(done.effectiveWinnerSeat, 0);
      expect(await ann.currentRoomId(), isNull);
      expect(await store.read('codes/${room.code}'), isNull);
      await sub.cancel();
    });

    test('quick match pairs two phones into a running room', () async {
      final q1 = await ann.joinQueue(maxPlayers: 2);
      expect(q1.isQueued, isTrue);
      final q2 = await ben.joinQueue(maxPlayers: 2);
      expect(q2.status, 'matched');
      final room = OnlineRoom.fromMap(q2.roomId!, await store.read('rooms/${q2.roomId}'));
      expect(room.isPlaying, isTrue);
      expect(room.seats.map((s) => s.uid).toSet(), {'ann', 'ben'});
      expect(await ann.currentRoomId(), q2.roomId); // Ann's phone learns the room id
      await ann.leaveQueue();
    });

    test('stale queue entries are ignored', () async {
      await ann.joinQueue(maxPlayers: 2);
      clock = clock.add(const Duration(minutes: 3));
      expect((await ben.joinQueue(maxPlayers: 2)).isQueued, isTrue);
    });

    test('cheers flow through the store', () async {
      final room = await ann.createRoom();
      await ben.joinByCode(room.code);
      final got = <Cheer>[];
      final sub = ben.watchCheers(room.id).listen(got.add);
      await ann.sendCheer(room.id, Cheer(id: '', playerIndex: 0, playerName: 'Ann', avatar: 'A', colorIndex: 0, text: 'Good luck! 🍀', sentAt: clock));
      await Future<void>.delayed(Duration.zero);
      expect(got.single.text, 'Good luck! 🍀');
      await sub.cancel();
    });
  });

  test('database rules are valid JSON and lock rooms to members', () {
    // The rules file must parse; the room write rule must mention members.
    final rules = jsonDecode(File('database.rules.json').readAsStringSync()) as Map<String, dynamic>;
    final room = rules['rules']['rooms'][r'$roomId'] as Map<String, dynamic>;
    expect(room['.write'], contains("child('members').child(auth.uid)"));
    expect(rules['rules']['codes'][r'$code']['.read'], 'auth != null');
  });
}
