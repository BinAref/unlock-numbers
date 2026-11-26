import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'components.dart';
import 'realm.dart';
import 'settings.dart';
import 'scene_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context), account = r.store.account;
    final resume = account.campaign != null && !account.campaign!.settled;
    final current = resume ? account.campaign!.level.number : account.next;
    return Scene(
      full: true,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final height = math.max(bounds.maxHeight, 450.0);
          final width = math.min(
            bounds.maxWidth,
            height * r.art.metric('sceneWidthRatio'),
          );
          final control = math
              .min(width * .27, height * .21)
              .clamp(64.0, 145.0)
              .toDouble();
          Widget portal(Screen page, String art, String label) => SceneButton(
            art: art,
            label: r.tr(label),
            width: control,
            height: control,
            onTap: () => r.go(page),
          );
          return SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: height * .065,
                      left: 9,
                      right: 9,
                      child: const _Hud(),
                    ),
                    Align(
                      alignment: const Alignment(0, -.44),
                      child: Semantics(
                        header: true,
                        label: r.tr('appName'),
                        child: Art('logo', width: width * .53),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(-.93, -.06),
                      child: Tooltip(
                        message: r.tr('settings'),
                        excludeFromSemantics: true,
                        child: portal(Screen.settings, 'settings', 'settings'),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(.93, -.06),
                      child: portal(Screen.guide, 'guide', 'guide'),
                    ),
                    Align(
                      alignment: const Alignment(-.93, .28),
                      child: portal(Screen.map, 'map', 'map'),
                    ),
                    Align(
                      alignment: const Alignment(.93, .28),
                      child: portal(Screen.shop, 'shop', 'shop'),
                    ),
                    Align(
                      alignment: const Alignment(0, .69),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SceneButton(
                            art: 'lock',
                            label: r.tr(resume ? 'resume' : 'play'),
                            primary: true,
                            width: control * 1.25,
                            height: control * 1.35,
                            onTap: () => r.start(false, current),
                          ),
                          Text(
                            r.tr('stage', {'n': current}),
                            style: TextStyle(
                              color: r.art.color('light'),
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(
                                  color: r.art.color('deep'),
                                  blurRadius: 4,
                                ),
                                Shadow(
                                  color: r.art.color('deep'),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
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
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud();
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), a = r.store.account;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: [
            r.art.color('veil'),
            r.art.color('shadow'),
            r.art.color('veil'),
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => editProfile(c),
              child: Row(
                children: [
                  const SizedBox(width: 4),
                  const Art('portrait', width: 40, height: 44),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.name.isEmpty ? r.tr('explorer') : a.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          r.tr('playerLevel', {
                            'n': 1 + a.cleared.length ~/ 10,
                          }),
                          style: TextStyle(
                            fontSize: 10,
                            color: r.art.color('light'),
                          ),
                        ),
                        SizedBox(
                          width: 54,
                          child: LinearProgressIndicator(
                            value: (a.cleared.length % 10) / 10,
                            minHeight: 2,
                            color: r.art.color('accent'),
                            backgroundColor: r.art.color('border'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Wallet(),
          IconButton(
            tooltip: r.tr('theme'),
            icon: const Icon(Icons.brightness_6_outlined, size: 20),
            onPressed: () => choose(
              c,
              r.tr('theme'),
              r.store.catalog.themeOptions.toList(),
              a.theme,
            ),
          ),
          IconButton(
            tooltip: r.tr('challenge'),
            icon: const Art('challenge', width: 29, height: 29),
            onPressed: () => r.go(Screen.challenge),
          ),
        ],
      ),
    );
  }
}
