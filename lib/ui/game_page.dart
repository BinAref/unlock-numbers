import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../game/model.dart';
import '../game/engine.dart';
import '../game/solver.dart';
import 'components.dart';
import 'realm.dart';
import 'tile.dart';
import 'reference_scene.dart';
import 'celebration.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => GamePageState();
}

class GamePageState extends State<GamePage> with WidgetsBindingObserver {
  final boardKeys = <int, GlobalKey>{}, rackKeys = <int, GlobalKey>{};
  bool moving = false, swapping = false, dialogUp = false, backgrounded = false;
  int? first, hint;
  List<int>? staged;
  Set<int> flashing = {};
  Realm get r => Realm.of(context);
  Attempt get game => r.store.account.attempt(r.run)!;
  bool get reduced => r.store.account.prefs['reduce']!;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) endCheck();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) {
      backgrounded = true;
    }
    if (s == AppLifecycleState.resumed && backgrounded) {
      backgrounded = false;
      if (mounted &&
          !moving &&
          !dialogUp &&
          ModalRoute.of(context)?.isCurrent == true)
        pause();
    }
  }

  Rect? bounds(GlobalKey? key) {
    final box = key?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> fly(Level level, int id, Rect? from, Rect? to) async {
    if (reduced || from == null || to == null) return;
    final duration = r.art.motion('pick'),
        overlay = Overlay.of(context),
        done = Completer<void>();
    final entry = OverlayEntry(
      builder: (_) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: duration,
        curve: Curves.easeOutCubic,
        onEnd: () {
          if (!done.isCompleted) done.complete();
        },
        builder: (c, t, _) {
          final rect = Rect.lerp(from, to, t)!;
          return Positioned.fromRect(
            rect: rect,
            child: IgnorePointer(
              child: Material(
                type: MaterialType.transparency,
                child: NumberTile(level, id),
              ),
            ),
          );
        },
      ),
    );
    overlay.insert(entry);
    try {
      await done.future.timeout(
        duration + const Duration(milliseconds: 130),
        onTimeout: () {},
      );
    } finally {
      entry.remove();
      entry.dispose();
    }
  }

  Future<void> matches(Move move, List<int> input) async {
    final items = [...input];
    for (final pair in move.pairs) {
      if (!mounted) return;
      setState(() {
        staged = [...items];
        flashing = pair.toSet();
      });
      r.sound('match');
      if (!reduced) await Future<void>.delayed(r.art.motion('match'));
      items.removeWhere(pair.contains);
    }
  }

  Future<void> take(int id) async {
    if (moving || swapping || dialogUp || r.store.busy) return;
    final l = game.level, s = game.board;
    final from = bounds(boardKeys[id]), to = bounds(rackKeys[s.tray.length]);
    setState(() {
      moving = true;
      hint = null;
      staged = [...s.tray];
    });
    try {
      final move = await r.store.take(r.run, id);
      if (!mounted || move == null) return;
      r.sound('pick');
      await fly(l, id, from, to);
      if (mounted) await matches(move, [...s.tray, id]);
    } finally {
      if (mounted) {
        setState(() {
          moving = false;
          staged = null;
          flashing = {};
        });
        await endCheck();
      }
    }
  }

  Future<void> swapAt(int i) async {
    if (!swapping || moving) return;
    if (first == null || first == i) {
      setState(() => first = first == i ? null : i);
      return;
    }
    final j = first!, s = game.board, l = game.level;
    final a = bounds(rackKeys[i]), b = bounds(rackKeys[j]);
    setState(() {
      moving = true;
      staged = [...s.tray];
      swapping = false;
      first = null;
    });
    try {
      final m = await r.store.swap(r.run, i, j);
      if (!mounted || m == null) return;
      await Future.wait([fly(l, s.tray[i], a, b), fly(l, s.tray[j], b, a)]);
      final reordered = [...s.tray];
      reordered[i] = s.tray[j];
      reordered[j] = s.tray[i];
      if (mounted) await matches(m, reordered);
    } finally {
      if (mounted) {
        setState(() {
          moving = false;
          staged = null;
          flashing = {};
        });
        await endCheck();
      }
    }
  }

  Future<String?> menu(
    String heading,
    String? body,
    List<({String id, String label})> choices, {
    bool dismiss = true,
    Widget? mark,
  }) async {
    final realm = r;
    dialogUp = true;
    try {
      return await showDialog<String>(
        context: context,
        barrierDismissible: dismiss,
        builder: (c) => PopScope(
          canPop: dismiss,
          child: AlertDialog(
            title: Text(heading, textAlign: TextAlign.center),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?mark,
                if (body != null) ...[
                  Text(body, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                ],
                for (final entry in choices)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: SizedBox(
                      width: double.infinity,
                      child: GameButton(
                        entry.label,
                        () => Navigator.pop(c, entry.id),
                        primary: entry == choices.first,
                      ),
                    ),
                  ),
                if (dismiss)
                  TextButton(
                    onPressed: () => Navigator.pop(c),
                    child: Text(realm.tr('cancel')),
                  ),
              ],
            ),
          ),
        ),
      );
    } finally {
      dialogUp = false;
    }
  }

  Future<void> assist(String key) async {
    if (moving || dialogUp) return;
    if (key == 'swap' && swapping) {
      setState(() {
        swapping = false;
        first = null;
      });
      await endCheck();
      return;
    }
    final s = game.board, store = r.store, run = r.run;
    if (key == 'swap' && (s.tray.length < 2 || s.swapped) ||
        key == 'slot' && extraSlot(s) == null ||
        key == 'hint' && outcome(s) != Outcome.playing)
      return;
    final allowAd = key == 'slot' || key == 'hint' && s.adHints < store.adLimit;
    final choice = await menu(r.tr(key), r.tr('${key}Body'), [
      (id: 'coin', label: r.tr('coinCost', {'n': store.price})),
      if (allowAd)
        (
          id: 'ad',
          label: key == 'hint'
              ? '${r.tr('watch')} · ${r.tr('adLeft', {'n': store.adLimit - s.adHints})}'
              : r.tr('watch'),
        ),
    ]);
    if (!mounted) return;
    if (choice == null) {
      await endCheck();
      return;
    }
    final ad = choice == 'ad';
    if (!ad && store.account.coins < store.price) {
      announce(context, 'needCoins');
      await endCheck();
      return;
    }
    if (key == 'swap') {
      setState(() {
        swapping = true;
        first = null;
        hint = null;
      });
      return;
    }
    setState(() => moving = true);
    Future<bool> watch() => mounted
        ? confirm(context, r.tr('adTitle'), r.tr('adBody'), r.tr('completeAd'))
        : Future.value(false);
    try {
      if (key == 'slot') {
        final ok = await store.unlock(run, byAd: ad, confirm: watch);
        if (mounted && ok == true) {
          r.sound('reward');
          announce(context, ad ? 'watched' : 'slotReady');
        }
      } else {
        final result = await store.hint(run, byAd: ad, confirm: watch);
        if (mounted && result != null) {
          if (result.status == SearchStatus.found) {
            setState(() => hint = result.route.first);
            announce(context, ad ? 'watched' : 'hintReady');
          } else {
            announce(
              context,
              result.status == SearchStatus.limit ? 'hintLimit' : 'hintNone',
            );
          }
        }
      }
    } finally {
      if (mounted) {
        setState(() => moving = false);
        await endCheck();
      }
    }
  }

  Future<void> pause() async {
    if (!mounted ||
        moving ||
        dialogUp ||
        ModalRoute.of(context)?.isCurrent != true)
      return;
    if (outcome(game.board) != Outcome.playing) {
      await endCheck();
      return;
    }
    final choice = await menu(r.tr('paused'), null, [
      for (final k in ['resume', 'restart', 'home']) (id: k, label: r.tr(k)),
    ]);
    if (!mounted) return;
    if (choice == 'home') {
      r.go(Screen.home);
    } else if (choice == 'restart') {
      final yes = await confirm(
        context,
        r.tr('restart'),
        r.tr('restartBody'),
        r.tr('restart'),
      );
      if (mounted && yes)
        await r.start(r.run, r.run ? 1 : game.level.number, reset: true);
    }
  }

  Future<void> endCheck() async {
    if (!mounted ||
        dialogUp ||
        swapping ||
        ModalRoute.of(context)?.isCurrent != true)
      return;
    final a = game, s = a.board, o = outcome(s);
    if (o == Outcome.playing) return;
    final run = r.run, l = a.level, k = run ? 'challengeStage' : 'stage';
    if (o == Outcome.won) {
      r.sound('win');
      final action = await menu(
        r.tr('won'),
        r.tr(k, {'n': l.number}),
        [
          if (run || l.number < Level.total)
            (id: 'next', label: r.tr('continue')),
          (id: 'home', label: r.tr('home')),
        ],
        dismiss: false,
        mark: Column(
          children: [
            VictoryMark(a.stars),
            if (a.reward > 0)
              Text(
                r.tr('reward', {'n': a.reward}),
                style: TextStyle(color: r.art.color('gold')),
              ),
          ],
        ),
      );
      if (!mounted) return;
      if (action == 'next') {
        await r.start(run, l.number + 1, reset: true);
      } else {
        r.go(Screen.home);
      }
    } else {
      final remaining = s.cells.any((v) => v != 0);
      final swapRescue = canRescueBySwap(l, s);
      final action =
          await menu(r.tr('lost'), r.tr(remaining ? 'full' : 'leftover'), [
            (id: 'restart', label: r.tr(run ? 'newRun' : 'restart')),
            if (extraSlot(s) != null) (id: 'slot', label: r.tr('slot')),
            if (swapRescue) (id: 'swap', label: r.tr('swap')),
            (id: 'home', label: r.tr('home')),
          ], dismiss: false);
      if (!mounted) return;
      if (action == 'restart') {
        await r.start(run, run ? 1 : l.number, reset: true);
      } else if (action == 'slot' || action == 'swap') {
        await assist(action!);
      } else {
        if (run) await r.store.edit((a) => a.challenge = null);
        if (mounted) r.go(Screen.home);
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    final realm = r,
        l = game.level,
        s = game.board,
        a = realm.art,
        tr = realm.tr;
    final tray = staged ?? s.tray,
        count = l.route.length,
        removed = count - s.cells.where((v) => v > 0).length;
    final n = l.size;
    final scene = 'game${n.clamp(2, 7)}';
    final account = realm.store.account;
    final rating = realm.run ? 0 : account.cleared[l.number.toString()] ?? 0;
    return ReferenceScene(
      scene,
      (layout) => [
        layout.label(
          'title',
          tr(realm.run ? 'challengeStage' : 'stage', {'n': l.number}),
        ),
        layout.place(
          'stars',
          Semantics(
            label: tr('stars', {'n': rating}),
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment(i - 1.0, 0),
                        minWidth: layout.rect('stars').width,
                        maxWidth: layout.rect('stars').width,
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                            i < rating
                                ? a.color('transparent')
                                : a.color('deep').withValues(alpha: .62),
                            BlendMode.srcATop,
                          ),
                          child: SceneArt('$scene-stars'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned.fromRect(
          rect: layout.rect('coins').inflate(layout.rect('coins').height * .16),
          child: InsetPanel(
            radius: 16,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: PlateText(tr.number(account.coins)),
            ),
          ),
        ),
        layout.place(
          'wallet',
          SceneAction(
            tr('wallet', {'n': account.coins}),
            moving ? null : () => realm.go(Screen.shop),
          ),
        ),
        layout.place('pause', SceneAction(tr('pause'), moving ? null : pause)),
        layout.place(
          'tools',
          Row(
            textDirection: TextDirection.ltr,
            children: [
              for (final tool in ['swap', 'slot', 'hint', 'guide'])
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final label = tr(
                        tool == 'swap' && swapping ? 'cancel' : tool,
                      );
                      final enabled =
                          !moving &&
                          !(tool == 'slot' && s.capacity == 6) &&
                          !(tool == 'swap' && (s.swapped || s.tray.length < 2));
                      return SceneAction(
                        label,
                        enabled
                            ? () async {
                                if (tool == 'guide') {
                                  await menu(
                                    tr('rules'),
                                    tr('d2') + '\n\n' + tr('playRule'),
                                    [(id: 'resume', label: tr('resume'))],
                                  );
                                } else {
                                  await assist(tool);
                                }
                              }
                            : null,
                        child: Opacity(
                          opacity: enabled ? 1 : .68,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Column(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: SceneArt(
                                    tool == 'guide' ? 'guide' : 'assist-$tool',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                Expanded(
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      const SceneArt('plaque'),
                                      FractionallySizedBox(
                                        widthFactor: .75,
                                        heightFactor: .84,
                                        child: PlateText(label),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        layout.place(
          'rack',
          Row(
            textDirection: TextDirection.ltr,
            children: [
              for (var i = 0; i < s.capacity; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Semantics(
                      label: tr('traySlot', {'n': i + 1}),
                      child: GestureDetector(
                        onTap: swapping && i < tray.length
                            ? () => swapAt(i)
                            : null,
                        child: Stack(
                          key: rackKeys.putIfAbsent(i, GlobalKey.new),
                          fit: StackFit.expand,
                          children: [
                            const SceneArt('slotWell'),
                            if (i < tray.length)
                              Padding(
                                padding: const EdgeInsets.all(2),
                                child: NumberTile(
                                  l,
                                  tray[i],
                                  highlight:
                                      flashing.contains(tray[i]) || first == i,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        layout.place(
          'board',
          ClipRRect(
            key: const ValueKey('boardAperture'),
            borderRadius: BorderRadius.circular(
              layout.rect('board').shortestSide * .037,
            ),
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: LayoutBuilder(
                  builder: (c, b) {
                    final gap = math.min(b.maxWidth / n * .045, 3.0);
                    return Directionality(
                      textDirection: TextDirection.ltr,
                      child: Column(
                        children: [
                          for (var row = 0; row < n; row++)
                            Expanded(
                              child: Row(
                                children: [
                                  for (var col = 0; col < n; col++)
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.all(gap / 2),
                                        child: Builder(
                                          builder: (context) {
                                            final i = row * n + col,
                                                flag = s.cells[i];
                                            return Semantics(
                                              label: flag == 0
                                                  ? tr('empty')
                                                  : boardTileLabel(
                                                      tr,
                                                      l,
                                                      i,
                                                      flag == 1,
                                                    ),
                                              button: flag == 2,
                                              enabled: flag == 2,
                                              child: GestureDetector(
                                                onTap:
                                                    flag == 2 &&
                                                        !moving &&
                                                        !swapping
                                                    ? () => take(i)
                                                    : null,
                                                child: SizedBox.expand(
                                                  key: boardKeys.putIfAbsent(
                                                    i,
                                                    GlobalKey.new,
                                                  ),
                                                  child: flag == 0
                                                      ? null
                                                      : NumberTile(
                                                          l,
                                                          i,
                                                          locked: flag == 1,
                                                          showArrows: true,
                                                          highlight: i == hint,
                                                        ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        layout.label(
          'progress',
          tr(
            swapping
                ? 'pickTwo'
                : hint != null
                ? 'hintReady'
                : 'progress',
            {'n': removed, 'total': count},
          ),
        ),
      ],
    );
  }
}
