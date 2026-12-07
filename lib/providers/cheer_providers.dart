import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/cheer_message.dart';
import '../features/game/models/player.dart';
import 'settings_providers.dart';

/// The latest cheer shown in a local (same-device) game. Online games get
/// theirs from the room stream instead.
class LocalCheerFeed extends Notifier<Cheer?> {
  int _seq = 0;

  @override
  Cheer? build() => null;

  /// Shows [text] from [player] and reads it aloud.
  void send(int playerIndex, Player player, String text) {
    final cheer = Cheer(
      id: 'local-${_seq++}',
      playerIndex: playerIndex,
      playerName: player.name,
      avatar: player.avatar,
      colorIndex: player.colorIndex,
      text: text,
      sentAt: DateTime.now(),
    );
    state = cheer;
    ref.read(voiceServiceProvider).speak(CheerMessages.spoken(text));
  }

  void clear() => state = null;
}

final localCheerFeedProvider = NotifierProvider.autoDispose<LocalCheerFeed, Cheer?>(LocalCheerFeed.new);
