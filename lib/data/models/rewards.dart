/// Daily reward ladder and referral economics.
class Rewards {
  Rewards._();

  /// Coins for day 1..7 of a streak; day 8 wraps to day 1.
  static const List<int> daily = [10, 20, 30, 40, 50, 75, 100];
  static const int referralBonus = 50;

  /// Calendar day key in UTC, e.g. 2026-12-07.
  static String dayKey(DateTime d) {
    final u = d.toUtc();
    return '${u.year}-${u.month.toString().padLeft(2, '0')}-${u.day.toString().padLeft(2, '0')}';
  }

  static DateTime _parseDay(String key) {
    final p = key.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2]);
  }

  /// Whether a claim is available today given the last claim day.
  static bool canClaim(String? lastClaimDay, DateTime now) => lastClaimDay != dayKey(now);

  /// Streak day (1..7) the next claim counts as: continues if the last claim
  /// was yesterday, restarts at 1 if a day was missed.
  static int nextStreakDay(String? lastClaimDay, int currentStreak, DateTime now) {
    if (lastClaimDay == null) return 1;
    final last = _parseDay(lastClaimDay);
    final today = _parseDay(dayKey(now));
    final gap = today.difference(last).inDays;
    if (gap == 1) return currentStreak % 7 + 1;
    return 1;
  }

  static int coinsForDay(int day) => daily[(day - 1).clamp(0, daily.length - 1)];

  /// Six-character referral code derived from the uid (stable, shareable).
  static String referralCodeFor(String uid) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var h = 0x811C9DC5;
    for (final c in uid.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
    }
    final out = StringBuffer();
    var v = h;
    for (var i = 0; i < 6; i++) {
      out.write(alphabet[v % alphabet.length]);
      v = (v ~/ alphabet.length) ^ (h >> (i * 3));
    }
    return out.toString();
  }
}
