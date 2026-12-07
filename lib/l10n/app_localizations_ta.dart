// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'பாம்பும் ஏணியும்';

  @override
  String editionOf(String world) {
    return '$world பதிப்பு';
  }

  @override
  String get playVsComputer => 'கணினியுடன் விளையாடு';

  @override
  String get playVsComputerSub => 'நீங்கள் vs 3 போட்கள் வரை';

  @override
  String get localMultiplayer => 'ஒரே போனில் பலர்';

  @override
  String get localMultiplayerSub => 'ஒரே சாதனத்தில் 2 - 4 வீரர்கள்';

  @override
  String get playOnline => 'ஆன்லைனில் விளையாடு';

  @override
  String get playOnlineSub => 'விரைவு போட்டி அல்லது குறியீட்டுடன் தனி அறை';

  @override
  String get practice => 'பயிற்சி';

  @override
  String get practiceSub => 'எளிய விதிகள், சரியான எண் தேவையில்லை';

  @override
  String get howToPlay => 'எப்படி விளையாடுவது';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get leaderboard => 'லீடர்போர்டு';

  @override
  String get profile => 'சுயவிவரம்';

  @override
  String get worldJungle => 'காடு';

  @override
  String get worldSnow => 'பனி';

  @override
  String get worldDesert => 'பாலைவனம்';

  @override
  String get worldRain => 'மழை';

  @override
  String get worldWater => 'நீர்';

  @override
  String get players => 'வீரர்கள்';

  @override
  String nPlayers(int n) {
    return '$n வீரர்கள்';
  }

  @override
  String get computerStrength => 'கணினி வலிமை';

  @override
  String get easy => 'எளிது';

  @override
  String get normal => 'சாதாரணம்';

  @override
  String get hard => 'கடினம்';

  @override
  String get rules => 'விதிகள்';

  @override
  String get exactRollToWin => 'வெல்ல சரியான எண்';

  @override
  String get exactRollToWinSub => '100-ஐ தாண்டினால் முறை வீண்';

  @override
  String get extraTurnOnSix => 'ஆறு வந்தால் மீண்டும் முறை';

  @override
  String get threeSixesForfeit => 'தொடர்ந்து மூன்று ஆறு வந்தால் முறை ரத்து';

  @override
  String get turnTimer => 'முறை நேரக்கணக்கு';

  @override
  String get off => 'அணை';

  @override
  String secondsShort(int n) {
    return '$nவி';
  }

  @override
  String get duelOnSameCell => 'ஒரே கட்டத்தில் சண்டை';

  @override
  String get duelOnSameCellSub =>
      'வீரர் மீது இறங்கினால்: இருவரும் பகடை உருட்ட, தோற்றவர் தொடக்கத்திற்கு';

  @override
  String get needSixToStart => 'தொடங்க ஆறு தேவை';

  @override
  String get mysteryCells => 'மர்மக் கட்டங்கள்';

  @override
  String get mysteryCellsSub =>
      'மறைந்த ஆச்சரியங்கள்: கவசம், கூடுதல் முறை, ராக்கெட், உறைவு';

  @override
  String get startGame => 'விளையாட்டைத் தொடங்கு';

  @override
  String get playerName => 'வீரர் பெயர்';

  @override
  String get chooseAvatar => 'அவதாரம் தேர்வு';

  @override
  String computerLabel(String level) {
    return 'கணினி · $level';
  }

  @override
  String get roll => 'பகடை உருட்டு';

  @override
  String get rollForThem => 'அவருக்காக உருட்டு';

  @override
  String get yourTurn => 'உங்கள் முறை';

  @override
  String whoseTurn(String name) {
    return '$name முறை';
  }

  @override
  String rollTheDice(String name) {
    return '$name முறை — பகடை உருட்டுங்கள்!';
  }

  @override
  String get yourTurnRoll => 'உங்கள் முறை — பகடை உருட்டுங்கள்!';

  @override
  String isRolling(String name) {
    return '$name உருட்டுகிறார்…';
  }

  @override
  String get youAreRolling => 'நீங்கள் உருட்டுகிறீர்கள்…';

  @override
  String isThinking(String name) {
    return '$name யோசிக்கிறார்…';
  }

  @override
  String get rollToStart => 'பந்தயத்தைத் தொடங்க பகடை உருட்டுங்கள்!';

  @override
  String get paused => 'இடைநிறுத்தம்';

  @override
  String get resume => 'தொடர்';

  @override
  String get restart => 'மீண்டும் தொடங்கு';

  @override
  String get quitToHome => 'முகப்புக்கு செல்';

  @override
  String get leave => 'வெளியேறு';

  @override
  String get stay => 'இரு';

  @override
  String get leaveGameQ => 'விளையாட்டை விட்டு வெளியேறவா?';

  @override
  String get leaveGameBody =>
      'வெளியேறினால் தோல்வியாகக் கணக்கிடப்படும், மற்றவர்கள் தொடர்வார்கள்.';

  @override
  String get sendCheer => 'உற்சாகம் அனுப்பு';

  @override
  String get editCheersHint =>
      'இவற்றை அமைப்புகள் → உற்சாகச் செய்திகளில் மாற்றலாம்';

  @override
  String get waiting => 'காத்திருப்பு';

  @override
  String get thinking => 'யோசிக்கிறார்…';

  @override
  String get winnerTag => '🏆 வெற்றியாளர்';

  @override
  String get cell => 'கட்டம்';

  @override
  String get start => 'தொடக்கம்';

  @override
  String get finish => 'முடிவு';

  @override
  String winsExcl(String name) {
    return '$name வென்றார்!';
  }

  @override
  String get gameOver => 'விளையாட்டு முடிந்தது';

  @override
  String turnsAndTime(int turns, String time) {
    return '$turns முறைகள் · $time';
  }

  @override
  String get playAgain => 'மீண்டும் விளையாடு';

  @override
  String get playersBtn => 'வீரர்கள்';

  @override
  String get home => 'முகப்பு';

  @override
  String get audio => 'ஒலி';

  @override
  String get soundEffects => 'ஒலி விளைவுகள்';

  @override
  String get soundEffectsSub => 'பகடை, பாம்புகள், ஏணிகள், வெற்றிகள்';

  @override
  String get music => 'இசை';

  @override
  String get musicSub => 'பின்னணியில் காட்டு இசை';

  @override
  String get announcerVoice => 'அறிவிப்பாளர் குரல்';

  @override
  String get announcerVoiceSub =>
      'உற்சாகங்களையும் முக்கிய தருணங்களையும் படித்துக் காட்டும்';

  @override
  String get vibration => 'அதிர்வு';

  @override
  String get vibrationSub => 'நகர்வுகளுக்கு ஹாப்டிக் பின்னூட்டம்';

  @override
  String get world => 'உலகம்';

  @override
  String get appearance => 'தோற்றம்';

  @override
  String get system => 'சிஸ்டம்';

  @override
  String get light => 'வெளிர்';

  @override
  String get dark => 'இருள்';

  @override
  String get language => 'மொழி';

  @override
  String get help => 'உதவி';

  @override
  String get cheerMessages => 'உற்சாகச் செய்திகள்';

  @override
  String get cheerMessagesSub => '10 விரைவுச் செய்திகளை மாற்று';

  @override
  String get replayIntro => 'அறிமுகத்தை மீண்டும் பார்';

  @override
  String get privacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String versionLine(String v) {
    return 'பாம்பும் ஏணியும் · v$v';
  }

  @override
  String get welcome => 'காட்டிற்கு வரவேற்கிறோம்';

  @override
  String get signInHint =>
      'புள்ளிவிவரங்களைச் சேமிக்கவும் லீடர்போர்டில் ஏறவும் உள்நுழையுங்கள்.';

  @override
  String get offlineHint =>
      'ஆஃப்லைனில் விளையாடுகிறீர்கள்: Firebase அமையும் வரை புள்ளிவிவரங்கள் இந்தச் சாதனத்தில் இருக்கும்.';

  @override
  String get continueWithGoogle => 'Google மூலம் தொடர்';

  @override
  String get guest => 'விருந்தினர்';

  @override
  String get playAsGuest => 'விருந்தினராக விளையாடு';

  @override
  String get playOffline => 'ஆஃப்லைனில் விளையாடு';

  @override
  String get skip => 'தவிர்';

  @override
  String get next => 'அடுத்து';

  @override
  String get letsPlay => 'விளையாடுவோம்';

  @override
  String get ob1Title => 'உருட்டி ஓடு';

  @override
  String get ob1Body =>
      'உங்கள் முறையில் பகடையைத் தட்டி 1 முதல் 100 வரை ஓடுங்கள். ஆறு வந்தால் மீண்டும்!';

  @override
  String get ob2Title => 'ஏணிகளில் ஏறு';

  @override
  String get ob2Body =>
      'ஏணியின் அடியில் இறங்கினால் நேராக மேலே. பாம்பின் தலையில் இறங்கினால் அது வால் வரை விழுங்கும்.';

  @override
  String get ob3Title => 'யாருடனும் விளையாடு';

  @override
  String get ob3Body =>
      'காட்டு போட்களை வெல்லுங்கள், போனைச் சுழற்றுங்கள், அல்லது அறைக் குறியீட்டுடன் நண்பர்களுடன் ஆன்லைனில் விளையாடுங்கள்.';

  @override
  String get yourName => 'உங்கள் பெயர்';

  @override
  String get displayName => 'காட்சிப் பெயர்';

  @override
  String get cancel => 'ரத்து';

  @override
  String get save => 'சேமி';

  @override
  String get games => 'ஆட்டங்கள்';

  @override
  String get winsLabel => 'வெற்றிகள்';

  @override
  String get winRate => 'வெற்றி விகிதம்';

  @override
  String get rating => 'மதிப்பீடு';

  @override
  String get streak => 'தொடர்';

  @override
  String get bestWin => 'சிறந்த வெற்றி';

  @override
  String turnsN(int n) {
    return '$n முறைகள்';
  }

  @override
  String get ladders => 'ஏணிகள்';

  @override
  String get snakes => 'பாம்புகள்';

  @override
  String get coins => 'நாணயங்கள்';

  @override
  String get gameHistory => 'ஆட்ட வரலாறு';

  @override
  String get linkGoogle => 'Google கணக்கை இணை';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get offlineGuest => 'ஆஃப்லைன் விருந்தினர்';

  @override
  String get guestAccount => 'விருந்தினர் கணக்கு';

  @override
  String get signedIn => 'உள்நுழைந்தது';

  @override
  String get referral => 'நண்பர்களை அழை';

  @override
  String get yourReferralCode => 'உங்கள் பரிந்துரைக் குறியீடு';

  @override
  String get shareCode => 'பகிர்';

  @override
  String get copied => 'நகலெடுக்கப்பட்டது';

  @override
  String get enterFriendCode => 'நண்பரின் குறியீடு';

  @override
  String get redeem => 'பெறு';

  @override
  String referralRedeemed(int n) {
    return 'குறியீடு ஏற்கப்பட்டது! இருவருக்கும் $n நாணயங்கள்.';
  }

  @override
  String get referralInvalid => 'அந்தக் குறியீடு இல்லை.';

  @override
  String get referralSelf => 'உங்கள் சொந்தக் குறியீட்டைப் பயன்படுத்த முடியாது.';

  @override
  String get referralAlready =>
      'ஏற்கனவே பரிந்துரைக் குறியீட்டைப் பயன்படுத்திவிட்டீர்கள்.';

  @override
  String referralShareText(String code) {
    return 'என்னுடன் பாம்பும் ஏணியும் விளையாடு! போனஸ் நாணயங்களுக்கு என் குறியீடு $code பயன்படுத்து.';
  }

  @override
  String get dailyRewards => 'தினசரி பரிசுகள்';

  @override
  String get claim => 'பெறு';

  @override
  String get claimed => 'பெறப்பட்டது';

  @override
  String get comeBackTomorrow => 'மேலும் பெற நாளை வாருங்கள்!';

  @override
  String dayN(int n) {
    return 'நாள் $n';
  }

  @override
  String streakDays(int n) {
    return '$n நாள் தொடர்';
  }

  @override
  String coinsN(int n) {
    return '$n நாணயங்கள்';
  }

  @override
  String rewardClaimed(int n, int day) {
    return '+$n நாணயங்கள்! 7-இல் நாள் $day.';
  }

  @override
  String get playOnlineTitle => 'ஆன்லைனில் விளையாடு';

  @override
  String get tableSize => 'மேசை அளவு';

  @override
  String get quickMatch => 'விரைவு போட்டி';

  @override
  String get createPrivateRoom => 'தனி அறை உருவாக்கு';

  @override
  String get joinWithCode => 'குறியீட்டுடன் சேர்';

  @override
  String get join => 'சேர்';

  @override
  String lookingFor(int n) {
    return '$n வீரர்களைத் தேடுகிறது…';
  }

  @override
  String get enterCode6 => '6 எழுத்துக் குறியீட்டை உள்ளிடுங்கள்';

  @override
  String get inviteCode => 'அழைப்புக் குறியீடு';

  @override
  String get shareWithFriends => 'நண்பர்கள் சேர பகிருங்கள்';

  @override
  String playersCount(int a, int b) {
    return 'வீரர்கள் $a/$b';
  }

  @override
  String get host => 'ஹோஸ்ட்';

  @override
  String get ready => 'தயார்';

  @override
  String get you => 'நீங்கள்';

  @override
  String get waitingForPlayer => 'வீரருக்காகக் காத்திருப்பு…';

  @override
  String get waitingForHost => 'ஹோஸ்ட் தொடங்கக் காத்திருப்பு…';

  @override
  String get waitingForPlayers => 'வீரர்களுக்காகக் காத்திருப்பு';

  @override
  String get leaveRoom => 'அறையை விட்டு வெளியேறு';

  @override
  String get roomGone => 'இந்த அறை இனி இல்லை.';

  @override
  String get gameInProgress => 'உங்கள் ஆட்டம் ஒன்று நடைபெறுகிறது';

  @override
  String get tapToRejoin => 'மீண்டும் சேர தட்டுங்கள்';

  @override
  String get offlineSimulation =>
      'ஆஃப்லைன் உருவகப்படுத்தல்: எதிராளிகள் இந்தச் சாதனத்தின் போட்கள்.';

  @override
  String roomLabel(String code) {
    return 'அறை $code';
  }

  @override
  String get onlineMatch => 'ஆன்லைன் போட்டி';

  @override
  String get allTime => 'மொத்தம்';

  @override
  String get thisWeek => 'இந்த வாரம்';

  @override
  String get offlineLeaderboard => 'ஆஃப்லைன்: இந்தச் சாதன வீரர்கள் மட்டும்.';

  @override
  String get noRankedGames => 'இன்னும் தரவரிசை ஆட்டங்கள் இல்லை.';

  @override
  String winsGames(int wins, int games) {
    return '$wins வெற்றிகள் · $games ஆட்டங்கள்';
  }

  @override
  String get history => 'வரலாறு';

  @override
  String get noGames => 'இன்னும் ஆட்டங்கள் இல்லை. பகடை உருட்டுங்கள்!';

  @override
  String get youWon => '🏆 நீங்கள் வென்றீர்கள்';

  @override
  String beatYou(String name) {
    return '$name உங்களை வென்றார்';
  }

  @override
  String wonBy(String name) {
    return '$name வென்றார்';
  }

  @override
  String get vsComputerLabel => 'vs கணினி';

  @override
  String get passAndPlay => 'பாஸ் & பிளே';

  @override
  String get practiceLabel => 'பயிற்சி';

  @override
  String get onlineLabel => 'ஆன்லைன்';

  @override
  String mysteryShield(String name) {
    return '🛡️ $name கவசம் கண்டுபிடித்தார்! அடுத்த பாம்பு கடிக்காது.';
  }

  @override
  String mysteryShieldUsed(String name) {
    return '🛡️ கவசம்! $name பாம்பைத் தவிர்த்தார்.';
  }

  @override
  String mysteryExtra(String name) {
    return '🎲 $name கூடுதல் முறை பெற்றார்!';
  }

  @override
  String mysteryBoost(String name) {
    return '🚀 ராக்கெட்! $name 5 கட்டங்கள் முன்னே பறந்தார்.';
  }

  @override
  String mysteryFreeze(String name, String other) {
    return '❄️ $name $other-ஐ உறையவைத்தார்! ஒரு முறை தவறும்.';
  }

  @override
  String frozenSkip(String name) {
    return '❄️ $name உறைந்து இந்த முறையைத் தவறவிட்டார்.';
  }

  @override
  String get mysteryCellsOn => 'மர்மக் கட்டங்கள் இயக்கத்தில்';

  @override
  String get privacyBody =>
      'விளையாட்டுக்குத் தேவையானதை மட்டுமே சேமிக்கிறோம்: உங்கள் கணக்கு ஐடி, பெயர், அவதாரம், ஆட்ட வரலாறு, புள்ளிவிவரங்கள், நாணயங்கள், பரிந்துரை மற்றும் தினசரி பரிசு முன்னேற்றம், ஆன்லைனில் விளையாடும்போது நேரடி அறைத் தரவு. விருந்தினர்களுக்கு அநாமதேயக் கணக்கு; ஆஃப்லைன் ஆட்டம் அனைத்தையும் உங்கள் சாதனத்தில் வைக்கும். தரவை விற்பதில்லை, மூன்றாம் தரப்பு விளம்பரங்கள் இல்லை. தரவு Google Firebase திட்டம் car-game-e403f-இல் உள்ளது. சுயவிவரத்தில் பெயர், அவதாரத்தை மாற்றலாம், எப்போதும் வெளியேறலாம், கீழே உள்ள தொடர்பு மூலம் நீக்கக் கோரலாம்.';
}
