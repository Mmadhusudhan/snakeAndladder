// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SNAKES & LADDERS';

  @override
  String editionOf(String world) {
    return '$world Edition';
  }

  @override
  String get playVsComputer => 'Play vs Computer';

  @override
  String get playVsComputerSub => 'You against up to 3 bots';

  @override
  String get localMultiplayer => 'Local Multiplayer';

  @override
  String get localMultiplayerSub => '2 - 4 players on one device';

  @override
  String get playOnline => 'Play Online';

  @override
  String get playOnlineSub => 'Quick match or private room with a code';

  @override
  String get practice => 'Practice';

  @override
  String get practiceSub => 'Relaxed rules, no exact roll needed';

  @override
  String get howToPlay => 'How to play';

  @override
  String get settings => 'Settings';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get profile => 'Profile';

  @override
  String get worldJungle => 'Jungle';

  @override
  String get worldSnow => 'Snow';

  @override
  String get worldDesert => 'Desert';

  @override
  String get worldRain => 'Rain';

  @override
  String get worldWater => 'Water';

  @override
  String get players => 'Players';

  @override
  String nPlayers(int n) {
    return '$n players';
  }

  @override
  String get computerStrength => 'Computer strength';

  @override
  String get easy => 'Easy';

  @override
  String get normal => 'Normal';

  @override
  String get hard => 'Hard';

  @override
  String get rules => 'Rules';

  @override
  String get exactRollToWin => 'Exact roll to win';

  @override
  String get exactRollToWinSub => 'Overshooting 100 wastes the turn';

  @override
  String get extraTurnOnSix => 'Extra turn on six';

  @override
  String get threeSixesForfeit => 'Three sixes forfeit the turn';

  @override
  String get turnTimer => 'Turn timer';

  @override
  String get off => 'Off';

  @override
  String secondsShort(int n) {
    return '${n}s';
  }

  @override
  String get duelOnSameCell => 'Duel on the same cell';

  @override
  String get duelOnSameCellSub =>
      'Land on a player: both roll, loser goes back to start';

  @override
  String get needSixToStart => 'Need a six to start';

  @override
  String get mysteryCells => 'Mystery cells';

  @override
  String get mysteryCellsSub =>
      'Hidden surprises: shield, extra roll, rocket boost, freeze';

  @override
  String get startGame => 'START GAME';

  @override
  String get playerName => 'Player name';

  @override
  String get chooseAvatar => 'Choose avatar';

  @override
  String computerLabel(String level) {
    return 'Computer · $level';
  }

  @override
  String get roll => 'ROLL';

  @override
  String get rollForThem => 'ROLL FOR THEM';

  @override
  String get yourTurn => 'Your turn';

  @override
  String whoseTurn(String name) {
    return '$name\'s turn';
  }

  @override
  String rollTheDice(String name) {
    return '$name\'s turn — roll the dice!';
  }

  @override
  String get yourTurnRoll => 'Your turn — roll the dice!';

  @override
  String isRolling(String name) {
    return '$name is rolling…';
  }

  @override
  String get youAreRolling => 'You are rolling…';

  @override
  String isThinking(String name) {
    return '$name is thinking…';
  }

  @override
  String get rollToStart => 'Roll to start the race!';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get restart => 'Restart';

  @override
  String get quitToHome => 'Quit to home';

  @override
  String get leave => 'Leave';

  @override
  String get stay => 'Stay';

  @override
  String get leaveGameQ => 'Leave the game?';

  @override
  String get leaveGameBody =>
      'Leaving counts as a loss and the others play on.';

  @override
  String get sendCheer => 'Send a cheer';

  @override
  String get editCheersHint => 'Edit these in Settings → Cheer messages';

  @override
  String get waiting => 'Waiting';

  @override
  String get thinking => 'Thinking…';

  @override
  String get winnerTag => '🏆 Winner';

  @override
  String get cell => 'cell';

  @override
  String get start => 'Start';

  @override
  String get finish => 'Finish';

  @override
  String winsExcl(String name) {
    return '$name wins!';
  }

  @override
  String get gameOver => 'Game over';

  @override
  String turnsAndTime(int turns, String time) {
    return '$turns turns · $time';
  }

  @override
  String get playAgain => 'PLAY AGAIN';

  @override
  String get playersBtn => 'Players';

  @override
  String get home => 'Home';

  @override
  String get audio => 'Audio';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get soundEffectsSub => 'Dice, snakes, ladders, wins';

  @override
  String get music => 'Music';

  @override
  String get musicSub => 'Jungle groove in the background';

  @override
  String get announcerVoice => 'Announcer voice';

  @override
  String get announcerVoiceSub => 'Reads cheers and big moments aloud';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationSub => 'Haptic feedback on moves';

  @override
  String get world => 'World';

  @override
  String get appearance => 'Appearance';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get help => 'Help';

  @override
  String get cheerMessages => 'Cheer messages';

  @override
  String get cheerMessagesSub => 'Edit the 10 quick messages';

  @override
  String get replayIntro => 'Replay the intro';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String versionLine(String v) {
    return 'Snakes & Ladders · v$v';
  }

  @override
  String get welcome => 'Welcome to the jungle';

  @override
  String get signInHint =>
      'Sign in to keep your stats and climb the leaderboard.';

  @override
  String get offlineHint =>
      'Playing offline: stats stay on this device until Firebase is set up.';

  @override
  String get continueWithGoogle => 'CONTINUE WITH GOOGLE';

  @override
  String get guest => 'Guest';

  @override
  String get playAsGuest => 'PLAY AS GUEST';

  @override
  String get playOffline => 'PLAY OFFLINE';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'NEXT';

  @override
  String get letsPlay => 'LET\'S PLAY';

  @override
  String get ob1Title => 'Roll & race';

  @override
  String get ob1Body =>
      'Tap the dice on your turn and race your token from 1 to 100. Roll a six and you go again!';

  @override
  String get ob2Title => 'Climb ladders';

  @override
  String get ob2Body =>
      'Land at the foot of a ladder to climb straight up. Land on a snake\'s head and it swallows you down to its tail.';

  @override
  String get ob3Title => 'Play anyone';

  @override
  String get ob3Body =>
      'Beat the jungle bots, pass the phone around, or play online with friends using a room code.';

  @override
  String get yourName => 'Your name';

  @override
  String get displayName => 'Display name';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'SAVE';

  @override
  String get games => 'Games';

  @override
  String get winsLabel => 'Wins';

  @override
  String get winRate => 'Win rate';

  @override
  String get rating => 'Rating';

  @override
  String get streak => 'Streak';

  @override
  String get bestWin => 'Best win';

  @override
  String turnsN(int n) {
    return '$n turns';
  }

  @override
  String get ladders => 'Ladders';

  @override
  String get snakes => 'Snakes';

  @override
  String get coins => 'Coins';

  @override
  String get gameHistory => 'Game history';

  @override
  String get linkGoogle => 'LINK GOOGLE ACCOUNT';

  @override
  String get signOut => 'Sign out';

  @override
  String get offlineGuest => 'Offline guest';

  @override
  String get guestAccount => 'Guest account';

  @override
  String get signedIn => 'Signed in';

  @override
  String get referral => 'Invite friends';

  @override
  String get yourReferralCode => 'Your referral code';

  @override
  String get shareCode => 'Share';

  @override
  String get copied => 'Copied';

  @override
  String get enterFriendCode => 'Friend\'s code';

  @override
  String get redeem => 'REDEEM';

  @override
  String referralRedeemed(int n) {
    return 'Code accepted! You both earned $n coins.';
  }

  @override
  String get referralInvalid => 'That code doesn\'t exist.';

  @override
  String get referralSelf => 'You can\'t use your own code.';

  @override
  String get referralAlready => 'You already used a referral code.';

  @override
  String referralShareText(String code) {
    return 'Play Snakes & Ladders with me! Use my code $code for bonus coins.';
  }

  @override
  String get dailyRewards => 'Daily rewards';

  @override
  String get claim => 'CLAIM';

  @override
  String get claimed => 'Claimed';

  @override
  String get comeBackTomorrow => 'Come back tomorrow for more!';

  @override
  String dayN(int n) {
    return 'Day $n';
  }

  @override
  String streakDays(int n) {
    return '$n-day streak';
  }

  @override
  String coinsN(int n) {
    return '$n coins';
  }

  @override
  String rewardClaimed(int n, int day) {
    return '+$n coins! Day $day of 7.';
  }

  @override
  String get playOnlineTitle => 'PLAY ONLINE';

  @override
  String get tableSize => 'Table size';

  @override
  String get quickMatch => 'QUICK MATCH';

  @override
  String get createPrivateRoom => 'CREATE PRIVATE ROOM';

  @override
  String get joinWithCode => 'Join with code';

  @override
  String get join => 'JOIN';

  @override
  String lookingFor(int n) {
    return 'Looking for $n players…';
  }

  @override
  String get enterCode6 => 'Enter the 6-character code';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get shareWithFriends => 'Share it with friends to join';

  @override
  String playersCount(int a, int b) {
    return 'Players $a/$b';
  }

  @override
  String get host => 'Host';

  @override
  String get ready => 'Ready';

  @override
  String get you => 'You';

  @override
  String get waitingForPlayer => 'Waiting for player…';

  @override
  String get waitingForHost => 'Waiting for the host to start…';

  @override
  String get waitingForPlayers => 'WAITING FOR PLAYERS';

  @override
  String get leaveRoom => 'Leave room';

  @override
  String get roomGone => 'This room no longer exists.';

  @override
  String get gameInProgress => 'You have a game in progress';

  @override
  String get tapToRejoin => 'Tap to rejoin';

  @override
  String get offlineSimulation =>
      'Offline simulation: opponents are bots on this device.';

  @override
  String roomLabel(String code) {
    return 'Room $code';
  }

  @override
  String get onlineMatch => 'ONLINE MATCH';

  @override
  String get allTime => 'All time';

  @override
  String get thisWeek => 'This week';

  @override
  String get offlineLeaderboard =>
      'Offline: showing players on this device only.';

  @override
  String get noRankedGames => 'No ranked games yet.';

  @override
  String winsGames(int wins, int games) {
    return '$wins wins · $games games';
  }

  @override
  String get history => 'History';

  @override
  String get noGames => 'No games yet. Go roll some dice!';

  @override
  String get youWon => '🏆 You won';

  @override
  String beatYou(String name) {
    return '$name beat you';
  }

  @override
  String wonBy(String name) {
    return '$name won';
  }

  @override
  String get vsComputerLabel => 'vs Computer';

  @override
  String get passAndPlay => 'Pass & play';

  @override
  String get practiceLabel => 'Practice';

  @override
  String get onlineLabel => 'Online';

  @override
  String mysteryShield(String name) {
    return '🛡️ $name found a shield! The next snake can\'t bite.';
  }

  @override
  String mysteryShieldUsed(String name) {
    return '🛡️ Shield! $name shrugs off the snake.';
  }

  @override
  String mysteryExtra(String name) {
    return '🎲 $name found an extra roll!';
  }

  @override
  String mysteryBoost(String name) {
    return '🚀 Rocket boost! $name zooms ahead 5 cells.';
  }

  @override
  String mysteryFreeze(String name, String other) {
    return '❄️ $name froze $other! They miss a turn.';
  }

  @override
  String frozenSkip(String name) {
    return '❄️ $name is frozen and misses this turn.';
  }

  @override
  String get mysteryCellsOn => 'Mystery cells are on';

  @override
  String get privacyBody =>
      'We only store what the game needs: your account id, display name, avatar, match history, statistics, coins, referral and daily-reward progress, and live room data while you play online. Guests get an anonymous account; offline play keeps everything on your device. We do not sell data or show third-party ads. Data lives in Google Firebase for project car-game-e403f. You can change your name and avatar in Profile, sign out at any time, and ask for deletion via the contact below.';
}
