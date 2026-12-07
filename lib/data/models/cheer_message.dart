/// Quick messages players can send during a game. Ten by default; the
/// player can edit them in Settings → Cheer messages.
class CheerMessages {
  CheerMessages._();

  static const int count = 10;
  static const int maxLength = 40;

  static const List<String> defaults = [
    'Good luck! 🍀',
    'Nice roll! 🎲',
    'Oh no, a snake! 🐍',
    'Up the ladder! 🪜',
    'You can do it! 💪',
    'So close! 😬',
    'Lucky six! 6️⃣',
    'Catch me if you can! 🏃',
    'Well played! 👏',
    "Let's go! 🚀",
  ];

  /// Cleans an edited list: trims, caps length, drops blanks, keeps exactly
  /// [count] entries by padding with defaults.
  static List<String> normalize(List<String> input) {
    final out = <String>[];
    for (final raw in input) {
      final t = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.isEmpty) continue;
      out.add(t.length > maxLength ? t.substring(0, maxLength) : t);
      if (out.length == count) break;
    }
    for (var i = 0; out.length < count; i++) {
      final d = defaults[i % defaults.length];
      if (!out.contains(d)) out.add(d);
      if (i > count * 2) break;
    }
    return List.unmodifiable(out.take(count));
  }

  /// Text suitable for speech: emoji and symbols removed.
  static String spoken(String text) {
    final cleaned = text
        .replaceAll(RegExp(r'[\u{1F000}-\u{1FFFF}]', unicode: true), '')
        .replaceAll(RegExp(r'[\u{2600}-\u{27BF}]', unicode: true), '')
        .replaceAll(RegExp(r'[\u{FE00}-\u{FE0F}\u{20E3}]', unicode: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned;
  }
}

/// A cheer that was sent in a game.
class Cheer {
  const Cheer({
    required this.id,
    required this.playerIndex,
    required this.playerName,
    required this.avatar,
    required this.colorIndex,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final int playerIndex;
  final String playerName;
  final String avatar;
  final int colorIndex;
  final String text;
  final DateTime sentAt;

  Map<String, dynamic> toMap() => {
        'seat': playerIndex,
        'name': playerName,
        'avatar': avatar,
        'colorIndex': colorIndex,
        'text': text,
        'at': sentAt.millisecondsSinceEpoch,
      };

  factory Cheer.fromMap(String id, Map<String, dynamic> m) => Cheer(
        id: id,
        playerIndex: (m['seat'] as num?)?.toInt() ?? 0,
        playerName: (m['name'] as String?) ?? 'Player',
        avatar: (m['avatar'] as String?) ?? '🙂',
        colorIndex: (m['colorIndex'] as num?)?.toInt() ?? 0,
        text: (m['text'] as String?) ?? '',
        sentAt: DateTime.fromMillisecondsSinceEpoch((m['at'] as num?)?.toInt() ?? 0),
      );
}
