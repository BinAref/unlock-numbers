import 'package:flutter/material.dart';
import 'components.dart';
import 'realm.dart';
import 'reference_scene.dart';
import 'home_header.dart';
export 'level_map.dart';
export 'field_guide.dart';
export 'treasury.dart';

class ChallengePage extends StatelessWidget {
  const ChallengePage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), a = r.store.account.challenge;
    final n = a == null ? 1 : a.level.number + (a.settled ? 1 : 0);
    final title = r.tr('endless'),
        play = r.tr(a != null && !a.settled ? 'resume' : 'play');
    return Scene(
      full: true,
      child: Center(
        child: AspectRatio(
          aspectRatio: .59,
          child: Column(
            children: [
              const Spacer(),
              const Flexible(
                flex: 4,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: HomeHeader(),
                ),
              ),
              const Spacer(),
              Flexible(
                flex: 4,
                child: FractionallySizedBox(
                  widthFactor: .68,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const SceneArt('plaque'),
                      FractionallySizedBox(
                        widthFactor: .73,
                        heightFactor: .55,
                        child: PlateText(title, gold: true),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 8),
              Flexible(
                flex: 5,
                child: FractionallySizedBox(
                  widthFactor: .65,
                  child: InsetPanel(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            flex: 2,
                            child: PlateText(
                              r.tr('challengeStage', {'n': n}),
                              gold: true,
                            ),
                          ),
                          Expanded(
                            child: PlateText(
                              r.tr(
                                n < 3
                                    ? 'easy'
                                    : n < 5
                                    ? 'medium'
                                    : 'hard',
                              ),
                            ),
                          ),
                          Expanded(
                            child: PlateText(r.tr('runWins', {'n': n - 1})),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Flexible(
                flex: 7,
                child: FractionallySizedBox(
                  widthFactor: .52,
                  child: SceneAction(
                    play,
                    () => r.start(true, n),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const SceneArt('campaignButton', fit: BoxFit.fill),
                        Align(
                          alignment: const Alignment(0, .35),
                          child: FractionallySizedBox(
                            widthFactor: .69,
                            heightFactor: .21,
                            child: PlateText(play, gold: true),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Flexible(flex: 3, child: homeMedallion(c, painted: false)),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
