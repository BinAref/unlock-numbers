import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'components.dart';
import 'realm.dart';
import 'scene_button.dart';
import 'home_header.dart';
import 'challenge_gate.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context), account = r.store.account;
    final resume = account.campaign != null && !account.campaign!.settled;
    final current = resume ? account.campaign!.level.number : account.next;
    return Scene(
      full: true,
      safeContent: false,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final height = math.max(bounds.maxHeight, 450.0);
          final width = math.min(
            bounds.maxWidth,
            height * r.art.metric('sceneWidthRatio'),
          );
          final button = math
              .min(width * .27, height * .21)
              .clamp(64.0, 145.0)
              .toDouble();
          final campaignWidth = math.min(width * .40, height * .265);
          Widget shortcut(Screen page, String name) => SceneButton(
            art: name,
            label: r.tr(name),
            width: button,
            height: button,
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
                      top: math.max(
                        height * .058,
                        MediaQuery.viewPaddingOf(context).top,
                      ),
                      left: width * .032,
                      right: width * .032,
                      height: (height * .09).clamp(46.0, 77.0),
                      child: const HomeHeader(),
                    ),
                    Positioned(
                      top: height * .158,
                      height: height * .136,
                      width: width * .55,
                      child: Semantics(
                        header: true,
                        label: r.tr('appName'),
                        child: const Art('logo'),
                      ),
                    ),
                    Positioned(
                      left: width * .29,
                      top: height * .298,
                      width: width * .42,
                      height: height * .21,
                      child: ChallengeGate(
                        available: r.store.catalog.endlessAvailable,
                      ),
                    ),
                    Align(
                      alignment: const Alignment(-.93, -.06),
                      child: Tooltip(
                        message: r.tr('settings'),
                        excludeFromSemantics: true,
                        child: shortcut(Screen.settings, 'settings'),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(.93, -.06),
                      child: shortcut(Screen.guide, 'guide'),
                    ),
                    Align(
                      alignment: const Alignment(-.93, .28),
                      child: shortcut(Screen.map, 'map'),
                    ),
                    Align(
                      alignment: const Alignment(.93, .28),
                      child: shortcut(Screen.shop, 'shop'),
                    ),
                    Positioned(
                      bottom: height * .126,
                      width: campaignWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _CampaignButton(
                            label: r.tr(resume ? 'resume' : 'play'),
                            onTap: () => r.start(false, current),
                          ),
                          Text(
                            r.tr('stage', {'n': current}),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: r.art.color('light'),
                              shadows: [
                                Shadow(
                                  color: r.art.color('deep'),
                                  blurRadius: 5,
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

class _CampaignButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _CampaignButton({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context);
    return Semantics(
      label: label,
      button: true,
      onTap: onTap,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 410 / 413,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(32),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Art('campaignButton'),
                Align(
                  alignment: const Alignment(0, .36),
                  child: FractionallySizedBox(
                    widthFactor: .68,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: r.art.color('goldLight'),
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(color: r.art.color('deep'), blurRadius: 3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
