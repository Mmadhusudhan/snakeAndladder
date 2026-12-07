import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Ambient effect drawn behind every screen.
enum ParticleKind { leaves, snow, sand, rain, bubbles }

/// How ladders are built in a world.
enum LadderStyle { bamboo, ice, rope, steel, coral }

/// What the board frame is made of.
enum FrameStyle { planks, ice, sandstone, steel, coral }

/// A complete look: board colours, ladders, snakes, background and the
/// ambient particle effect. Pick one in Settings or on the home screen.
class BoardTheme {
  const BoardTheme({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.particle,
    required this.bgTop,
    required this.bgBottom,
    required this.bgTopLight,
    required this.bgBottomLight,
    required this.accent,
    required this.accentDark,
    required this.accentInk,
    required this.secondary,
    required this.surface,
    required this.cellA,
    required this.cellB,
    required this.cellBorder,
    required this.cellNumber,
    required this.cellFinal,
    required this.snakeCellTint,
    required this.ladderCellTint,
    required this.frame,
    required this.frameLight,
    required this.wood,
    required this.woodDark,
    required this.rung,
    required this.snakes,
    this.glow = const Color(0x00000000),
    this.ladderStyle = LadderStyle.bamboo,
    this.frameStyle = FrameStyle.planks,
    this.cellTints = const [],
  });

  final String id;
  final String name;

  /// World name in the user's language.
  String localizedName(AppLocalizations l10n) => switch (id) {
        'snow' => l10n.worldSnow,
        'desert' => l10n.worldDesert,
        'rain' => l10n.worldRain,
        'water' => l10n.worldWater,
        _ => l10n.worldJungle,
      };
  final String emoji;
  final String tagline;
  final ParticleKind particle;

  // App background gradient (dark / light).
  final Color bgTop;
  final Color bgBottom;
  final Color bgTopLight;
  final Color bgBottomLight;

  // UI accents.
  final Color accent;
  final Color accentDark;

  /// Deep version of the accent for text and icons on light backgrounds.
  final Color accentInk;
  final Color secondary;
  final Color surface;

  // Board.
  final Color cellA;
  final Color cellB;
  final Color cellBorder;
  final Color cellNumber;
  final Color cellFinal;
  final Color snakeCellTint;
  final Color ladderCellTint;
  final Color frame;
  final Color frameLight;
  final Color wood;
  final Color woodDark;
  final Color rung;

  /// Body / belly colour pairs for snakes.
  final List<(Color, Color)> snakes;

  /// Soft glow colour layered over the board (e.g. caustics, heat haze).
  final Color glow;

  final LadderStyle ladderStyle;
  final FrameStyle frameStyle;

  /// Extra cell tints mixed into the checkerboard so each world uses
  /// several colours (empty = plain two-tone).
  final List<Color> cellTints;

