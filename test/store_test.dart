import 'package:flutter_test/flutter_test.dart';
import 'package:unlock_numbers/game/model.dart';
import 'package:unlock_numbers/game/solver.dart';
import 'package:unlock_numbers/resources/catalog.dart';
import 'package:unlock_numbers/services/save.dart';
import 'package:unlock_numbers/services/game_store.dart';

class MemoryFile implements SaveFile {
  Json? data;
  @override
  Future<Json?> read() async => data;
  @override
  Future<void> write(Json value) async {
    data = value;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'locales have matching keys and tokens; environments share UI assets and colors',
    () async {
      final c = await Catalog.load();
      expect(c.languages.length, 3);
      for (final texts in c.languages.values) {
        expect(
          texts.entries.keys.toSet(),
          c.languages.values.first.entries.keys.toSet(),
        );
        for (final k in texts.entries.keys) {
          Set<String> vars(String v) =>
              RegExp(r'\{\w+\}').allMatches(v).map((m) => m[0]!).toSet();
          expect(
            vars(texts.entries[k]!),
            vars(c.languages.values.first.entries[k]!),
          );
        }
      }
      final looks = c.themes.values.toList();
      expect(looks[0].image('scene'), isNot(looks[1].image('scene')));
      for (final name in [
        'logo',
        'lock',
        'map',
        'guide',
        'challenge',
        'shop',
        'portrait',
      ]) {
        expect(looks[0].image(name), looks[1].image(name));
      }
      for (var i = 0; i < 6; i++) {
        expect(looks[0].pigment(i), looks[1].pigment(i));
      }
    },
  );
  test(
    'cancelled and repeated commerce, hint and slot limits survive restarts',
    () async {
      final c = await Catalog.load(), file = MemoryFile();
      final s = await GameStore.open(c, save: file);
      final initial = s.account.coins;
      await s.start(false, 1);
      final pack = c.economy['products'][0];
      expect(await s.buy(pack['id'], () async => false), null);
      expect(s.account.coins, initial);
      await Future.wait([
        s.buy(pack['id'], () async => true),
        s.buy(pack['id'], () async => true),
      ]);
      expect(s.account.coins, initial + pack['amount']);
      expect(s.account.receipts.length, 1);
      await s.unlock(false, byAd: true, confirm: () async => false);
      expect(s.account.campaign!.board.capacity, 5);
      await s.unlock(false, byAd: false, confirm: () async => true);
      final balance = s.account.coins;
      await s.unlock(false, byAd: false, confirm: () async => true);
      expect(s.account.coins, balance);
      for (int i = 0; i < 3; i++) {
        expect(
          (await s.hint(false, byAd: true, confirm: () async => true))!.status,
          SearchStatus.found,
        );
      }
      expect(await s.hint(false, byAd: true, confirm: () async => true), null);
      for (int i = 0; i < 4; i++) {
        await s.hint(false, byAd: false, confirm: () async => true);
      }
      expect(s.account.coins, balance - 4);
      final restored = await GameStore.open(c, save: file);
      final a = restored.account.campaign!;
      expect(a.board.capacity, 6);
      expect(a.board.adHints, 3);
      for (final id in a.level.route) {
        await restored.take(false, id);
      }
      final reward = restored.account.coins;
      expect(restored.account.campaign!.settled, true);
      await restored.take(false, a.level.route.last);
      expect(restored.account.coins, reward);
      await restored.start(false, 2);
      expect(restored.account.campaign!.board.capacity, 5);
    },
  );
}
