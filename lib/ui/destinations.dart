import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../game/model.dart';
import 'components.dart';
import 'realm.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), s = r.store;
    return PageFrame(
      'shop',
      Column(
        children: [
          Text(
            r.tr('wallet', {'n': s.account.coins}),
            style: TextStyle(
              color: r.art.color('gold'),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(r.tr('demoStore'), textAlign: TextAlign.center),
          ),
          LayoutBuilder(
            builder: (c, b) {
              final cols = b.maxWidth >= 480 ? 3 : 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final p in s.catalog.economy['products'])
                    SizedBox(
                      width: (b.maxWidth - 10 * (cols - 1)) / cols,
                      child: Container(
                        decoration: frame(r.art),
                        padding: const EdgeInsets.all(9),
                        child: Column(
                          children: [
                            Art(p['art'], height: 51),
                            Text(
                              r.tr.number(p['amount']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 21,
                              ),
                            ),
                            Text(
                              r.tr('goldCoins'),
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 5),
                            GameButton(
                              r.tr('price', {'price': p['demoPrice']}),
                              () async {
                                final ok = await s.buy(
                                  p['id'],
                                  () => confirm(
                                    c,
                                    r.tr('buyTitle'),
                                    r.tr('buyBody', {'n': p['amount']}),
                                    r.tr('confirmBuy'),
                                  ),
                                );
                                if (c.mounted && ok == true) {
                                  r.sound('reward');
                                  announce(c, 'bought');
                                }
                              },
                              primary: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c);
    const icons = [
      Icons.touch_app_outlined,
      Icons.open_with,
      Icons.looks_two_outlined,
      Icons.calculate_outlined,
      Icons.view_week_outlined,
      Icons.emoji_events_outlined,
    ];
    return PageFrame(
      'guide',
      Column(
        children: List.generate(
          icons.length,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: frame(r.art),
            child: ListTile(
              leading: Icon(icons[i], color: r.art.color('gold')),
              title: Text(
                r.tr('g${i + 1}'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                r.tr('d${i + 1}', {'n': r.store.catalog.economy['firstClear']}),
              ),
              contentPadding: const EdgeInsets.all(10),
            ),
          ),
        ),
      ),
    );
  }
}

class ChallengePage extends StatelessWidget {
  const ChallengePage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), a = r.store.account.challenge;
    final n = a == null ? 1 : a.level.number + (a.settled ? 1 : 0);
    return PageFrame(
      'endless',
      Container(
        decoration: frame(r.art),
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Art('challenge', height: 155),
            const SizedBox(height: 12),
            Text(
              r.tr('challengeStage', {'n': n}),
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            Text(
              r.tr(
                n < 3
                    ? 'easy'
                    : n < 5
                    ? 'medium'
                    : 'hard',
              ),
            ),
            Text(r.tr('runWins', {'n': n - 1})),
            const SizedBox(height: 18),
            GameButton(
              r.tr(a != null && !a.settled ? 'resume' : 'play'),
              () => r.start(true, n),
              primary: true,
              icon: Icons.play_arrow_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  ScrollController? controller;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller ??= ScrollController(
      initialScrollOffset: math.max(
        0,
        (Realm.of(context).store.account.next - 2) * 90.0,
      ),
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), a = r.store.account;
    return PageFrame(
      'map',
      ClipRRect(
        borderRadius: BorderRadius.circular(r.art.metric('panelRadius')),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: controller!,
              builder: (c, _) => Image.asset(
                r.art.image('mapScene'),
                fit: BoxFit.cover,
                alignment: Alignment(
                  0,
                  .35 *
                      math.sin(
                        (controller!.hasClients ? controller!.offset : 0) /
                            2100,
                      ),
                ),
              ),
            ),
            ColoredBox(color: r.art.color('shadow')),
            ListView.builder(
              reverse: true,
              controller: controller,
              itemExtent: 90,
              itemCount: Level.total,
              itemBuilder: (c, i) {
                final n = i + 1, locked = n > a.next;
                double x(int j) => .5 + .26 * math.sin(j * math.pi / 3);
                return CustomPaint(
                  painter: _Road(
                    x(i - 1),
                    x(i),
                    x(i + 1),
                    r.art.color('border'),
                    r.art.color('goldDark'),
                  ),
                  child: Align(
                    alignment: Alignment(x(i) * 2 - 1, 0),
                    child: Semantics(
                      button: true,
                      label: r.tr(locked ? 'levelLocked' : 'stage', {'n': n}),
                      child: InkWell(
                        onTap: locked
                            ? null
                            : () async {
                                if (a.campaign != null &&
                                    !a.campaign!.settled &&
                                    a.campaign!.level.number != n &&
                                    !await confirm(
                                      c,
                                      r.tr('replace'),
                                      r.tr('replaceBody'),
                                      r.tr('play'),
                                    ))
                                  return;
                                await r.start(false, n);
                              },
                        child: Container(
                          width: 84,
                          height: 67,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                r.art.image(locked ? 'mapLock' : 'levelMedal'),
                              ),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: locked
                              ? Align(
                                  alignment: const Alignment(0, .76),
                                  child: Text(
                                    r.tr.number(n),
                                    style: TextStyle(
                                      color: r.art.color('light'),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          color: r.art.color('deep'),
                                          blurRadius: 3,
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      r.tr.number(n),
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: r.art.color('light'),
                                      ),
                                    ),
                                    Stars(a.cleared[n.toString()] ?? 0),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      scroll: false,
    );
  }
}

class _Road extends CustomPainter {
  final double prev, x, next;
  final Color side, top;
  _Road(this.prev, this.x, this.next, this.side, this.top);
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final path = Path()
      ..moveTo((next + x) * w / 2, 0)
      ..cubicTo(x * w, h * .25, x * w, h * .25, x * w, h * .5)
      ..cubicTo(x * w, h * .75, x * w, h * .75, (prev + x) * w / 2, h);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..color = side;
    canvas.drawPath(path, p);
    p
      ..color = top
      ..strokeWidth = 9;
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_Road old) => old.x != x || old.top != top;
}
