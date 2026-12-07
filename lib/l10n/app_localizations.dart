import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SNAKES & LADDERS'**
  String get appTitle;

  /// No description provided for @editionOf.
  ///
  /// In en, this message translates to:
  /// **'{world} Edition'**
  String editionOf(String world);

  /// No description provided for @playVsComputer.
  ///
  /// In en, this message translates to:
  /// **'Play vs Computer'**
  String get playVsComputer;

  /// No description provided for @playVsComputerSub.
  ///
  /// In en, this message translates to:
  /// **'You against up to 3 bots'**
  String get playVsComputerSub;

  /// No description provided for @localMultiplayer.
  ///
  /// In en, this message translates to:
  /// **'Local Multiplayer'**
  String get localMultiplayer;

  /// No description provided for @localMultiplayerSub.
  ///
  /// In en, this message translates to:
  /// **'2 - 4 players on one device'**
  String get localMultiplayerSub;

  /// No description provided for @playOnline.
  ///
  /// In en, this message translates to:
  /// **'Play Online'**
  String get playOnline;

  /// No description provided for @playOnlineSub.
  ///
  /// In en, this message translates to:
  /// **'Quick match or private room with a code'**
  String get playOnlineSub;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @practiceSub.
  ///
  /// In en, this message translates to:
  /// **'Relaxed rules, no exact roll needed'**
  String get practiceSub;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @worldJungle.
  ///
  /// In en, this message translates to:
  /// **'Jungle'**
  String get worldJungle;

  /// No description provided for @worldSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get worldSnow;

  /// No description provided for @worldDesert.
  ///
  /// In en, this message translates to:
  /// **'Desert'**
  String get worldDesert;

  /// No description provided for @worldRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get worldRain;

  /// No description provided for @worldWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get worldWater;

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @nPlayers.
  ///
  /// In en, this message translates to:
  /// **'{n} players'**
  String nPlayers(int n);

  /// No description provided for @computerStrength.
  ///
  /// In en, this message translates to:
  /// **'Computer strength'**
  String get computerStrength;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @exactRollToWin.
  ///
  /// In en, this message translates to:
  /// **'Exact roll to win'**
  String get exactRollToWin;

  /// No description provided for @exactRollToWinSub.
  ///
  /// In en, this message translates to:
  /// **'Overshooting 100 wastes the turn'**
  String get exactRollToWinSub;

  /// No description provided for @extraTurnOnSix.
  ///
  /// In en, this message translates to:
  /// **'Extra turn on six'**
  String get extraTurnOnSix;

  /// No description provided for @threeSixesForfeit.
  ///
  /// In en, this message translates to:
  /// **'Three sixes forfeit the turn'**
  String get threeSixesForfeit;

  /// No description provided for @turnTimer.
  ///
  /// In en, this message translates to:
  /// **'Turn timer'**
  String get turnTimer;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'{n}s'**
  String secondsShort(int n);

  /// No description provided for @duelOnSameCell.
  ///
  /// In en, this message translates to:
  /// **'Duel on the same cell'**
  String get duelOnSameCell;

  /// No description provided for @duelOnSameCellSub.
  ///
  /// In en, this message translates to:
  /// **'Land on a player: both roll, loser goes back to start'**
  String get duelOnSameCellSub;

  /// No description provided for @needSixToStart.
  ///
  /// In en, this message translates to:
  /// **'Need a six to start'**
  String get needSixToStart;

  /// No description provided for @mysteryCells.
  ///
  /// In en, this message translates to:
  /// **'Mystery cells'**
  String get mysteryCells;

  /// No description provided for @mysteryCellsSub.
  ///
  /// In en, this message translates to:
  /// **'Hidden surprises: shield, extra roll, rocket boost, freeze'**
  String get mysteryCellsSub;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'START GAME'**
  String get startGame;

  /// No description provided for @playerName.
  ///
  /// In en, this message translates to:
  /// **'Player name'**
  String get playerName;

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Choose avatar'**
  String get chooseAvatar;

  /// No description provided for @computerLabel.
  ///
  /// In en, this message translates to:
  /// **'Computer · {level}'**
  String computerLabel(String level);

  /// No description provided for @roll.
  ///
  /// In en, this message translates to:
  /// **'ROLL'**
  String get roll;

  /// No description provided for @rollForThem.
  ///
  /// In en, this message translates to:
  /// **'ROLL FOR THEM'**
  String get rollForThem;

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurn;

  /// No description provided for @whoseTurn.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s turn'**
  String whoseTurn(String name);

  /// No description provided for @rollTheDice.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s turn — roll the dice!'**
  String rollTheDice(String name);

  /// No description provided for @yourTurnRoll.
  ///
  /// In en, this message translates to:
  /// **'Your turn — roll the dice!'**
  String get yourTurnRoll;

  /// No description provided for @isRolling.
  ///
  /// In en, this message translates to:
  /// **'{name} is rolling…'**
  String isRolling(String name);

  /// No description provided for @youAreRolling.
  ///
  /// In en, this message translates to:
  /// **'You are rolling…'**
  String get youAreRolling;

  /// No description provided for @isThinking.
  ///
  /// In en, this message translates to:
  /// **'{name} is thinking…'**
  String isThinking(String name);

  /// No description provided for @rollToStart.
  ///
  /// In en, this message translates to:
  /// **'Roll to start the race!'**
  String get rollToStart;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @quitToHome.
  ///
  /// In en, this message translates to:
  /// **'Quit to home'**
  String get quitToHome;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leaveGameQ.
  ///
  /// In en, this message translates to:
  /// **'Leave the game?'**
  String get leaveGameQ;

  /// No description provided for @leaveGameBody.
  ///
  /// In en, this message translates to:
  /// **'Leaving counts as a loss and the others play on.'**
  String get leaveGameBody;

  /// No description provided for @sendCheer.
  ///
  /// In en, this message translates to:
  /// **'Send a cheer'**
  String get sendCheer;

  /// No description provided for @editCheersHint.
  ///
  /// In en, this message translates to:
  /// **'Edit these in Settings → Cheer messages'**
  String get editCheersHint;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get thinking;

  /// No description provided for @winnerTag.
  ///
  /// In en, this message translates to:
  /// **'🏆 Winner'**
  String get winnerTag;

  /// No description provided for @cell.
  ///
  /// In en, this message translates to:
  /// **'cell'**
  String get cell;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @winsExcl.
  ///
  /// In en, this message translates to:
  /// **'{name} wins!'**
  String winsExcl(String name);

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOver;

  /// No description provided for @turnsAndTime.
  ///
  /// In en, this message translates to:
  /// **'{turns} turns · {time}'**
  String turnsAndTime(int turns, String time);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'PLAY AGAIN'**
  String get playAgain;

  /// No description provided for @playersBtn.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get playersBtn;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @soundEffectsSub.
  ///
  /// In en, this message translates to:
  /// **'Dice, snakes, ladders, wins'**
  String get soundEffectsSub;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @musicSub.
  ///
  /// In en, this message translates to:
  /// **'Jungle groove in the background'**
  String get musicSub;

  /// No description provided for @announcerVoice.
  ///
  /// In en, this message translates to:
  /// **'Announcer voice'**
  String get announcerVoice;

  /// No description provided for @announcerVoiceSub.
  ///
  /// In en, this message translates to:
  /// **'Reads cheers and big moments aloud'**
  String get announcerVoiceSub;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @vibrationSub.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback on moves'**
  String get vibrationSub;

  /// No description provided for @world.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get world;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @cheerMessages.
  ///
  /// In en, this message translates to:
  /// **'Cheer messages'**
  String get cheerMessages;

  /// No description provided for @cheerMessagesSub.
  ///
  /// In en, this message translates to:
  /// **'Edit the 10 quick messages'**
  String get cheerMessagesSub;

  /// No description provided for @replayIntro.
  ///
  /// In en, this message translates to:
  /// **'Replay the intro'**
  String get replayIntro;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @versionLine.
  ///
  /// In en, this message translates to:
  /// **'Snakes & Ladders · v{v}'**
  String versionLine(String v);

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the jungle'**
  String get welcome;

  /// No description provided for @signInHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your stats and climb the leaderboard.'**
  String get signInHint;

  /// No description provided for @offlineHint.
  ///
  /// In en, this message translates to:
  /// **'Playing offline: stats stay on this device until Firebase is set up.'**
  String get offlineHint;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE WITH GOOGLE'**
  String get continueWithGoogle;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @playAsGuest.
  ///
  /// In en, this message translates to:
  /// **'PLAY AS GUEST'**
  String get playAsGuest;

  /// No description provided for @playOffline.
  ///
  /// In en, this message translates to:
  /// **'PLAY OFFLINE'**
  String get playOffline;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get next;

  /// No description provided for @letsPlay.
  ///
  /// In en, this message translates to:
  /// **'LET\'S PLAY'**
  String get letsPlay;

  /// No description provided for @ob1Title.
  ///
  /// In en, this message translates to:
  /// **'Roll & race'**
  String get ob1Title;

  /// No description provided for @ob1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap the dice on your turn and race your token from 1 to 100. Roll a six and you go again!'**
  String get ob1Body;

  /// No description provided for @ob2Title.
  ///
  /// In en, this message translates to:
  /// **'Climb ladders'**
  String get ob2Title;

  /// No description provided for @ob2Body.
  ///
  /// In en, this message translates to:
  /// **'Land at the foot of a ladder to climb straight up. Land on a snake\'s head and it swallows you down to its tail.'**
  String get ob2Body;

  /// No description provided for @ob3Title.
  ///
  /// In en, this message translates to:
  /// **'Play anyone'**
  String get ob3Title;

  /// No description provided for @ob3Body.
  ///
  /// In en, this message translates to:
  /// **'Beat the jungle bots, pass the phone around, or play online with friends using a room code.'**
  String get ob3Body;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'SAVE'**
  String get save;

  /// No description provided for @games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// No description provided for @winsLabel.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get winsLabel;

  /// No description provided for @winRate.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get winRate;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @bestWin.
  ///
  /// In en, this message translates to:
  /// **'Best win'**
  String get bestWin;

  /// No description provided for @turnsN.
  ///
  /// In en, this message translates to:
  /// **'{n} turns'**
  String turnsN(int n);

  /// No description provided for @ladders.
  ///
  /// In en, this message translates to:
  /// **'Ladders'**
  String get ladders;

  /// No description provided for @snakes.
  ///
  /// In en, this message translates to:
  /// **'Snakes'**
  String get snakes;

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get coins;

  /// No description provided for @gameHistory.
  ///
  /// In en, this message translates to:
  /// **'Game history'**
  String get gameHistory;

  /// No description provided for @linkGoogle.
  ///
  /// In en, this message translates to:
  /// **'LINK GOOGLE ACCOUNT'**
  String get linkGoogle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @offlineGuest.
  ///
  /// In en, this message translates to:
  /// **'Offline guest'**
  String get offlineGuest;

  /// No description provided for @guestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get guestAccount;

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedIn;

  /// No description provided for @referral.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get referral;

  /// No description provided for @yourReferralCode.
  ///
  /// In en, this message translates to:
  /// **'Your referral code'**
  String get yourReferralCode;

  /// No description provided for @shareCode.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareCode;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @enterFriendCode.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s code'**
  String get enterFriendCode;

  /// No description provided for @redeem.
  ///
  /// In en, this message translates to:
  /// **'REDEEM'**
  String get redeem;

  /// No description provided for @referralRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Code accepted! You both earned {n} coins.'**
  String referralRedeemed(int n);

  /// No description provided for @referralInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t exist.'**
  String get referralInvalid;

  /// No description provided for @referralSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t use your own code.'**
  String get referralSelf;

  /// No description provided for @referralAlready.
  ///
  /// In en, this message translates to:
  /// **'You already used a referral code.'**
  String get referralAlready;

  /// No description provided for @referralShareText.
  ///
  /// In en, this message translates to:
  /// **'Play Snakes & Ladders with me! Use my code {code} for bonus coins.'**
  String referralShareText(String code);

  /// No description provided for @dailyRewards.
  ///
  /// In en, this message translates to:
  /// **'Daily rewards'**
  String get dailyRewards;

  /// No description provided for @claim.
  ///
  /// In en, this message translates to:
  /// **'CLAIM'**
  String get claim;

  /// No description provided for @claimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get claimed;

  /// No description provided for @comeBackTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow for more!'**
  String get comeBackTomorrow;

  /// No description provided for @dayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dayN(int n);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{n}-day streak'**
  String streakDays(int n);

  /// No description provided for @coinsN.
  ///
  /// In en, this message translates to:
  /// **'{n} coins'**
  String coinsN(int n);

  /// No description provided for @rewardClaimed.
  ///
  /// In en, this message translates to:
  /// **'+{n} coins! Day {day} of 7.'**
  String rewardClaimed(int n, int day);

  /// No description provided for @playOnlineTitle.
  ///
  /// In en, this message translates to:
  /// **'PLAY ONLINE'**
  String get playOnlineTitle;

  /// No description provided for @tableSize.
  ///
  /// In en, this message translates to:
  /// **'Table size'**
  String get tableSize;

  /// No description provided for @quickMatch.
  ///
  /// In en, this message translates to:
  /// **'QUICK MATCH'**
  String get quickMatch;

  /// No description provided for @createPrivateRoom.
  ///
  /// In en, this message translates to:
  /// **'CREATE PRIVATE ROOM'**
  String get createPrivateRoom;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with code'**
  String get joinWithCode;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'JOIN'**
  String get join;

  /// No description provided for @lookingFor.
  ///
  /// In en, this message translates to:
  /// **'Looking for {n} players…'**
  String lookingFor(int n);

  /// No description provided for @enterCode6.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-character code'**
  String get enterCode6;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @shareWithFriends.
  ///
  /// In en, this message translates to:
  /// **'Share it with friends to join'**
  String get shareWithFriends;

  /// No description provided for @playersCount.
  ///
  /// In en, this message translates to:
  /// **'Players {a}/{b}'**
  String playersCount(int a, int b);

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @waitingForPlayer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for player…'**
  String get waitingForPlayer;

  /// No description provided for @waitingForHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the host to start…'**
  String get waitingForHost;

  /// No description provided for @waitingForPlayers.
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR PLAYERS'**
  String get waitingForPlayers;

  /// No description provided for @leaveRoom.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get leaveRoom;

  /// No description provided for @roomGone.
  ///
  /// In en, this message translates to:
  /// **'This room no longer exists.'**
  String get roomGone;

  /// No description provided for @gameInProgress.
  ///
  /// In en, this message translates to:
  /// **'You have a game in progress'**
  String get gameInProgress;

  /// No description provided for @tapToRejoin.
  ///
  /// In en, this message translates to:
  /// **'Tap to rejoin'**
  String get tapToRejoin;

  /// No description provided for @offlineSimulation.
  ///
  /// In en, this message translates to:
  /// **'Offline simulation: opponents are bots on this device.'**
  String get offlineSimulation;

  /// No description provided for @roomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room {code}'**
  String roomLabel(String code);

  /// No description provided for @onlineMatch.
  ///
  /// In en, this message translates to:
  /// **'ONLINE MATCH'**
  String get onlineMatch;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @offlineLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing players on this device only.'**
  String get offlineLeaderboard;

  /// No description provided for @noRankedGames.
  ///
  /// In en, this message translates to:
  /// **'No ranked games yet.'**
  String get noRankedGames;

  /// No description provided for @winsGames.
  ///
  /// In en, this message translates to:
  /// **'{wins} wins · {games} games'**
  String winsGames(int wins, int games);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noGames.
  ///
  /// In en, this message translates to:
  /// **'No games yet. Go roll some dice!'**
  String get noGames;

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'🏆 You won'**
  String get youWon;

  /// No description provided for @beatYou.
  ///
  /// In en, this message translates to:
  /// **'{name} beat you'**
  String beatYou(String name);

  /// No description provided for @wonBy.
  ///
  /// In en, this message translates to:
  /// **'{name} won'**
  String wonBy(String name);

  /// No description provided for @vsComputerLabel.
  ///
  /// In en, this message translates to:
  /// **'vs Computer'**
  String get vsComputerLabel;

  /// No description provided for @passAndPlay.
  ///
  /// In en, this message translates to:
  /// **'Pass & play'**
  String get passAndPlay;

  /// No description provided for @practiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceLabel;

  /// No description provided for @onlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineLabel;

  /// No description provided for @mysteryShield.
  ///
  /// In en, this message translates to:
  /// **'🛡️ {name} found a shield! The next snake can\'t bite.'**
  String mysteryShield(String name);

  /// No description provided for @mysteryShieldUsed.
  ///
  /// In en, this message translates to:
  /// **'🛡️ Shield! {name} shrugs off the snake.'**
  String mysteryShieldUsed(String name);

  /// No description provided for @mysteryExtra.
  ///
  /// In en, this message translates to:
  /// **'🎲 {name} found an extra roll!'**
  String mysteryExtra(String name);

  /// No description provided for @mysteryBoost.
  ///
  /// In en, this message translates to:
  /// **'🚀 Rocket boost! {name} zooms ahead 5 cells.'**
  String mysteryBoost(String name);

  /// No description provided for @mysteryFreeze.
  ///
  /// In en, this message translates to:
  /// **'❄️ {name} froze {other}! They miss a turn.'**
  String mysteryFreeze(String name, String other);

  /// No description provided for @frozenSkip.
  ///
  /// In en, this message translates to:
  /// **'❄️ {name} is frozen and misses this turn.'**
  String frozenSkip(String name);

  /// No description provided for @mysteryCellsOn.
  ///
  /// In en, this message translates to:
  /// **'Mystery cells are on'**
  String get mysteryCellsOn;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'We only store what the game needs: your account id, display name, avatar, match history, statistics, coins, referral and daily-reward progress, and live room data while you play online. Guests get an anonymous account; offline play keeps everything on your device. We do not sell data or show third-party ads. Data lives in Google Firebase for project car-game-e403f. You can change your name and avatar in Profile, sign out at any time, and ask for deletion via the contact below.'**
  String get privacyBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'ta', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
