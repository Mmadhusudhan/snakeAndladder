import 'dart:math';

import '../../features/game/models/game_rules_config.dart';
import '../models/cheer_message.dart';
import '../models/online_room.dart';
import 'room_logic.dart';
import 'room_service.dart';
import 'room_store.dart';

/// Online rooms without a server: every phone talks to the Realtime
/// Database directly and all room changes go through atomic transactions
/// on `rooms/{id}` using the shared [RoomLogic]. The security rules only
/// let seated players write their own room.
class RtdbRoomService implements RoomService {
  RtdbRoomService({
    required this.store,
    required this.uid,
    required this.name,
    required this.avatar,
    Random? random,
    DateTime Function()? now,
  })  : _rng = random ?? Random(),
        _now = now ?? DateTime.now;

  final RoomStore store;
  final String uid;
  final String name;
  final String avatar;
  final Random _rng;
  final DateTime Function() _now;

  @override
  String? get modeNote => null;

  @override
  bool get recordsResults => true;

  String _newCode() => List.generate(6, (_) => RoomLogic.alphabet[_rng.nextInt(RoomLogic.alphabet.length)]).join();

  Future<OnlineRoom> _mutate(String id, OnlineRoom Function(OnlineRoom room) change) async {
    final result = await store.transaction('rooms/$id', (current) {
      if (current == null) return RoomStore.abortWith('Room not found');
      try {
        return change(OnlineRoom.fromMap(id, current)).toMap();
      } on StateError catch (e) {
        return RoomStore.abortWith(e.message);
      }
    });
    return OnlineRoom.fromMap(id, result);
  }

  @override
  Future<OnlineRoom> createRoom({int maxPlayers = 2, GameRulesConfig? rules}) => _create(maxPlayers: maxPlayers, rules: rules);

  Future<OnlineRoom> _create({int maxPlayers = 2, GameRulesConfig? rules, bool quick = false, List<OnlineSeat> extra = const []}) async {
    final existing = await currentRoomId();
    if (existing != null) {
      final raw = await store.read('rooms/$existing');
      if (raw != null) {
        final r = OnlineRoom.fromMap(existing, raw);
        if (r.isOpen || r.isPlaying) throw StateError('You are already in a room');
      }
    }
    var code = _newCode();
    for (var i = 0; i < 5 && await store.read('codes/$code') != null; i++) {
      code = _newCode();
    }
    final id = 'r_${_now().millisecondsSinceEpoch.toRadixString(36)}${_rng.nextInt(1 << 30).toRadixString(36)}';
    var room = RoomLogic.create(id: id, code: code, hostUid: uid, hostName: name, hostAvatar: avatar, maxPlayers: maxPlayers, rules: rules, quick: quick);
    for (final s in extra) {
      room = RoomLogic.join(room, uid: s.uid, name: s.name, avatar: s.avatar);
    }
    await store.update({
      'rooms/$id': room.toMap(),
      'codes/$code': id,
      for (final s in room.seats) 'users_rooms/${s.uid}': id,
    });
    return room;
  }

