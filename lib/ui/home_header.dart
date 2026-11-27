import 'package:flutter/material.dart';
import 'realm.dart';
import 'settings.dart';
import 'components.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});
  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context), account = r.store.account, a = r.art;
    final player = account.name.isEmpty ? r.tr('explorer') : account.name;
    final level = r.tr('playerLevel', {'n': 1 + account.cleared.length ~/ 10});
    final wallet = r.tr('wallet', {'n': account.coins});
    void profile() => editProfile(context);
    void shop() => r.go(Screen.shop);
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          flex: 6,
          child: Semantics(
            button: true,
            label: r.tr('profileSummary', {'name': player, 'level': level}),
            onTap: profile,
            child: ExcludeSemantics(
              child: InkWell(
                onTap: profile,
                borderRadius: BorderRadius.circular(36),
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    final face = bounds.maxHeight * .86;
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Positioned.fill(
                          left: face * .27,
                          top: bounds.maxHeight * .13,
                          bottom: bounds.maxHeight * .13,
                          child: Image.asset(
                            a.image('plaque'),
                            fit: BoxFit.fill,
                          ),
                        ),
                        Positioned(
                          left: face * .99,
                          right: bounds.maxWidth * .1,
                          top: bounds.maxHeight * .17,
                          bottom: bounds.maxHeight * .17,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    player,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: a.color('light'),
                                    ),
                                  ),
                                ),
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    level,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: a.color('goldLight'),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: face,
                          height: face,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: a.color('deep'),
                            border: Border.all(
                              color: a.color('gold'),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: a.color('shadow'),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: const Art('portrait'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        Expanded(
          flex: 5,
          child: Semantics(
            button: true,
            label: wallet,
            onTap: shop,
            child: ExcludeSemantics(
              child: InkWell(
                onTap: shop,
                borderRadius: BorderRadius.circular(32),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 277 / 103,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const Art('walletPlate'),
                        Align(
                          alignment: const Alignment(.07, 0),
                          child: FractionallySizedBox(
                            widthFactor: .39,
                            heightFactor: .55,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                r.tr.number(account.coins),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: a.color('light'),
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
            ),
          ),
        ),
      ],
    );
  }
}
