import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../game/model.dart';
import 'components.dart';
import 'reference_scene.dart';
import 'realm.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const perPage = 9;
  int? page;
  void turn(int delta) {
    final next = (page! + delta).clamp(0, (Level.total - 1) ~/ perPage);
    if (next != page) setState(() => page = next);
  }

  Future<void> enter(int n) async {
    final r = Realm.of(context), attempt = r.store.account.campaign;
    if (attempt != null &&
        !attempt.settled &&
        attempt.level.number != n &&
        !await confirm(
          context,
          r.tr('replace'),
          r.tr('replaceBody'),
          r.tr('play'),
        ))
      return;
    if (mounted) await r.start(false, n);
  }

  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), account = r.store.account;
    page ??= (account.next.clamp(1, Level.total) - 1) ~/ perPage;
    final firstLevel = math.min(page! * perPage + 1, Level.total - perPage + 1);
    return GestureDetector(
      onVerticalDragEnd: (event) {
        final v = event.primaryVelocity ?? 0;
        if (v.abs() > 90) turn(v > 0 ? 1 : -1);
      },
      child: ReferenceScene(
        'map',
        (l) => [
          for (var i = 0; i < perPage; i++)
            l.place(
              'node$i',
              Builder(
                builder: (c) {
                  final n = firstLevel + i, locked = n > account.next;
                  final label = r.tr(locked ? 'levelLocked' : 'stage', {
                    'n': n,
                  });
                  return SceneAction(
                    label,
                    locked ? null : () => enter(n),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: n == account.next
                                  ? [
                                      r.art.color('goldDark'),
                                      r.art.color('ink'),
                                    ]
                                  : [r.art.color('panel'), r.art.color('deep')],
                            ),
                            border: Border.all(
                              color: r.art.color(
                                n == account.next ? 'goldLight' : 'goldDark',
                              ),
                              width: n == account.next ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.all(
                              Radius.elliptical(
                                l.rect('node$i').width * .5,
                                l.rect('node$i').height * .58,
                              ),
                            ),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: .7,
                          heightFactor: .86,
                          child: Column(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (locked)
                                      Icon(
                                        Icons.lock_rounded,
                                        color: r.art.color('muted'),
                                        size: 10,
                                      ),
                                    Flexible(child: PlateText(r.tr.number(n))),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: FittedBox(
                                  child: Stars(
                                    account.cleared[n.toString()] ?? 0,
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
          l.place(
            'previous',
            SceneAction(
              r.tr('mapPrevious'),
              page! > 0 ? () => turn(-1) : null,
              child: InsetPanel(
                radius: 40,
                child: Icon(
                  Icons.keyboard_double_arrow_down_rounded,
                  color: r.art.color(page! > 0 ? 'goldLight' : 'inactive'),
                ),
              ),
            ),
          ),
          l.place(
            'next',
            SceneAction(
              r.tr('mapNext'),
              (page! + 1) * perPage < Level.total ? () => turn(1) : null,
            ),
          ),
          l.place('home', homeMedallion(c)),
        ],
      ),
    );
  }
}
