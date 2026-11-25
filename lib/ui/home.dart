import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../game/model.dart';
import 'realm.dart';
import 'components.dart';
import 'settings.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), a = r.store.account;
    final current = a.campaign != null && !a.campaign!.settled
        ? a.campaign!.level.number
        : a.next;
    return ColoredBox(
      color: r.art.color('base'),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (c, size) {
            final compact = size.maxWidth < 700;
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: r.art.metric('maxWidth'),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 14 : 30,
                      vertical: compact ? 7 : 16,
                    ),
                    child: Column(
                      children: [
                        const _Hud(),
                        SizedBox(height: compact ? 10 : 15),
                        _Gateway(
                          current,
                          compact
                              ? (size.maxHeight * .43)
                                    .clamp(254, 420)
                                    .toDouble()
                              : (size.maxHeight * .48)
                                    .clamp(312, 510)
                                    .toDouble(),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: compact ? 12 : 19,
                          ),
                          child: SectionTitle(r.tr('gates')),
                        ),
                        LayoutBuilder(
                          builder: (c, b) {
                            final columns = compact ? 2 : 4;
                            const gap = 10.0;
                            final width =
                                (b.maxWidth - gap * (columns - 1)) / columns;
                            return Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              children: [
                                for (final card in [
                                  (
                                    Screen.map,
                                    'map',
                                    'map',
                                    r.tr('progress', {
                                      'n': a.cleared.length,
                                      'total': Level.total,
                                    }),
                                  ),
                                  (
                                    Screen.challenge,
                                    'challenge',
                                    'challenge',
                                    r.tr('freshPuzzles'),
                                  ),
                                  (
                                    Screen.shop,
                                    'shop',
                                    'shop',
                                    r.tr('goldCoins'),
                                  ),
                                  (
                                    Screen.guide,
                                    'guide',
                                    'guide',
                                    r.tr('rules'),
                                  ),
                                ])
                                  SizedBox(
                                    width: width,
                                    height: compact ? 113 : 153,
                                    child: _Portal(
                                      card.$1,
                                      card.$2,
                                      r.tr(card.$3),
                                      card.$4,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud();
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c),
        a = r.store.account,
        progress = a.cleared.length % 10;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => editProfile(c),
            child: Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: r.art.color('goldDark'),
                      width: 1.5,
                    ),
                    color: r.art.color('panel'),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: const Art('portrait'),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.name.isEmpty ? r.tr('explorer') : a.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${r.tr('playerLevel', {'n': 1 + a.cleared.length ~/ 10})} · ${r.tr('percent', {'n': progress * 10})}',
                        style: TextStyle(
                          fontSize: 10,
                          color: r.art.color('muted'),
                        ),
                      ),
                      SizedBox(
                        width: 76,
                        child: LinearProgressIndicator(
                          minHeight: 2,
                          value: progress / 10,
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
          icon: const Icon(Icons.brightness_6_outlined, size: 21),
          onPressed: () => choose(
            c,
            r.tr('theme'),
            r.store.catalog.themeOptions.toList(),
            a.theme,
          ),
        ),
        IconButton(
          tooltip: r.tr('settings'),
          icon: const Icon(Icons.settings_outlined, size: 21),
          onPressed: () => r.go(Screen.settings),
        ),
      ],
    );
  }
}

class _Gateway extends StatelessWidget {
  final int level;
  final double height;
  const _Gateway(this.level, this.height);
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c);
    return Container(
      height: height,
      decoration: frame(r.art, gold: true),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            r.art.image('scene'),
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.22),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  r.art.color('transparent'),
                  r.art.color('transparent'),
                  r.art.color('shadow'),
                ],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  label: r.tr('appName'),
                  child: Art('logo', height: height * .39),
                ),
                SizedBox(height: math.min(16, height * .04)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: r.art.color('veil'),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    r.tr('stage', {'n': level}),
                    style: TextStyle(color: r.art.color('light'), fontSize: 13),
                  ),
                ),
                const SizedBox(height: 9),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 167),
                  child: GameButton(
                    r.tr(
                      r.store.account.campaign != null &&
                              !r.store.account.campaign!.settled
                          ? 'resume'
                          : 'play',
                    ),
                    () => r.start(false, level),
                    icon: Icons.lock_open_rounded,
                    primary: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Portal extends StatelessWidget {
  final Screen screen;
  final String art, title, description;
  const _Portal(this.screen, this.art, this.title, this.description);
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c);
    return Material(
      color: r.art.color('transparent'),
      child: InkWell(
        borderRadius: BorderRadius.circular(r.art.metric('panelRadius')),
        onTap: () => r.go(screen),
        child: Ink(
          decoration: frame(r.art),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(child: Art(art)),
                const SizedBox(height: 3),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: r.art.color('muted')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
