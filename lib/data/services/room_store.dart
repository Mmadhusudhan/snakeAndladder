import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

/// Minimal key-value tree the room service needs, so rooms can run on the
/// Realtime Database in production and on an in-memory tree in tests.
abstract class RoomStore {
  Future<Object?> read(String path);

  /// Writes [value] at [path]; null deletes.
  Future<void> write(String path, Object? value);

  /// Atomic multi-path update. Keys are paths from the root.
  Future<void> update(Map<String, Object?> values);

  /// Runs [fn] atomically on the value at [path]. Returning
  /// [RoomStore.abort] leaves the data unchanged and makes this throw
  /// [StateError] with the message set via [abortWith].
  Future<Object?> transaction(String path, Object? Function(Object? current) fn);

  Stream<Object?> watch(String path);

  Future<String> push(String path, Map<String, Object?> value);

  Stream<(String, Object?)> watchChildAdded(String path, {required String orderBy, int? startAt});

  Future<void> onDisconnectWrite(String path, Object? value);

  static const Object abort = _Abort();

  /// Records why a transaction aborted; read by [transaction] to throw.
  static String? abortReason;

  static Object abortWith(String reason) {
    abortReason = reason;
    return abort;
  }
}

class _Abort {
  const _Abort();
}

/// Production store on Firebase Realtime Database.
class FirebaseRoomStore implements RoomStore {
  FirebaseRoomStore({FirebaseDatabase? database}) : _db = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _db;

  @override
  Future<Object?> read(String path) async => (await _db.ref(path).get()).value;

  @override
  Future<void> write(String path, Object? value) => _db.ref(path).set(value);

  @override
  Future<void> update(Map<String, Object?> values) => _db.ref().update(values);

  @override
  Future<Object?> transaction(String path, Object? Function(Object? current) fn) async {
    RoomStore.abortReason = null;
    final result = await _db.ref(path).runTransaction((current) {
      final next = fn(current);
      if (identical(next, RoomStore.abort)) return Transaction.abort();
      return Transaction.success(next);
    });
    if (!result.committed) throw StateError(RoomStore.abortReason ?? 'Could not update the room, try again');
    return result.snapshot.value;
  }

  @override
  Stream<Object?> watch(String path) => _db.ref(path).onValue.map((e) => e.snapshot.value);

  @override
  Future<String> push(String path, Map<String, Object?> value) async {
    final ref = _db.ref(path).push();
    await ref.set(value);
    return ref.key ?? '';
  }

  @override
  Stream<(String, Object?)> watchChildAdded(String path, {required String orderBy, int? startAt}) {
    Query q = _db.ref(path).orderByChild(orderBy);
    if (startAt != null) q = q.startAt(startAt);
    return q.onChildAdded.map((e) => (e.snapshot.key ?? '', e.snapshot.value));
  }

  @override
  Future<void> onDisconnectWrite(String path, Object? value) => _db.ref(path).onDisconnect().set(value);
}

/// In-memory store with the same semantics (tests, previews).
class MemoryRoomStore implements RoomStore {
  final Map<String, Object?> _root = {};
  final _changes = StreamController<String>.broadcast();
  int _pushSeq = 0;

  List<String> _parts(String path) => path.split('/').where((p) => p.isNotEmpty).toList();

  Object? _get(List<String> parts) {
    Object? node = _root;
    for (final p in parts) {
      if (node is Map && node.containsKey(p)) {
        node = node[p];
      } else {
        return null;
      }
    }
    return _clone(node);
  }

  void _set(List<String> parts, Object? value) {
    if (parts.isEmpty) {
      _root
        ..clear()
        ..addAll((value as Map?)?.cast<String, Object?>() ?? {});
      return;
    }
    Map<String, Object?> node = _root;
    for (final p in parts.sublist(0, parts.length - 1)) {
      final next = node[p];
      if (next is Map<String, Object?>) {
        node = next;
      } else {
        final created = <String, Object?>{};
        node[p] = created;
        node = created;
      }
    }
    if (value == null) {
      node.remove(parts.last);
    } else {
      node[parts.last] = _clone(value);
    }
  }

  static Object? _clone(Object? v) {
    if (v is Map) return {for (final e in v.entries) '${e.key}': _clone(e.value)};
    if (v is List) return [for (final x in v) _clone(x)];
    return v;
  }

  Map<String, Object?> get snapshot => _clone(_root) as Map<String, Object?>;

  @override
  Future<Object?> read(String path) async => _get(_parts(path));

  @override
  Future<void> write(String path, Object? value) async {
    _set(_parts(path), value);
    _changes.add(path);
  }

  @override
  Future<void> update(Map<String, Object?> values) async {
    for (final e in values.entries) {
      _set(_parts(e.key), e.value);
    }
    for (final k in values.keys) {
      _changes.add(k);
    }
  }

  @override
  Future<Object?> transaction(String path, Object? Function(Object? current) fn) async {
    RoomStore.abortReason = null;
    final next = fn(_get(_parts(path)));
    if (identical(next, RoomStore.abort)) throw StateError(RoomStore.abortReason ?? 'Transaction aborted');
    _set(_parts(path), next);
    _changes.add(path);
    return _get(_parts(path));
  }

  @override
  Stream<Object?> watch(String path) async* {
    yield _get(_parts(path));
    yield* _changes.stream.where((p) => p.startsWith(path) || path.startsWith(p)).map((_) => _get(_parts(path)));
  }

  @override
  Future<String> push(String path, Map<String, Object?> value) async {
    final key = 'k${(_pushSeq++).toString().padLeft(6, '0')}';
    _set([..._parts(path), key], value);
    _changes.add('$path/$key');
    return key;
  }

  @override
  Stream<(String, Object?)> watchChildAdded(String path, {required String orderBy, int? startAt}) {
    final seen = <String>{};
    final existing = _get(_parts(path));
    if (existing is Map) seen.addAll(existing.keys.map((k) => '$k'));
    return _changes.stream.where((p) => p.startsWith('$path/')).map((p) {
      final key = p.substring(path.length + 1).split('/').first;
      return (key, _get([..._parts(path), key]));
    }).where((e) {
      if (seen.contains(e.$1)) return false;
      seen.add(e.$1);
      final v = e.$2;
      if (startAt != null && v is Map) {
        final at = v[orderBy];
        if (at is num && at < startAt) return false;
      }
      return true;
    });
  }

  @override
  Future<void> onDisconnectWrite(String path, Object? value) async {}

  void dispose() => _changes.close();
}
