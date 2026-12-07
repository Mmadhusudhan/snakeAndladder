/// Global switch for never-ending ambient animations (particles, idle
/// character cycles, hero loops). Widget tests turn it off so
/// `pumpAndSettle` can settle; the game's own move animations are
/// unaffected.
class LiveAnimations {
  LiveAnimations._();

  static bool enabled = true;
}
