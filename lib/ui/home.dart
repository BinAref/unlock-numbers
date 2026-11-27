import 'package:flutter/material.dart';
import 'challenge_gate.dart';
import 'realm.dart';
import 'reference_scene.dart';
import 'settings.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), a = r.store.account, tr = r.tr;
    final resume = a.campaign != null && !a.campaign!.settled;
    final stage = resume ? a.campaign!.level.number : a.next;
    final level = 1 + a.cleared.length ~/ 10,
        percent = a.cleared.length % 10 * 10;
    final player = a.name.isEmpty ? tr('explorer') : a.name;
    return ReferenceScene(
      'home',
      (l) => [
        for (final key in [
          'profile',
          'wallet',
          'logo',
          'settings',
          'guide',
          'map',
          'shop',
          'play',
        ])
          l.sprite(key, 'home-$key'),
        l.label('player', player),
        l.label('rank', tr.number(level)),
        l.place(
          'xp',
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    color: r.art.color('accent'),
                    backgroundColor: r.art.color('deep'),
                  ),
                ),
                PlateText(tr('percent', {'n': percent})),
              ],
            ),
          ),
        ),
        l.label('coins', tr.number(a.coins)),
        l.place(
          'profile',
          SceneAction(
            tr('profileSummary', {
              'name': player,
              'level': tr('playerLevel', {'n': level}),
            }),
            () => editProfile(c),
          ),
        ),
        l.place(
          'wallet',
          SceneAction(tr('wallet', {'n': a.coins}), () => r.go(Screen.shop)),
        ),
        l.place(
          'gate',
          ChallengeGate(available: r.store.catalog.endlessAvailable),
        ),
        for (final page in [
          Screen.settings,
          Screen.guide,
          Screen.map,
          Screen.shop,
        ])
          l.place(
            page.name,
            Tooltip(
              message: tr(page.name),
              excludeFromSemantics: true,
              child: SceneAction(
                tr(page.name),
                () => r.go(page),
                child: l.caption(page.name, '${page.name}Label', tr(page.name)),
              ),
            ),
          ),
        l.place(
          'play',
          SceneAction(
            tr(resume ? 'resume' : 'play'),
            () => r.start(false, stage),
            child: l.caption(
              'play',
              'playLabel',
              tr(resume ? 'resume' : 'play'),
              gold: true,
            ),
          ),
        ),
      ],
    );
  }
}
