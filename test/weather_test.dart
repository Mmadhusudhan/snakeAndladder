import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:snakes_ladders/core/theme/board_theme.dart';
import 'package:snakes_ladders/core/widgets/ambient_layer.dart';

void main() {
  test('weather painter draws every kind across a long time range', () {
    final particles = AmbientParticle.spawn(60, Random(3));
    for (final kind in ParticleKind.values) {
      for (final t in [0.0, 0.05, 4.2, 9.35, 11.1, 37.7, 59.9]) {
        final rec = ui.PictureRecorder();
        AmbientPainter(kind: kind, particles: particles, t: t).paint(ui.Canvas(rec), const ui.Size(390, 844));
        rec.endRecording().dispose();
      }
    }
    expect(particles.every((p) => p.depth >= 0 && p.depth <= 1), isTrue);
  });
}
