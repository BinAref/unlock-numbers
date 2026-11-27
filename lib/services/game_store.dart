import 'dart:math';
import 'package:flutter/foundation.dart';
import '../resources/catalog.dart';
import '../game/account.dart';
import '../game/model.dart';
import '../game/engine.dart';
import '../game/levels.dart';
import '../game/solver.dart';
import 'commerce.dart';
import 'save.dart';

class GameStore extends ChangeNotifier {
  final Catalog catalog;
  final SaveFile file;
  final Commerce commerce;
  final LevelRepository levels;
  Account account;
  bool busy = false;
  GameStore(this.catalog, this.account, this.file, this.commerce, this.levels);
  static Future<GameStore> open(
    Catalog c, {
    SaveFile? save,
    Commerce? commerce,
    LevelRepository? levels,
    bool reduced = false,
  }) async {
    final file = save ?? LocalSave(), saved = await file.read();
    final a = saved == null
        ? Account(
            coins: c.economy['startingCoins'],
            lang: c.defaultLang,
            theme: c.defaultTheme,
            prefs: {
              'music': true,
              'sound': true,
              'vibrate': false,
              'reduce': reduced,
            },
            cleared: {},
            receipts: [],
          )
        : Account.fromJson(saved);
    if (!c.languages.containsKey(a.lang)) a.lang = c.defaultLang;
    if (!c.themes.containsKey(a.theme)) a.theme = c.defaultTheme;
    return GameStore(
      c,
      a,
      file,
      commerce ?? DemoCommerce(),
      levels ?? LevelRepository(),
    );
  }

  Texts get text => catalog.languages[account.lang]!;
  ArtDirection get art => catalog.themes[account.theme]!;
  int get price => catalog.economy['assistPrice'];
  int get adLimit => catalog.economy['adHintLimit'];
  Future<T?> _transaction<T>(Future<T?> Function(Account) update) async {
    if (busy) return null;
    busy = true;
    try {
      final next = Account.fromJson(account.toJson());
      final result = await update(next);
      if (result == null) return null;
      await file.write(next.toJson());
      account = next;
      notifyListeners();
      return result;
    } finally {
      busy = false;
    }
  }

  Future<bool?> edit(void Function(Account) modify) => _transaction((a) async {
    modify(a);
    return true;
  });
  Future<bool?> start(bool run, int n, {bool reset = false}) => _transaction((
    a,
  ) async {
    final prior = a.attempt(run);
    if (run && !catalog.endlessAvailable) return null;
    if (!run && n > a.next) return null;
    if (prior != null && prior.level.number == n && !reset && !prior.settled)
      return true;
    final l = run
        ? await levels.challenge(n, Random.secure().nextInt(1 << 30))
        : await levels.campaign(n);
    a.setAttempt(run, Attempt(l, BoardState.start(l)));
    return true;
  });
  void _settle(Account a, Attempt attempt) {
    if (attempt.settled || outcome(attempt.board) != Outcome.won) return;
    final l = attempt.level, key = l.number.toString();
    attempt.stars = max(1, 3 - attempt.board.assists);
    attempt.reward = l.challenge || !a.cleared.containsKey(key)
        ? catalog.economy['firstClear']
        : 0;
    a.coins += attempt.reward;
    attempt.settled = true;
    if (!l.challenge) {
      a.cleared[key] = max(a.cleared[key] ?? 0, attempt.stars);
      a.next = max(a.next, min(Level.total, l.number + 1));
    }
  }

  Future<Move?> take(bool run, int id) => _transaction((a) async {
    final game = a.attempt(run)!;
    final m = extract(game.level, game.board, id);
    if (m == null) return null;
    game.board = m.board;
    _settle(a, game);
    return m;
  });
  Future<Move?> swap(bool run, int i, int j) => _transaction((a) async {
    final game = a.attempt(run)!;
    if (a.coins < price) return null;
    final m = swapTiles(game.level, game.board, i, j);
    if (m == null) return null;
    a.coins -= price;
    game.board = m.board;
    _settle(a, game);
    return m;
  });
  Future<bool?> unlock(
    bool run, {
    required bool byAd,
    required Confirm confirm,
  }) => _transaction((a) async {
    final game = a.attempt(run)!, s = extraSlot(game.board);
    if (s == null || !byAd && a.coins < price) return null;
    if (byAd) {
      if (!await commerce.rewarded('slot', confirm)) return null;
    } else {
      a.coins -= price;
    }
    game.board = s;
    return true;
  });
  Future<Solution?> hint(
    bool run, {
    required bool byAd,
    required Confirm confirm,
  }) async {
    Solution? failure;
    final value = await _transaction<Solution>((a) async {
      final game = a.attempt(run)!, s = game.board;
      if (outcome(s) != Outcome.playing ||
          (byAd ? s.adHints >= adLimit : a.coins < price))
        return null;
      final result = await compute(solveAttempt, game);
      if (result.status != SearchStatus.found || result.route.isEmpty) {
        failure = result;
        return null;
      }
      if (byAd) {
        if (!await commerce.rewarded('hint', confirm)) return null;
      } else {
        a.coins -= price;
      }
      game.board = s.copy(
        adHints: s.adHints + (byAd ? 1 : 0),
        assists: s.assists + 1,
      );
      return result;
    });
    return value ?? failure;
  }

  Future<bool?> buy(String product, Confirm confirm) => _transaction((a) async {
    final packs = (catalog.economy['products'] as List).where(
      (p) => p['id'] == product,
    );
    if (packs.isEmpty) return null;
    final receipt = await commerce.purchase(product, confirm);
    if (receipt == null ||
        receipt.product != product ||
        a.receipts.contains(receipt.id))
      return null;
    a.coins += packs.first['amount'] as int;
    a.receipts.add(receipt.id);
    return true;
  });
}
