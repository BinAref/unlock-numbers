import 'package:flutter/material.dart';
import 'realm.dart';
import 'settings.dart';
import 'components.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});
  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context), account = r.store.account;
    final player = account.name.isEmpty ? r.tr('explorer') : account.name;
    final level = 1 + account.cleared.length ~/ 10;
    final progress = account.cleared.length % 10;
    void profile() => editProfile(context);
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          flex: 7,
          child: Semantics(
            button: true,
            onTap: profile,
            label: r.tr('profileSummary', {
              'name': player,
              'level': r.tr('playerLevel', {'n': level}),
            }),
            child: ExcludeSemantics(
              child: InkWell(
                onTap: profile,
                borderRadius: BorderRadius.circular(32),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 418 / 150,
                    child: LayoutBuilder(
                      builder: (context, b) {
                        final w = b.maxWidth, h = b.maxHeight;
                        Widget caption(
                          String value,
                          double x,
                          double y,
                          double width,
                          double height, {
                          double font = 16,
                        }) => Positioned(
                          left: w * x,
                          top: h * y,
                          width: w * width,
                          height: h * height,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              value,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: font,
                                fontWeight: FontWeight.w700,
                                color: r.art.color('light'),
                                shadows: [
                                  Shadow(
                                    color: r.art.color('deep'),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                        return Stack(
                          children: [
                            const Positioned.fill(child: Art('profilePlate')),
                            caption(player, .43, .27, .48, .2),
                            Positioned(
                              left: w * .452,
                              top: h * .515,
                              width: w * .445,
                              height: h * .12,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: LinearProgressIndicator(
                                    value: progress / 10,
                                    color: r.art.color('accent'),
                                    backgroundColor: r.art.color('deep'),
                                  ),
                                ),
                              ),
                            ),
                            caption(
                              r.tr('percent', {'n': progress * 10}),
                              .45,
                              .49,
                              .45,
                              .17,
                              font: 10,
                            ),
                            caption(
                              r.tr.number(level),
                              .308,
                              .58,
                              .085,
                              .18,
                              font: 12,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        const Expanded(flex: 5, child: Wallet()),
      ],
    );
  }
}