  LinearGradient background(Brightness b) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: b == Brightness.dark ? [bgTop, bgBottom] : [bgTopLight, bgBottomLight],
      );

  static const BoardTheme jungle = BoardTheme(
    id: 'jungle',
    name: 'Jungle',
    emoji: '🌴',
    tagline: 'Leaves drift through the canopy',
    particle: ParticleKind.leaves,
    bgTop: Color(0xFF143D2B),
    bgBottom: Color(0xFF07211A),
    bgTopLight: Color(0xFFBDEB9A),
    bgBottomLight: Color(0xFF5FC77A),
    accent: Color(0xFFFFC857),
    accentDark: Color(0xFFD99A1E),
    accentInk: Color(0xFF4A2B00),
    secondary: Color(0xFF3FA66B),
    surface: Color(0xFF1B4A36),
    cellA: Color(0xFFF4E9C8),
    cellB: Color(0xFFCFE8C6),
    cellBorder: Color(0xFF2E5B3E),
    cellNumber: Color(0xFF28412F),
    cellFinal: Color(0xFFFFD873),
    snakeCellTint: Color(0xFFFFB3A7),
    ladderCellTint: Color(0xFFB9F6CA),
    frame: Color(0xFF5A3617),
    frameLight: Color(0xFF8C5A2B),
    wood: Color(0xFF8C5A2B),
    woodDark: Color(0xFF5A3617),
    rung: Color(0xFFB07A3E),
    snakes: [
      (Color(0xFF2E8B57), Color(0xFFB7E4A3)),
      (Color(0xFF7B3FE4), Color(0xFFD9C2FF)),
      (Color(0xFFE2543B), Color(0xFFFFD2B0)),
      (Color(0xFF1E88E5), Color(0xFFB3E5FC)),
      (Color(0xFFD4A017), Color(0xFFFFF1B8)),
      (Color(0xFF8E24AA), Color(0xFFF3C5FF)),
    ],
    ladderStyle: LadderStyle.bamboo,
    frameStyle: FrameStyle.planks,
    cellTints: [Color(0xFFE9F5D0), Color(0xFFF9E7B8), Color(0xFFCDE9D8)],
  );

  static const BoardTheme snow = BoardTheme(
    id: 'snow',
    name: 'Snow',
    emoji: '❄️',
    tagline: 'Soft snowfall over a frozen board',
    particle: ParticleKind.snow,
    bgTop: Color(0xFF1B2A4A),
    bgBottom: Color(0xFF0B1226),
    bgTopLight: Color(0xFFD9EEFF),
    bgBottomLight: Color(0xFF8EC5F2),
    accent: Color(0xFF8FD3FF),
    accentDark: Color(0xFF3FA0E6),
    accentInk: Color(0xFF0E2E57),
    secondary: Color(0xFFBFD9FF),
    surface: Color(0xFF223A66),
    cellA: Color(0xFFF7FBFF),
    cellB: Color(0xFFD9EAF8),
    cellBorder: Color(0xFF7FA6CC),
    cellNumber: Color(0xFF1E3A5F),
    cellFinal: Color(0xFFBFE4FF),
    snakeCellTint: Color(0xFFCDBBFF),
    ladderCellTint: Color(0xFFB8F0E8),
    frame: Color(0xFF2E4A7A),
    frameLight: Color(0xFF5B7DB8),
    wood: Color(0xFF9FB8D9),
    woodDark: Color(0xFF4E6A96),
    rung: Color(0xFFC9DCF2),
    snakes: [
      (Color(0xFF5C6BC0), Color(0xFFD1D9FF)),
      (Color(0xFF26A69A), Color(0xFFB2DFDB)),
      (Color(0xFF8E24AA), Color(0xFFE1BEE7)),
      (Color(0xFF42A5F5), Color(0xFFBBDEFB)),
      (Color(0xFFEC407A), Color(0xFFF8BBD0)),
      (Color(0xFF78909C), Color(0xFFCFD8DC)),
    ],
    ladderStyle: LadderStyle.ice,
    frameStyle: FrameStyle.ice,
    cellTints: [Color(0xFFEAF2FF), Color(0xFFDDE8F7), Color(0xFFF4F8FF)],
    glow: Color(0x22FFFFFF),
  );

  static const BoardTheme desert = BoardTheme(
    id: 'desert',
    name: 'Desert',
    emoji: '🏜️',
    tagline: 'Sand drifts across sun-baked dunes',
    particle: ParticleKind.sand,
    bgTop: Color(0xFF4A2A14),
    bgBottom: Color(0xFF1F1008),
    bgTopLight: Color(0xFFFFE0A3),
    bgBottomLight: Color(0xFFFFA64D),
    accent: Color(0xFFFFB347),
    accentDark: Color(0xFFD97A1E),
    accentInk: Color(0xFF5C2500),
    secondary: Color(0xFFE07A5F),
    surface: Color(0xFF6B3E1E),
    cellA: Color(0xFFFFE9B8),
    cellB: Color(0xFFF2C88A),
    cellBorder: Color(0xFFA6652B),
    cellNumber: Color(0xFF5A2E0E),
    cellFinal: Color(0xFFFFD36B),
    snakeCellTint: Color(0xFFFFA98F),
    ladderCellTint: Color(0xFFD6F0A8),
    frame: Color(0xFF6E3A14),
    frameLight: Color(0xFFB36A2E),
    wood: Color(0xFFB36A2E),
    woodDark: Color(0xFF6E3A14),
    rung: Color(0xFFD99A5B),
    snakes: [
      (Color(0xFFC2572E), Color(0xFFFFCBA4)),
      (Color(0xFF8D6E63), Color(0xFFD7CCC8)),
      (Color(0xFFE6A100), Color(0xFFFFF0B3)),
      (Color(0xFF6D4C41), Color(0xFFBCAAA4)),
      (Color(0xFF2E7D32), Color(0xFFC8E6C9)),
      (Color(0xFFB71C1C), Color(0xFFFFCDD2)),
    ],
    ladderStyle: LadderStyle.rope,
    frameStyle: FrameStyle.sandstone,
    cellTints: [Color(0xFFFFE3A8), Color(0xFFF6CF8E), Color(0xFFFFEFC6)],
    glow: Color(0x22FF9A3C),
  );

  static const BoardTheme rain = BoardTheme(
    id: 'rain',
    name: 'Rain',
    emoji: '🌧️',
    tagline: 'A monsoon drums on the board',
    particle: ParticleKind.rain,
    bgTop: Color(0xFF26323F),
    bgBottom: Color(0xFF0E141C),
    bgTopLight: Color(0xFFCFE3F2),
    bgBottomLight: Color(0xFF86A9C9),
    accent: Color(0xFF9EE6FF),
    accentDark: Color(0xFF3BA7D6),
    accentInk: Color(0xFF102F45),
    secondary: Color(0xFF7BC8A4),
    surface: Color(0xFF34465A),
    cellA: Color(0xFFE6EEF4),
    cellB: Color(0xFFC6D5E2),
    cellBorder: Color(0xFF5B7489),
    cellNumber: Color(0xFF1F2F3F),
    cellFinal: Color(0xFFB7F0FF),
    snakeCellTint: Color(0xFFFFB8C6),
    ladderCellTint: Color(0xFFC1F0D0),
    frame: Color(0xFF2B3A4A),
    frameLight: Color(0xFF55708A),
    wood: Color(0xFF7A8FA6),
    woodDark: Color(0xFF3F5468),
    rung: Color(0xFFA5B8CC),
    snakes: [
      (Color(0xFF00897B), Color(0xFFB2DFDB)),
      (Color(0xFF5E35B1), Color(0xFFD1C4E9)),
      (Color(0xFF039BE5), Color(0xFFB3E5FC)),
      (Color(0xFF43A047), Color(0xFFC8E6C9)),
      (Color(0xFFE53935), Color(0xFFFFCDD2)),
      (Color(0xFF6D4C41), Color(0xFFD7CCC8)),
    ],
    ladderStyle: LadderStyle.steel,
    frameStyle: FrameStyle.steel,
    cellTints: [Color(0xFFDDE6EE), Color(0xFFCAD6E2), Color(0xFFE9EFF4)],
    glow: Color(0x1A9EE6FF),
  );

  static const BoardTheme water = BoardTheme(
    id: 'water',
    name: 'Water',
    emoji: '🌊',
    tagline: 'Bubbles rise through sunlit water',
    particle: ParticleKind.bubbles,
    bgTop: Color(0xFF0B4F6C),
    bgBottom: Color(0xFF032030),
    bgTopLight: Color(0xFFB9F0FF),
    bgBottomLight: Color(0xFF4FB9E5),
    accent: Color(0xFF5FE3D0),
    accentDark: Color(0xFF17A99A),
    accentInk: Color(0xFF033A42),
    secondary: Color(0xFF58C7F3),
    surface: Color(0xFF0F6A8A),
    cellA: Color(0xFFDDF6FF),
    cellB: Color(0xFFB6E7F7),
    cellBorder: Color(0xFF2E8BB0),
    cellNumber: Color(0xFF0B3C52),
    cellFinal: Color(0xFFFFE9A8),
    snakeCellTint: Color(0xFFFFB0B0),
    ladderCellTint: Color(0xFFC6FFE6),
    frame: Color(0xFF0C4A63),
    frameLight: Color(0xFF2E8BB0),
    wood: Color(0xFFCFA66B),
    woodDark: Color(0xFF8A6534),
    rung: Color(0xFFE6C98F),
    snakes: [
      (Color(0xFF00ACC1), Color(0xFFB2EBF2)),
      (Color(0xFF7E57C2), Color(0xFFD1C4E9)),
      (Color(0xFFFF7043), Color(0xFFFFCCBC)),
      (Color(0xFF26A69A), Color(0xFFB2DFDB)),
      (Color(0xFFFFCA28), Color(0xFFFFF3C4)),
      (Color(0xFFEC407A), Color(0xFFF8BBD0)),
    ],
    ladderStyle: LadderStyle.coral,
    frameStyle: FrameStyle.coral,
    cellTints: [Color(0xFFD2F2FF), Color(0xFFBDEAF8), Color(0xFFE3F8FF)],
    glow: Color(0x2A5FE3D0),
  );

  static const List<BoardTheme> all = [jungle, snow, desert, rain, water];

  /// Default snake palette (the jungle one).
  static List<(Color, Color)> get jungleSnakes => jungle.snakes;

  static BoardTheme byId(String? id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return jungle;
  }
}
