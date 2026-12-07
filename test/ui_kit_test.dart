import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snakes_ladders/core/responsive.dart';
import 'package:snakes_ladders/core/theme/app_theme.dart';
import 'package:snakes_ladders/core/theme/board_theme.dart';
import 'package:snakes_ladders/core/widgets/game_ui.dart';
import 'package:snakes_ladders/core/widgets/themed_background.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('Responsive', () {
    test('size classes', () {
      expect(Responsive.fromWidth(400), ScreenSize.compact);
      expect(Responsive.fromWidth(800), ScreenSize.medium);
      expect(Responsive.fromWidth(1400), ScreenSize.expanded);
    });

    testWidgets('ResponsiveCenter caps width wider on tablets', (tester) async {
      Future<double> widthAt(double screen) async {
        tester.view.physicalSize = Size(screen, 900);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(const MaterialApp(home: ResponsiveCenter(maxWidth: 500, child: SizedBox.expand())));
        return tester.getSize(find.byType(SizedBox)).width;
      }

      addTearDown(tester.view.reset);
      expect(await widthAt(400), 400);
      expect(await widthAt(1200), 650);
    });
  });

  group('light theme contrast', () {
    for (final board in BoardTheme.all) {
      test('${board.id}: text and accent readable on the light background', () {
        final theme = AppTheme.light(board);
        final bg = board.bgBottomLight;
        final body = theme.textTheme.bodyMedium!.color!;
        expect(_contrast(body, bg), greaterThan(4.5), reason: 'body text on ${board.id}');
        expect(_contrast(board.accentInk, bg), greaterThan(4.5), reason: 'accent ink on ${board.id}');
        expect(theme.appBarTheme.titleTextStyle!.color, board.accentInk);
      });
    }
  });

  group('GlassButton', () {
    testWidgets('fires onPressed, disabled when null, works with .icon', (tester) async {
      var taps = 0;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(BoardTheme.snow),
        home: Scaffold(
          body: ThemedBackground(
            particles: false,
            child: Column(
              children: [
                GlassButton(onPressed: () => taps++, child: const Text('GO')),
                GlassButton.icon(onPressed: null, icon: const Icon(Icons.star), label: const Text('OFF'), primary: false),
                GlassCard(onTap: () => taps += 10, child: const Text('card')),
              ],
            ),
          ),
        ),
      ));
      await tester.tap(find.text('GO'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(taps, 1);
      await tester.tap(find.text('OFF'));
      await tester.pump();
      expect(taps, 1);
      await tester.tap(find.text('card'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(taps, 11);
      expect(find.byType(OutlinedTitle), findsNothing);
    });

    testWidgets('OutlinedTitle renders', (tester) async {
      await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: const Scaffold(body: OutlinedTitle('SNAKES'))));
      expect(find.text('SNAKES'), findsNWidgets(2));
    });
  });
}
