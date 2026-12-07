/// Tunable rules. Every rule in the game is driven from here so modes
/// (classic, quick, kids) can be built by changing values, not code.
class GameRulesConfig {
  const GameRulesConfig({
    this.exactRollToWin = true,
    this.extraTurnOnSix = true,
    this.needSixToStart = false,
    this.maxConsecutiveSixes = 3,
    this.diceSides = 6,
    this.turnSeconds = 30,
    this.duelOnSameCell = true,
    this.mysteryCells = true,
  })  : assert(diceSides >= 2),
        assert(maxConsecutiveSixes >= 0),
        assert(turnSeconds >= 0);

  /// Must land exactly on 100. Overshooting means the token does not move.
  final bool exactRollToWin;

  /// Rolling a six gives the same player another turn.
  final bool extraTurnOnSix;

  /// A player needs a six to leave the start area.
  final bool needSixToStart;

  /// Rolling this many sixes in a row forfeits the turn (0 disables).
  final int maxConsecutiveSixes;

  /// Sides on the dice.
  final int diceSides;

  /// Seconds a human has to roll before the turn is rolled for them
  /// (0 disables the countdown).
  final int turnSeconds;

  /// Landing on another player's cell starts a dice duel; ties re-roll and
  /// the loser is sent back to the start.
  final bool duelOnSameCell;

  /// Hidden surprise cells (shield, extra roll, rocket boost, freeze).
  final bool mysteryCells;

  static const GameRulesConfig classic = GameRulesConfig();

  GameRulesConfig copyWith({
    bool? exactRollToWin,
    bool? extraTurnOnSix,
    bool? needSixToStart,
    int? maxConsecutiveSixes,
    int? diceSides,
    int? turnSeconds,
    bool? duelOnSameCell,
    bool? mysteryCells,
  }) {
    return GameRulesConfig(
      exactRollToWin: exactRollToWin ?? this.exactRollToWin,
      extraTurnOnSix: extraTurnOnSix ?? this.extraTurnOnSix,
      needSixToStart: needSixToStart ?? this.needSixToStart,
      maxConsecutiveSixes: maxConsecutiveSixes ?? this.maxConsecutiveSixes,
      diceSides: diceSides ?? this.diceSides,
      turnSeconds: turnSeconds ?? this.turnSeconds,
      duelOnSameCell: duelOnSameCell ?? this.duelOnSameCell,
      mysteryCells: mysteryCells ?? this.mysteryCells,
    );
  }
}
