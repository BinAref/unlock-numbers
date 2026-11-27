import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unlock_numbers/game/levels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unlock_numbers/main.dart';
import 'package:unlock_numbers/resources/catalog.dart';
import 'package:unlock_numbers/services/game_store.dart';
import 'package:unlock_numbers/ui/tile.dart';
import 'store_test.dart' show MemoryFile;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalog catalog;
  final chapters = <String, String>{};
  LevelRepository levels() =>
      LevelRepository(reader: (path) async => chapters[path]!);
  setUpAll(() async {
    catalog = await Catalog.load();
    for (var i = 1; i <= 24; i++) {
      final path = 'assets/levels/chapter_$i.json';
      chapters[path] = await rootBundle.loadString(path);
    }
  });
  testWidgets(
    'language, daylight, demo purchase, win and next level through the normal UI',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = catalog,
          s = await GameStore.open(
            c,
            save: MemoryFile(),
            reduced: true,
            levels: levels(),
          );
      await tester.pumpWidget(KingdomApp(s, enableAudio: false));
      await tester.pumpAndSettle();
      Future<void> tap(String label) async {
        final f = find.text(label);
        await tester.ensureVisible(f.last);
        await tester.tap(f.last);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byTooltip(s.text('settings')));
      await tester.pumpAndSettle();
      await tap(s.text('language'));
      await tap('Türkçe');
      expect(s.account.lang, 'tr');
      await tap(s.text('theme'));
      await tap(s.text('themeDay'));
      expect(s.account.theme, 'day');
      await tap(s.text('home'));
      await tap(s.text('shop'));
      await tap(s.text('price', {'price': '3.99'}));
      await tap(s.text('cancel'));
      expect(s.account.coins, 12);
      await tap(s.text('price', {'price': '3.99'}));
      await tap(s.text('confirmBuy'));
      expect(s.account.coins, 1012);
      await tap(s.text('home'));
      await tap(s.text('play'));
      final l = s.account.campaign!.level;
      for (final id in l.route) {
        final tile = find.byWidgetPredicate(
          (w) => w is NumberTile && w.id == id && !w.locked,
        );
        await tester.tap(tile.last);
        await tester.pumpAndSettle();
      }
      expect(find.text(s.text('won')), findsOneWidget);
      await tap(s.text('continue'));
      expect(s.account.campaign!.level.number, 2);
      expect(tester.takeException(), null);
    },
  );
  testWidgets(
    'the gate follows availability and keeps campaign progress separate',
    (tester) async {
      for (final available in [false, true]) {
        final variant = Catalog(
          {
            ...catalog.registry,
            'modes': {
              'endless': {'enabled': available},
            },
          },
          catalog.economy,
          catalog.audio,
          catalog.languages,
          catalog.themes,
        );
        final s = await GameStore.open(
          variant,
          save: MemoryFile(),
          levels: levels(),
          reduced: true,
        );
        await s.start(false, 1);
        await tester.pumpWidget(
          KingdomApp(s, key: UniqueKey(), enableAudio: false),
        );
        await tester.pumpAndSettle();
        expect(find.byTooltip(s.text('theme')), findsNothing);
        expect(find.text(s.text('resume')), findsOneWidget);
        final gate = find.text(s.text('endless'));
        if (!available) {
          expect(gate, findsNothing);
          expect(await s.start(true, 1), isNull);
          continue;
        }
        await tester.tap(gate);
        await tester.pumpAndSettle();
        await tester.tap(find.text(s.text('play')));
        await tester.pumpAndSettle();
        final run = s.account.challenge!;
        expect(run.level.arrows, isNotNull);
        expect(run.level.challenge, isTrue);
        expect(s.account.campaign!.level.challenge, isFalse);
        final seed = run.level.seed;
        await s.start(true, 1);
        expect(s.account.challenge!.level.seed, seed);
      }
    },
  );
  testWidgets('nine board sizes fit small phones in all three languages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final lang in catalog.languages.keys) {
      final s = await GameStore.open(
        catalog,
        save: MemoryFile(),
        levels: levels(),
        reduced: true,
      );
      await s.edit((a) {
        a.lang = lang;
        a.next = 1200;
      });
      for (final n in [1, 13, 43, 105, 205, 341, 517, 713, 941]) {
        await s.start(false, n, reset: true);
        await tester.pumpWidget(
          KingdomApp(s, key: UniqueKey(), enableAudio: false),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(s.text('resume')));
        await tester.pumpAndSettle();
        expect(
          find.byType(NumberTile),
          findsNWidgets(s.account.campaign!.level.route.length),
        );
        final aperture = tester.getRect(
          find.byKey(const ValueKey('boardAperture')),
        );
        final level = s.account.campaign!.level;
        for (final element in find.byType(NumberTile).evaluate()) {
          final tile = element.widget as NumberTile;
          final tileFinder = find.byWidget(tile);
          final rect = tester.getRect(tileFinder);
          expect(rect.width, closeTo(rect.height, .02));
          expect(aperture.intersect(rect), rect);
          final engraving = find.descendant(
            of: tileFinder,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint && widget.painter is EnamelArrows,
            ),
          );
          expect(
            (tester.widget<CustomPaint>(engraving).painter as EnamelArrows)
                .mask,
            level.arrows![tile.id],
          );
        }
        expect(tester.takeException(), null);
      }
    }
  });
}
