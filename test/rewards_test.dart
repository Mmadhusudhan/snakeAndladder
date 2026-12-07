import 'package:flutter_test/flutter_test.dart';
import 'package:snakes_ladders/data/models/app_user.dart';
import 'package:snakes_ladders/data/models/rewards.dart';
import 'package:snakes_ladders/data/repositories/profile_repository.dart';

void main() {
  group('Rewards', () {
    test('streak continues on consecutive days and resets after a gap', () {
      final d1 = DateTime.utc(2026, 12, 7);
      expect(Rewards.nextStreakDay(null, 0, d1), 1);
      expect(Rewards.nextStreakDay(Rewards.dayKey(d1), 1, d1.add(const Duration(days: 1))), 2);
      expect(Rewards.nextStreakDay(Rewards.dayKey(d1), 7, d1.add(const Duration(days: 1))), 1); // wraps after day 7
      expect(Rewards.nextStreakDay(Rewards.dayKey(d1), 3, d1.add(const Duration(days: 2))), 1); // missed a day
      expect(Rewards.canClaim(Rewards.dayKey(d1), d1), isFalse);
      expect(Rewards.canClaim(Rewards.dayKey(d1), d1.add(const Duration(days: 1))), isTrue);
      expect(Rewards.coinsForDay(7), 100);
    });

    test('referral codes are stable, 6 chars and differ per uid', () {
      final a = Rewards.referralCodeFor('uid-a');
      expect(a, hasLength(6));
      expect(a, Rewards.referralCodeFor('uid-a'));
      expect(a, isNot(Rewards.referralCodeFor('uid-b')));
      expect(RegExp(r'^[A-Z2-9]{6}$').hasMatch(a), isTrue);
    });
  });

  group('InMemoryProfileRepository rewards', () {
    test('daily claim once per day, streak and coins grow', () async {
      final repo = InMemoryProfileRepository();
      const user = AppUser(uid: 'u1', isGuest: true);
      await repo.ensureProfile(user);
      final day1 = DateTime.utc(2026, 12, 7, 9);
      expect(await repo.claimDailyReward('u1', now: day1), 10);
      expect(await repo.claimDailyReward('u1', now: day1.add(const Duration(hours: 5))), isNull);
      expect(await repo.claimDailyReward('u1', now: day1.add(const Duration(days: 1))), 20);
      final p = await repo.watchProfile('u1').first;
      expect(p!.coins, 30);
      expect(p.dailyStreak, 2);
      expect(p.referralCode, Rewards.referralCodeFor('u1'));
    });

    test('redeeming a friend code pays both; own/used/bad codes are rejected', () async {
      final repo = InMemoryProfileRepository();
      await repo.ensureProfile(const AppUser(uid: 'ann', isGuest: true));
      await repo.ensureProfile(const AppUser(uid: 'ben', isGuest: true));
      final annCode = (await repo.watchProfile('ann').first)!.referralCode!;
      await expectLater(repo.redeemReferral('ann', annCode), throwsA(isA<ReferralException>().having((e) => e.reason, 'reason', 'self')));
      await expectLater(repo.redeemReferral('ben', 'ZZZZZZ'), throwsA(isA<ReferralException>().having((e) => e.reason, 'reason', 'invalid')));
      await repo.redeemReferral('ben', annCode.toLowerCase());
      expect((await repo.watchProfile('ben').first)!.coins, Rewards.referralBonus);
      expect((await repo.watchProfile('ben').first)!.referredBy, annCode);
      expect((await repo.watchProfile('ann').first)!.coins, Rewards.referralBonus);
      expect((await repo.watchProfile('ann').first)!.referralCount, 1);
      await expectLater(repo.redeemReferral('ben', annCode), throwsA(isA<ReferralException>().having((e) => e.reason, 'reason', 'already')));
    });
  });
}
