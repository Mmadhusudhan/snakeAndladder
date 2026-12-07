import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snakes_ladders/core/theme/app_theme.dart';
import 'package:snakes_ladders/features/game/components/move_log.dart';
import 'package:snakes_ladders/features/game/models/game_state.dart';
import 'package:snakes_ladders/features/game/models/player.dart';

void main() {
  testWidgets('shows the latest non-roll events, newest first, capped', (tester) async {
    const players = [Player(id: 'a', name: 'Ann', colorIndex: 0), Player(id: 'b', name: 'Ben', colorIndex: 1)];
    final state = GameState(
      players: players,
      events: [
        for (var i = 0; i < 6; i++) GameEvent(type: GameEventType.moved, playerIndex: i % 2, message: 'move $i'),
        const GameEvent(type: GameEventType.rolled, playerIndex: 0, message: 'rolled 3'),
        const GameEvent(type: GameEventType.snake, playerIndex: 0, message: 'bitten'),
      ],
    );
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: Scaffold(body: SizedBox(height: 300, child: MoveLog(state: state, max: 3)))));
    expect(find.text('bitten'), findsOneWidget);
    expect(find.text('move 5'), findsOneWidget);
    expect(find.text('move 4'), findsOneWidget);
    expect(find.text('move 3'), findsNothing);
    expect(find.text('rolled 3'), findsNothing);
    final bitten = tester.getTopLeft(find.text('bitten'));
    final m5 = tester.getTopLeft(find.text('move 5'));
    expect(bitten.dy, lessThan(m5.dy));
  });

  testWidgets('empty state', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: MoveLog(state: GameState(players: const [Player(id: 'a', name: 'A', colorIndex: 0), Player(id: 'b', name: 'B', colorIndex: 1)])))));
    expect(find.text('Roll to start the race!'), findsOneWidget);
  });
}
