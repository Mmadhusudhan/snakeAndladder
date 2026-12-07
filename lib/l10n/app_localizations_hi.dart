// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'साँप और सीढ़ी';

  @override
  String editionOf(String world) {
    return '$world संस्करण';
  }

  @override
  String get playVsComputer => 'कंप्यूटर से खेलें';

  @override
  String get playVsComputerSub => 'आप बनाम 3 तक बॉट';

  @override
  String get localMultiplayer => 'एक फ़ोन पर मल्टीप्लेयर';

  @override
  String get localMultiplayerSub => 'एक ही डिवाइस पर 2 - 4 खिलाड़ी';

  @override
  String get playOnline => 'ऑनलाइन खेलें';

  @override
  String get playOnlineSub => 'क्विक मैच या कोड वाला प्राइवेट रूम';

  @override
  String get practice => 'अभ्यास';

  @override
  String get practiceSub => 'आसान नियम, सटीक अंक ज़रूरी नहीं';

  @override
  String get howToPlay => 'कैसे खेलें';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get leaderboard => 'लीडरबोर्ड';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get worldJungle => 'जंगल';

  @override
  String get worldSnow => 'बर्फ़';

  @override
  String get worldDesert => 'रेगिस्तान';

  @override
  String get worldRain => 'बारिश';

  @override
  String get worldWater => 'पानी';

  @override
  String get players => 'खिलाड़ी';

  @override
  String nPlayers(int n) {
    return '$n खिलाड़ी';
  }

  @override
  String get computerStrength => 'कंप्यूटर की ताकत';

  @override
  String get easy => 'आसान';

  @override
  String get normal => 'सामान्य';

  @override
  String get hard => 'कठिन';

  @override
  String get rules => 'नियम';

  @override
  String get exactRollToWin => 'जीतने के लिए सटीक अंक';

  @override
  String get exactRollToWinSub => '100 से आगे जाने पर चाल बेकार';

  @override
  String get extraTurnOnSix => 'छह पर एक और चाल';

  @override
  String get threeSixesForfeit => 'लगातार तीन छह पर चाल रद्द';

  @override
  String get turnTimer => 'चाल का टाइमर';

  @override
  String get off => 'बंद';

  @override
  String secondsShort(int n) {
    return '$nसे';
  }

  @override
  String get duelOnSameCell => 'एक ही खाने पर द्वंद्व';

  @override
  String get duelOnSameCellSub =>
      'किसी खिलाड़ी पर उतरें: दोनों पासा फेंकें, हारने वाला शुरुआत में';

  @override
  String get needSixToStart => 'शुरू करने के लिए छह चाहिए';

  @override
  String get mysteryCells => 'रहस्यमय खाने';

  @override
  String get mysteryCellsSub =>
      'छुपे सरप्राइज़: कवच, अतिरिक्त चाल, रॉकेट, फ्रीज़';

  @override
  String get startGame => 'खेल शुरू करें';

  @override
  String get playerName => 'खिलाड़ी का नाम';

  @override
  String get chooseAvatar => 'अवतार चुनें';

  @override
  String computerLabel(String level) {
    return 'कंप्यूटर · $level';
  }

  @override
  String get roll => 'पासा फेंकें';

  @override
  String get rollForThem => 'उनके लिए फेंकें';

  @override
  String get yourTurn => 'आपकी बारी';

  @override
  String whoseTurn(String name) {
    return '$name की बारी';
  }

  @override
  String rollTheDice(String name) {
    return '$name की बारी — पासा फेंकें!';
  }

  @override
  String get yourTurnRoll => 'आपकी बारी — पासा फेंकें!';

  @override
  String isRolling(String name) {
    return '$name पासा फेंक रहे हैं…';
  }

  @override
  String get youAreRolling => 'आप पासा फेंक रहे हैं…';

  @override
  String isThinking(String name) {
    return '$name सोच रहे हैं…';
  }

  @override
  String get rollToStart => 'दौड़ शुरू करने के लिए पासा फेंकें!';

  @override
  String get paused => 'रुका हुआ';

  @override
  String get resume => 'जारी रखें';

  @override
  String get restart => 'फिर से शुरू';

  @override
  String get quitToHome => 'होम पर जाएँ';

  @override
  String get leave => 'छोड़ें';

  @override
  String get stay => 'रुकें';

  @override
  String get leaveGameQ => 'खेल छोड़ें?';

  @override
  String get leaveGameBody => 'छोड़ना हार मानी जाएगी और बाकी खेलते रहेंगे।';

  @override
  String get sendCheer => 'चीयर भेजें';

  @override
  String get editCheersHint => 'इन्हें सेटिंग्स → चीयर संदेश में बदलें';

  @override
  String get waiting => 'प्रतीक्षा';

  @override
  String get thinking => 'सोच रहे हैं…';

  @override
  String get winnerTag => '🏆 विजेता';

  @override
  String get cell => 'खाना';

  @override
  String get start => 'शुरू';

  @override
  String get finish => 'अंत';

  @override
  String winsExcl(String name) {
    return '$name जीत गए!';
  }

  @override
  String get gameOver => 'खेल समाप्त';

  @override
  String turnsAndTime(int turns, String time) {
    return '$turns चालें · $time';
  }

  @override
  String get playAgain => 'फिर से खेलें';

  @override
  String get playersBtn => 'खिलाड़ी';

  @override
  String get home => 'होम';

  @override
  String get audio => 'ऑडियो';

  @override
  String get soundEffects => 'ध्वनि प्रभाव';

  @override
  String get soundEffectsSub => 'पासा, साँप, सीढ़ी, जीत';

  @override
  String get music => 'संगीत';

  @override
  String get musicSub => 'पीछे जंगल की धुन';

  @override
  String get announcerVoice => 'उद्घोषक की आवाज़';

  @override
  String get announcerVoiceSub => 'चीयर और बड़े पल बोलकर सुनाए';

  @override
  String get vibration => 'कंपन';

  @override
  String get vibrationSub => 'चालों पर हैप्टिक फ़ीडबैक';

  @override
  String get world => 'दुनिया';

  @override
  String get appearance => 'रूप';

  @override
  String get system => 'सिस्टम';

  @override
  String get light => 'हल्का';

  @override
  String get dark => 'गहरा';

  @override
  String get language => 'भाषा';

  @override
  String get help => 'मदद';

  @override
  String get cheerMessages => 'चीयर संदेश';

  @override
  String get cheerMessagesSub => '10 त्वरित संदेश बदलें';

  @override
  String get replayIntro => 'परिचय फिर देखें';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String versionLine(String v) {
    return 'साँप और सीढ़ी · v$v';
  }

  @override
  String get welcome => 'जंगल में स्वागत है';

  @override
  String get signInHint =>
      'अपने आँकड़े सहेजने और लीडरबोर्ड चढ़ने के लिए साइन इन करें।';

  @override
  String get offlineHint =>
      'ऑफ़लाइन खेल रहे हैं: Firebase सेट होने तक आँकड़े इसी डिवाइस पर रहेंगे।';

  @override
  String get continueWithGoogle => 'Google से जारी रखें';

  @override
  String get guest => 'अतिथि';

  @override
  String get playAsGuest => 'अतिथि के रूप में खेलें';

  @override
  String get playOffline => 'ऑफ़लाइन खेलें';

  @override
  String get skip => 'छोड़ें';

  @override
  String get next => 'आगे';

  @override
  String get letsPlay => 'चलो खेलें';

  @override
  String get ob1Title => 'फेंको और दौड़ो';

  @override
  String get ob1Body =>
      'अपनी बारी पर पासा दबाएँ और 1 से 100 तक दौड़ लगाएँ। छह आए तो फिर से चाल!';

  @override
  String get ob2Title => 'सीढ़ी चढ़ो';

  @override
  String get ob2Body =>
      'सीढ़ी के नीचे उतरें तो सीधे ऊपर। साँप के सिर पर उतरें तो वह पूँछ तक निगल ले।';

  @override
  String get ob3Title => 'किसी के साथ खेलो';

  @override
  String get ob3Body =>
      'जंगल के बॉट हराओ, फ़ोन घुमाओ, या रूम कोड से दोस्तों के साथ ऑनलाइन खेलो।';

  @override
  String get yourName => 'आपका नाम';

  @override
  String get displayName => 'प्रदर्शित नाम';

  @override
  String get cancel => 'रद्द';

  @override
  String get save => 'सहेजें';

  @override
  String get games => 'खेल';

  @override
  String get winsLabel => 'जीत';

  @override
  String get winRate => 'जीत दर';

  @override
  String get rating => 'रेटिंग';

  @override
  String get streak => 'सिलसिला';

  @override
  String get bestWin => 'सर्वश्रेष्ठ जीत';

  @override
  String turnsN(int n) {
    return '$n चालें';
  }

  @override
  String get ladders => 'सीढ़ियाँ';

  @override
  String get snakes => 'साँप';

  @override
  String get coins => 'सिक्के';

  @override
  String get gameHistory => 'खेल इतिहास';

  @override
  String get linkGoogle => 'Google खाता जोड़ें';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get offlineGuest => 'ऑफ़लाइन अतिथि';

  @override
  String get guestAccount => 'अतिथि खाता';

  @override
  String get signedIn => 'साइन इन';

  @override
  String get referral => 'दोस्तों को बुलाएँ';

  @override
  String get yourReferralCode => 'आपका रेफ़रल कोड';

  @override
  String get shareCode => 'साझा करें';

  @override
  String get copied => 'कॉपी हो गया';

  @override
  String get enterFriendCode => 'दोस्त का कोड';

  @override
  String get redeem => 'रिडीम';

  @override
  String referralRedeemed(int n) {
    return 'कोड स्वीकार! आप दोनों को $n सिक्के मिले।';
  }

  @override
  String get referralInvalid => 'यह कोड मौजूद नहीं है।';

  @override
  String get referralSelf => 'अपना कोड इस्तेमाल नहीं कर सकते।';

  @override
  String get referralAlready => 'आपने पहले ही रेफ़रल कोड इस्तेमाल कर लिया है।';

  @override
  String referralShareText(String code) {
    return 'मेरे साथ साँप और सीढ़ी खेलो! बोनस सिक्कों के लिए मेरा कोड $code इस्तेमाल करो।';
  }

  @override
  String get dailyRewards => 'दैनिक इनाम';

  @override
  String get claim => 'लें';

  @override
  String get claimed => 'ले लिया';

  @override
  String get comeBackTomorrow => 'और के लिए कल फिर आएँ!';

  @override
  String dayN(int n) {
    return 'दिन $n';
  }

  @override
  String streakDays(int n) {
    return '$n दिन का सिलसिला';
  }

  @override
  String coinsN(int n) {
    return '$n सिक्के';
  }

  @override
  String rewardClaimed(int n, int day) {
    return '+$n सिक्के! 7 में से दिन $day।';
  }

  @override
  String get playOnlineTitle => 'ऑनलाइन खेलें';

  @override
  String get tableSize => 'टेबल का आकार';

  @override
  String get quickMatch => 'क्विक मैच';

  @override
  String get createPrivateRoom => 'प्राइवेट रूम बनाएँ';

  @override
  String get joinWithCode => 'कोड से जुड़ें';

  @override
  String get join => 'जुड़ें';

  @override
  String lookingFor(int n) {
    return '$n खिलाड़ी खोज रहे हैं…';
  }

  @override
  String get enterCode6 => '6 अक्षरों का कोड डालें';

  @override
  String get inviteCode => 'आमंत्रण कोड';

  @override
  String get shareWithFriends => 'दोस्तों को जोड़ने के लिए साझा करें';

  @override
  String playersCount(int a, int b) {
    return 'खिलाड़ी $a/$b';
  }

  @override
  String get host => 'होस्ट';

  @override
  String get ready => 'तैयार';

  @override
  String get you => 'आप';

  @override
  String get waitingForPlayer => 'खिलाड़ी की प्रतीक्षा…';

  @override
  String get waitingForHost => 'होस्ट के शुरू करने की प्रतीक्षा…';

  @override
  String get waitingForPlayers => 'खिलाड़ियों की प्रतीक्षा';

  @override
  String get leaveRoom => 'रूम छोड़ें';

  @override
  String get roomGone => 'यह रूम अब नहीं है।';

  @override
  String get gameInProgress => 'आपका एक खेल चल रहा है';

  @override
  String get tapToRejoin => 'फिर जुड़ने के लिए टैप करें';

  @override
  String get offlineSimulation =>
      'ऑफ़लाइन सिमुलेशन: विरोधी इसी डिवाइस के बॉट हैं।';

  @override
  String roomLabel(String code) {
    return 'रूम $code';
  }

  @override
  String get onlineMatch => 'ऑनलाइन मैच';

  @override
  String get allTime => 'कुल';

  @override
  String get thisWeek => 'इस सप्ताह';

  @override
  String get offlineLeaderboard => 'ऑफ़लाइन: केवल इस डिवाइस के खिलाड़ी।';

  @override
  String get noRankedGames => 'अभी कोई रैंक वाला खेल नहीं।';

  @override
  String winsGames(int wins, int games) {
    return '$wins जीत · $games खेल';
  }

  @override
  String get history => 'इतिहास';

  @override
  String get noGames => 'अभी कोई खेल नहीं। पासा फेंको!';

  @override
  String get youWon => '🏆 आप जीते';

  @override
  String beatYou(String name) {
    return '$name ने आपको हराया';
  }

  @override
  String wonBy(String name) {
    return '$name जीते';
  }

  @override
  String get vsComputerLabel => 'बनाम कंप्यूटर';

  @override
  String get passAndPlay => 'पास करके खेलें';

  @override
  String get practiceLabel => 'अभ्यास';

  @override
  String get onlineLabel => 'ऑनलाइन';

  @override
  String mysteryShield(String name) {
    return '🛡️ $name को कवच मिला! अगला साँप काट नहीं सकता।';
  }

  @override
  String mysteryShieldUsed(String name) {
    return '🛡️ कवच! $name ने साँप को झटक दिया।';
  }

  @override
  String mysteryExtra(String name) {
    return '🎲 $name को अतिरिक्त चाल मिली!';
  }

  @override
  String mysteryBoost(String name) {
    return '🚀 रॉकेट! $name 5 खाने आगे उड़े।';
  }

  @override
  String mysteryFreeze(String name, String other) {
    return '❄️ $name ने $other को जमा दिया! एक चाल छूटेगी।';
  }

  @override
  String frozenSkip(String name) {
    return '❄️ $name जमे हुए हैं और यह चाल छूट गई।';
  }

  @override
  String get mysteryCellsOn => 'रहस्यमय खाने चालू हैं';

  @override
  String get privacyBody =>
      'हम केवल वही रखते हैं जो खेल को चाहिए: आपका खाता आईडी, नाम, अवतार, खेल इतिहास, आँकड़े, सिक्के, रेफ़रल और दैनिक इनाम की प्रगति, और ऑनलाइन खेलते समय लाइव रूम डेटा। अतिथियों को गुमनाम खाता मिलता है; ऑफ़लाइन खेल सब कुछ आपके डिवाइस पर रखता है। हम डेटा नहीं बेचते और थर्ड-पार्टी विज्ञापन नहीं दिखाते। डेटा Google Firebase प्रोजेक्ट car-game-e403f में रहता है। आप प्रोफ़ाइल में नाम और अवतार बदल सकते हैं, कभी भी साइन आउट कर सकते हैं, और नीचे दिए संपर्क से हटाने का अनुरोध कर सकते हैं।';
}
