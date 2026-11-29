import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:courtside/app.dart';
import 'package:courtside/data/match_repository.dart';
import 'package:courtside/state/app_controller.dart';

void main() {
  testWidgets(
    'setup and scoreboard fit portrait, landscape, enlarged text, and light/dark themes',
    (tester) async {
      final c = AppController(InMemoryMatchRepository());
      await c.load();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Light mode home golden
      await tester.pumpWidget(CourtsideApp(controller: c));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home.png'),
      );

      // Toggle to Dark mode from AppBar and verify dark golden
      await tester.tap(find.byTooltip('Switch to dark mode'));
      await tester.pumpAndSettle();
      expect(c.themeMode, ThemeMode.dark);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_dark.png'),
      );

      // Switch back to Light mode and proceed to Setup & Scoreboard
      await tester.tap(find.byTooltip('Switch to light mode'));
      await tester.pumpAndSettle();
      expect(c.themeMode, ThemeMode.light);

      await tester.tap(find.text('New match'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/setup.png'),
      );

      // Tap coin to verify 3D toss animation runs cleanly
      await tester.tap(find.text('Tap coin to toss'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Tossing...'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.textContaining('wins the toss'), findsOneWidget);

      // Keep Team A selected for deterministic scoreboard golden
      await tester.tap(
        find.descendant(
          of: find.byType(SegmentedButton<int>),
          matching: find.text('Team A'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Start match'));
      await tester.tap(find.text('Start match'));
      await tester.pumpAndSettle();
      expect(find.text('Team A'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/scoreboard.png'),
      );

      // Tap to score +1, long-press to undo, then score again
      await tester.tap(find.text('Team A'));
      await tester.pumpAndSettle();
      expect(c.active!.scores, [1, 0]);

      await tester.longPress(find.text('Team A'));
      await tester.pumpAndSettle();
      expect(c.active!.scores, [0, 0]);

      await tester.tap(find.text('Team A'));
      await tester.pumpAndSettle();
      expect(c.active!.scores, [1, 0]);

      for (final size in [const Size(320, 568), const Size(844, 390)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
