// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'పాములు & నిచ్చెనలు';

  @override
  String editionOf(String world) {
    return '$world ఎడిషన్';
  }

  @override
  String get playVsComputer => 'కంప్యూటర్‌తో ఆడండి';

  @override
  String get playVsComputerSub => 'మీరు vs 3 బాట్‌ల వరకు';

  @override
  String get localMultiplayer => 'ఒకే ఫోన్‌లో మల్టీప్లేయర్';

  @override
  String get localMultiplayerSub => 'ఒకే పరికరంలో 2 - 4 ఆటగాళ్లు';

  @override
  String get playOnline => 'ఆన్‌లైన్ ఆడండి';

  @override
  String get playOnlineSub => 'క్విక్ మ్యాచ్ లేదా కోడ్‌తో ప్రైవేట్ రూమ్';

  @override
  String get practice => 'ప్రాక్టీస్';

  @override
  String get practiceSub => 'సులభ నియమాలు, ఖచ్చితమైన అంకె అవసరం లేదు';

  @override
  String get howToPlay => 'ఎలా ఆడాలి';

  @override
  String get settings => 'సెట్టింగ్‌లు';

  @override
  String get leaderboard => 'లీడర్‌బోర్డ్';

  @override
  String get profile => 'ప్రొఫైల్';

  @override
  String get worldJungle => 'అడవి';

  @override
  String get worldSnow => 'మంచు';

  @override
  String get worldDesert => 'ఎడారి';

  @override
  String get worldRain => 'వర్షం';

  @override
  String get worldWater => 'నీరు';

  @override
  String get players => 'ఆటగాళ్లు';

  @override
  String nPlayers(int n) {
    return '$n ఆటగాళ్లు';
  }

  @override
  String get computerStrength => 'కంప్యూటర్ బలం';

  @override
  String get easy => 'సులభం';

  @override
  String get normal => 'సాధారణం';

  @override
  String get hard => 'కఠినం';

  @override
  String get rules => 'నియమాలు';

  @override
  String get exactRollToWin => 'గెలవడానికి ఖచ్చితమైన అంకె';

  @override
  String get exactRollToWinSub => '100 దాటితే ఆ ఆట వృథా';

  @override
  String get extraTurnOnSix => 'ఆరు వస్తే మరో ఆట';

  @override
  String get threeSixesForfeit => 'వరుసగా మూడు ఆర్లు వస్తే ఆట రద్దు';

  @override
  String get turnTimer => 'ఆట టైమర్';

  @override
  String get off => 'ఆఫ్';

  @override
  String secondsShort(int n) {
    return '$nసె';
  }

  @override
  String get duelOnSameCell => 'ఒకే గడిలో ద్వంద్వ యుద్ధం';

  @override
  String get duelOnSameCellSub =>
      'ఆటగాడిపై దిగితే: ఇద్దరూ పాచిక వేస్తారు, ఓడినవారు మొదటికి';

  @override
  String get needSixToStart => 'మొదలుపెట్టడానికి ఆరు కావాలి';

  @override
  String get mysteryCells => 'రహస్య గడులు';

  @override
  String get mysteryCellsSub =>
      'దాచిన సర్‌ప్రైజ్‌లు: కవచం, అదనపు ఆట, రాకెట్, ఫ్రీజ్';

  @override
  String get startGame => 'ఆట ప్రారంభించండి';

  @override
  String get playerName => 'ఆటగాడి పేరు';

  @override
  String get chooseAvatar => 'అవతార్ ఎంచుకోండి';

  @override
  String computerLabel(String level) {
    return 'కంప్యూటర్ · $level';
  }

  @override
  String get roll => 'పాచిక వేయండి';

  @override
  String get rollForThem => 'వారి కోసం వేయండి';

  @override
  String get yourTurn => 'మీ వంతు';

  @override
  String whoseTurn(String name) {
    return '$name వంతు';
  }

  @override
  String rollTheDice(String name) {
    return '$name వంతు — పాచిక వేయండి!';
  }

  @override
  String get yourTurnRoll => 'మీ వంతు — పాచిక వేయండి!';

  @override
  String isRolling(String name) {
    return '$name పాచిక వేస్తున్నారు…';
  }

  @override
  String get youAreRolling => 'మీరు పాచిక వేస్తున్నారు…';

  @override
  String isThinking(String name) {
    return '$name ఆలోచిస్తున్నారు…';
  }

  @override
  String get rollToStart => 'పరుగు మొదలుపెట్టడానికి పాచిక వేయండి!';

  @override
  String get paused => 'ఆపబడింది';

  @override
  String get resume => 'కొనసాగించు';

  @override
  String get restart => 'మళ్ళీ మొదలు';

  @override
  String get quitToHome => 'హోమ్‌కు వెళ్ళు';

  @override
  String get leave => 'వదిలి వెళ్ళు';

  @override
  String get stay => 'ఉండు';

  @override
  String get leaveGameQ => 'ఆట వదిలేస్తారా?';

  @override
  String get leaveGameBody =>
      'వదిలేస్తే ఓటమిగా లెక్కిస్తారు, మిగతావారు ఆడతారు.';

  @override
  String get sendCheer => 'చీర్ పంపండి';

  @override
  String get editCheersHint => 'వీటిని సెట్టింగ్‌లు → చీర్ సందేశాలలో మార్చండి';

  @override
  String get waiting => 'వేచి ఉంది';

  @override
  String get thinking => 'ఆలోచిస్తోంది…';

  @override
  String get winnerTag => '🏆 విజేత';

  @override
  String get cell => 'గడి';

  @override
  String get start => 'మొదలు';

  @override
  String get finish => 'ముగింపు';

  @override
  String winsExcl(String name) {
    return '$name గెలిచారు!';
  }

  @override
  String get gameOver => 'ఆట ముగిసింది';

  @override
  String turnsAndTime(int turns, String time) {
    return '$turns ఆటలు · $time';
  }

  @override
  String get playAgain => 'మళ్ళీ ఆడండి';

  @override
  String get playersBtn => 'ఆటగాళ్లు';

  @override
  String get home => 'హోమ్';

  @override
  String get audio => 'ఆడియో';

  @override
  String get soundEffects => 'సౌండ్ ఎఫెక్ట్స్';

  @override
  String get soundEffectsSub => 'పాచిక, పాములు, నిచ్చెనలు, విజయాలు';

  @override
  String get music => 'సంగీతం';

  @override
  String get musicSub => 'వెనుక అడవి సంగీతం';

  @override
  String get announcerVoice => 'అనౌన్సర్ గొంతు';

  @override
  String get announcerVoiceSub => 'చీర్‌లు, పెద్ద క్షణాలు చదివి వినిపిస్తుంది';

  @override
  String get vibration => 'వైబ్రేషన్';

  @override
  String get vibrationSub => 'కదలికలపై హాప్టిక్ ఫీడ్‌బ్యాక్';

  @override
  String get world => 'ప్రపంచం';

  @override
  String get appearance => 'రూపం';

  @override
  String get system => 'సిస్టమ్';

  @override
  String get light => 'లైట్';

  @override
  String get dark => 'డార్క్';

  @override
  String get language => 'భాష';

  @override
  String get help => 'సహాయం';

  @override
  String get cheerMessages => 'చీర్ సందేశాలు';

  @override
  String get cheerMessagesSub => '10 త్వరిత సందేశాలను మార్చండి';

  @override
  String get replayIntro => 'పరిచయం మళ్ళీ చూడండి';

  @override
  String get privacyPolicy => 'గోప్యతా విధానం';

  @override
  String versionLine(String v) {
    return 'పాములు & నిచ్చెనలు · v$v';
  }

  @override
  String get welcome => 'అడవికి స్వాగతం';

  @override
  String get signInHint =>
      'మీ గణాంకాలు దాచుకోవడానికి, లీడర్‌బోర్డ్ ఎక్కడానికి సైన్ ఇన్ చేయండి.';

  @override
  String get offlineHint =>
      'ఆఫ్‌లైన్‌లో ఆడుతున్నారు: Firebase సెటప్ అయ్యే వరకు గణాంకాలు ఈ పరికరంలోనే ఉంటాయి.';

  @override
  String get continueWithGoogle => 'Googleతో కొనసాగించండి';

  @override
  String get guest => 'అతిథి';

  @override
  String get playAsGuest => 'అతిథిగా ఆడండి';

  @override
  String get playOffline => 'ఆఫ్‌లైన్ ఆడండి';

  @override
  String get skip => 'దాటవేయి';

  @override
  String get next => 'తదుపరి';

  @override
  String get letsPlay => 'ఆడదాం';

  @override
  String get ob1Title => 'వేయండి & పరుగెత్తండి';

  @override
  String get ob1Body =>
      'మీ వంతులో పాచిక నొక్కి 1 నుండి 100 వరకు పరుగెత్తండి. ఆరు వస్తే మళ్ళీ ఆడండి!';

  @override
  String get ob2Title => 'నిచ్చెనలు ఎక్కండి';

  @override
  String get ob2Body =>
      'నిచ్చెన అడుగున దిగితే నేరుగా పైకి. పాము తలపై దిగితే అది మిమ్మల్ని తోక వరకు మింగేస్తుంది.';

  @override
  String get ob3Title => 'ఎవరితోనైనా ఆడండి';

  @override
  String get ob3Body =>
      'అడవి బాట్‌లను ఓడించండి, ఫోన్ అందించండి, లేదా రూమ్ కోడ్‌తో స్నేహితులతో ఆన్‌లైన్ ఆడండి.';

  @override
  String get yourName => 'మీ పేరు';

  @override
  String get displayName => 'ప్రదర్శన పేరు';

  @override
  String get cancel => 'రద్దు';

  @override
  String get save => 'సేవ్';

  @override
  String get games => 'ఆటలు';

  @override
  String get winsLabel => 'విజయాలు';

  @override
  String get winRate => 'విజయ రేటు';

  @override
  String get rating => 'రేటింగ్';

  @override
  String get streak => 'స్ట్రీక్';

  @override
  String get bestWin => 'ఉత్తమ విజయం';

  @override
  String turnsN(int n) {
    return '$n ఆటలు';
  }

  @override
  String get ladders => 'నిచ్చెనలు';

  @override
  String get snakes => 'పాములు';

  @override
  String get coins => 'నాణేలు';

  @override
  String get gameHistory => 'ఆట చరిత్ర';

  @override
  String get linkGoogle => 'Google ఖాతా లింక్ చేయండి';

  @override
  String get signOut => 'సైన్ అవుట్';

  @override
  String get offlineGuest => 'ఆఫ్‌లైన్ అతిథి';

  @override
  String get guestAccount => 'అతిథి ఖాతా';

  @override
  String get signedIn => 'సైన్ ఇన్ అయ్యారు';

  @override
  String get referral => 'స్నేహితులను ఆహ్వానించండి';

  @override
  String get yourReferralCode => 'మీ రిఫరల్ కోడ్';

  @override
  String get shareCode => 'షేర్';

  @override
  String get copied => 'కాపీ అయింది';

  @override
  String get enterFriendCode => 'స్నేహితుడి కోడ్';

  @override
  String get redeem => 'రిడీమ్';

  @override
  String referralRedeemed(int n) {
    return 'కోడ్ అంగీకరించబడింది! మీ ఇద్దరికీ $n నాణేలు.';
  }

  @override
  String get referralInvalid => 'ఆ కోడ్ లేదు.';

  @override
  String get referralSelf => 'మీ సొంత కోడ్ వాడలేరు.';

  @override
  String get referralAlready => 'మీరు ఇప్పటికే రిఫరల్ కోడ్ వాడారు.';

  @override
  String referralShareText(String code) {
    return 'నాతో పాములు & నిచ్చెనలు ఆడండి! బోనస్ నాణేల కోసం నా కోడ్ $code వాడండి.';
  }

  @override
  String get dailyRewards => 'రోజువారీ బహుమతులు';

  @override
  String get claim => 'తీసుకోండి';

  @override
  String get claimed => 'తీసుకున్నారు';

  @override
  String get comeBackTomorrow => 'మరిన్నింటి కోసం రేపు రండి!';

  @override
  String dayN(int n) {
    return 'రోజు $n';
  }

  @override
  String streakDays(int n) {
    return '$n రోజుల స్ట్రీక్';
  }

  @override
  String coinsN(int n) {
    return '$n నాణేలు';
  }

  @override
  String rewardClaimed(int n, int day) {
    return '+$n నాణేలు! 7లో రోజు $day.';
  }

  @override
  String get playOnlineTitle => 'ఆన్‌లైన్ ఆడండి';

  @override
  String get tableSize => 'టేబుల్ పరిమాణం';

  @override
  String get quickMatch => 'క్విక్ మ్యాచ్';

  @override
  String get createPrivateRoom => 'ప్రైవేట్ రూమ్ సృష్టించండి';

  @override
  String get joinWithCode => 'కోడ్‌తో చేరండి';

  @override
  String get join => 'చేరండి';

  @override
  String lookingFor(int n) {
    return '$n ఆటగాళ్ల కోసం వెతుకుతోంది…';
  }

  @override
  String get enterCode6 => '6 అక్షరాల కోడ్ నమోదు చేయండి';

  @override
  String get inviteCode => 'ఆహ్వాన కోడ్';

  @override
  String get shareWithFriends => 'స్నేహితులు చేరడానికి షేర్ చేయండి';

  @override
  String playersCount(int a, int b) {
    return 'ఆటగాళ్లు $a/$b';
  }

  @override
  String get host => 'హోస్ట్';

  @override
  String get ready => 'సిద్ధం';

  @override
  String get you => 'మీరు';

  @override
  String get waitingForPlayer => 'ఆటగాడి కోసం వేచి ఉంది…';

  @override
  String get waitingForHost => 'హోస్ట్ ప్రారంభించే వరకు వేచి ఉంది…';

  @override
  String get waitingForPlayers => 'ఆటగాళ్ల కోసం వేచి ఉంది';

  @override
  String get leaveRoom => 'రూమ్ వదిలి వెళ్ళండి';

  @override
  String get roomGone => 'ఈ రూమ్ ఇక లేదు.';

  @override
  String get gameInProgress => 'మీ ఆట ఒకటి జరుగుతోంది';

  @override
  String get tapToRejoin => 'మళ్ళీ చేరడానికి నొక్కండి';

  @override
  String get offlineSimulation =>
      'ఆఫ్‌లైన్ సిమ్యులేషన్: ప్రత్యర్థులు ఈ పరికరంలోని బాట్‌లు.';

  @override
  String roomLabel(String code) {
    return 'రూమ్ $code';
  }

  @override
  String get onlineMatch => 'ఆన్‌లైన్ మ్యాచ్';

  @override
  String get allTime => 'మొత్తం';

  @override
  String get thisWeek => 'ఈ వారం';

  @override
  String get offlineLeaderboard => 'ఆఫ్‌లైన్: ఈ పరికరంలోని ఆటగాళ్లు మాత్రమే.';

  @override
  String get noRankedGames => 'ఇంకా ర్యాంక్ ఆటలు లేవు.';

  @override
  String winsGames(int wins, int games) {
    return '$wins విజయాలు · $games ఆటలు';
  }

  @override
  String get history => 'చరిత్ర';

  @override
  String get noGames => 'ఇంకా ఆటలు లేవు. పాచిక వేయండి!';

  @override
  String get youWon => '🏆 మీరు గెలిచారు';

  @override
  String beatYou(String name) {
    return '$name మిమ్మల్ని ఓడించారు';
  }

  @override
  String wonBy(String name) {
    return '$name గెలిచారు';
  }

  @override
  String get vsComputerLabel => 'vs కంప్యూటర్';

  @override
  String get passAndPlay => 'పాస్ & ప్లే';

  @override
  String get practiceLabel => 'ప్రాక్టీస్';

  @override
  String get onlineLabel => 'ఆన్‌లైన్';

  @override
  String mysteryShield(String name) {
    return '🛡️ $nameకు కవచం దొరికింది! తదుపరి పాము కాటు వేయలేదు.';
  }

  @override
  String mysteryShieldUsed(String name) {
    return '🛡️ కవచం! $name పామును తప్పించుకున్నారు.';
  }

  @override
  String mysteryExtra(String name) {
    return '🎲 $nameకు అదనపు ఆట దొరికింది!';
  }

  @override
  String mysteryBoost(String name) {
    return '🚀 రాకెట్! $name 5 గడులు ముందుకు దూసుకెళ్ళారు.';
  }

  @override
  String mysteryFreeze(String name, String other) {
    return '❄️ $name $otherను గడ్డకట్టించారు! ఒక ఆట మిస్.';
  }

  @override
  String frozenSkip(String name) {
    return '❄️ $name గడ్డకట్టి ఈ ఆట మిస్ అయ్యారు.';
  }

  @override
  String get mysteryCellsOn => 'రహస్య గడులు ఆన్‌లో ఉన్నాయి';

  @override
  String get privacyBody =>
      'ఆటకు అవసరమైనవి మాత్రమే మేము నిల్వ చేస్తాము: మీ ఖాతా ఐడి, పేరు, అవతార్, ఆట చరిత్ర, గణాంకాలు, నాణేలు, రిఫరల్ మరియు రోజువారీ బహుమతి పురోగతి, ఆన్‌లైన్ ఆడేటప్పుడు లైవ్ రూమ్ డేటా. అతిథులకు అనామక ఖాతా ఉంటుంది; ఆఫ్‌లైన్ ఆట అంతా మీ పరికరంలోనే ఉంటుంది. మేము డేటా అమ్మము, థర్డ్-పార్టీ ప్రకటనలు చూపము. డేటా Google Firebase ప్రాజెక్ట్ car-game-e403fలో ఉంటుంది. ప్రొఫైల్‌లో పేరు, అవతార్ మార్చవచ్చు, ఎప్పుడైనా సైన్ అవుట్ చేయవచ్చు, కింది సంప్రదింపు ద్వారా తొలగింపు కోరవచ్చు.';
}
