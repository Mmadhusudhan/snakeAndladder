import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:snakes_ladders/core/theme/board_theme.dart';
import 'package:snakes_ladders/features/game/board/board_frame_painter.dart';
import 'package:snakes_ladders/features/game/board/board_painter.dart';
import 'package:snakes_ladders/features/game/board/ladder_renderer.dart';
import 'package:snakes_ladders/features/game/models/board_config.dart';

void main() {
  test('every world has its own ladder and frame style and extra cell tints', () {
    expect(BoardTheme.all.map((t) => t.ladderStyle).toSet().length, 5);
    expect(BoardTheme.all.map((t) => t.frameStyle).toSet().length, 5);
    for (final t in BoardTheme.all) {
      expect(t.cellTints.length, greaterThanOrEqualTo(2), reason: t.id);
    }
  });

  test('ladders, frames and boards paint for every world without throwing', () {
    for (final theme in BoardTheme.all) {
      final layout = BoardLayout(size: 400, board: BoardConfig.classic, theme: theme);
      final rec = ui.PictureRecorder();
      final canvas = ui.Canvas(rec);
      layout.staticLayer();
      BoardPainter(layout: layout, time: 0.3, activeSnakeHead: 87, activeLadderBottom: 28, transitionProgress: 0.4).paint(canvas, const ui.Size(400, 400));
      for (final l in layout.ladders) {
        LadderRenderer(theme).paint(canvas, l, 40);
      }
      BoardFramePainter(theme: theme, cellSize: 40).paint(canvas, const ui.Size(400, 400));
      rec.endRecording().dispose();
      layout.dispose();
    }
  });
}