  @override
  Future<OnlineRoom> joinByCode(String code) async {
    final clean = code.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(clean)) throw StateError('Invite code must be 6 characters');
    final id = await store.read('codes/$clean');
    if (id is! String) throw StateError('No room with that code');
    final room = await _mutate(id, (r) => RoomLogic.join(r, uid: uid, name: name, avatar: avatar));
    await store.write('users_rooms/$uid', id);
    return room;
  }

  @override
  Future<OnlineRoom> startRoom(String roomId) => _mutate(roomId, (r) => RoomLogic.start(r, by: uid, now: _now()));

  @override
  Future<void> roll(String roomId) async {
    final value = _rng.nextInt(6) + 1;
    // Pre-draw plenty of duel dice so a retried transaction replays the same values.
    final extra = List.generate(40, (_) => _rng.nextInt(6) + 1);
    final room = await _mutate(roomId, (r) {
      var i = 0;
      return RoomLogic.roll(r, actor: uid, roll: value, now: _now(), nextRoll: () => extra[i++ % extra.length]).$1;
    });
    if (room.isFinished) await _release(room);
  }

  @override
  Future<void> leaveRoom(String roomId) async {
    final raw = await store.read('rooms/$roomId');
    if (raw == null) return;
    final room = await _mutate(roomId, (r) => RoomLogic.leave(r, uid: uid, now: _now()));
    await store.write('users_rooms/$uid', null);
    if (room.isFinished) {
      await _release(room);
    } else if (room.status == RoomStatus.closed) {
      await store.write('codes/${room.code}', null);
    }
  }

  Future<void> _release(OnlineRoom room) async {
    await store.update({
      for (final s in room.seats) 'users_rooms/${s.uid}': null,
      'codes/${room.code}': null,
    });
  }

  @override
  Future<QuickMatchResult> joinQueue({int maxPlayers = 2}) async {
    final existing = await currentRoomId();
    if (existing != null) {
      final raw = await store.read('rooms/$existing');
      if (raw != null) {
        final r = OnlineRoom.fromMap(existing, raw);
        if (r.isOpen || r.isPlaying) return QuickMatchResult(status: 'in_room', roomId: existing);
      }
    }
    final nowMs = _now().millisecondsSinceEpoch;
    var partners = <OnlineSeat>[];
    await store.transaction('queue/$maxPlayers', (current) {
      final queue = Map<String, dynamic>.of(asStringMap(current));
      queue.remove(uid);
      final fresh = queue.entries
          .where((e) => nowMs - ((asStringMap(e.value)['at'] as num?)?.toInt() ?? 0) < 120000)
          .toList()
        ..sort((a, b) => ((asStringMap(a.value)['at'] as num).toInt()).compareTo((asStringMap(b.value)['at'] as num).toInt()));
      if (fresh.length >= maxPlayers - 1) {
        partners = [
          for (final (i, e) in fresh.take(maxPlayers - 1).indexed)
            OnlineSeat(seat: i + 1, uid: e.key, name: '${asStringMap(e.value)['name'] ?? 'Player'}', avatar: '${asStringMap(e.value)['avatar'] ?? '🙂'}', colorIndex: i + 1),
        ];
        for (final p in partners) {
          queue.remove(p.uid);
        }
        return queue;
      }
      return {...queue, uid: {'at': nowMs, 'name': name, 'avatar': avatar}};
    });
    if (partners.isEmpty) return const QuickMatchResult(status: 'queued');
    final room = await _create(maxPlayers: maxPlayers, quick: true, extra: partners);
    final started = await _mutate(room.id, (r) => RoomLogic.startNow(r, now: _now()));
    return QuickMatchResult(status: 'matched', roomId: started.id);
  }

  @override
  Future<void> leaveQueue() => store.update({for (final n in [2, 3, 4]) 'queue/$n/$uid': null});

  @override
  Future<String?> currentRoomId() async => (await store.read('users_rooms/$uid')) as String?;

  @override
  Stream<OnlineRoom?> watchRoom(String roomId) => store.watch('rooms/$roomId').map((v) => v == null ? null : OnlineRoom.fromMap(roomId, v));

  @override
  Stream<String?> watchMyRoomId(String user) => store.watch('users_rooms/$user').map((v) => v as String?);

  @override
  Future<void> setPresence(String roomId, String user, bool online) async {
    if (online) {
      await store.onDisconnectWrite('rooms/$roomId/presence/$user', false);
      await store.write('rooms/$roomId/presence/$user', true);
    } else {
      await store.write('rooms/$roomId/presence/$user', false);
    }
  }

  @override
  Future<void> sendCheer(String roomId, Cheer cheer) => store.push('rooms/$roomId/cheers', cheer.toMap());

  @override
  Stream<Cheer> watchCheers(String roomId) {
    final since = _now().millisecondsSinceEpoch - 5000;
    return store
        .watchChildAdded('rooms/$roomId/cheers', orderBy: 'at', startAt: since)
        .map((e) => Cheer.fromMap(e.$1, asStringMap(e.$2)));
  }
}
