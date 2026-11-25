import 'package:flutter/material.dart';
import '../game/model.dart';
import 'realm.dart';

class NumberTile extends StatelessWidget {
  final Level level;
  final int id;
  final bool locked, highlight;
  const NumberTile(
    this.level,
    this.id, {
    super.key,
    this.locked = false,
    this.highlight = false,
  });
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), a = r.art, base = a.pigment(level.pigment(id));
    final surface = locked ? Color.lerp(base, a.color('deep'), .56)! : base;
    return LayoutBuilder(
      builder: (c, b) {
        final side = b.biggest.shortestSide;
        return AnimatedContainer(
          duration: r.store.account.prefs['reduce']!
              ? Duration.zero
              : a.motion('match'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(a.metric('tileRadius')),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(surface, a.color('light'), locked ? .07 : .17)!,
                surface,
                Color.lerp(surface, a.color('deep'), .25)!,
              ],
            ),
            border: Border.all(
              color: highlight
                  ? a.color('highlight')
                  : Color.lerp(surface, a.color('light'), locked ? .18 : .42)!,
              width: highlight ? 3 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: highlight ? a.color('goldDark') : a.color('shadow'),
                blurRadius: highlight ? 8 : 2,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                r.tr.number(level.digit(id)),
                style: TextStyle(
                  fontSize: side * .5,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: a.color(locked ? 'muted' : 'light'),
                ),
              ),
              if (locked)
                PositionedDirectional(
                  end: side * .08,
                  bottom: side * .07,
                  child: Icon(
                    Icons.lock_rounded,
                    size: (side * .22).clamp(8, 16),
                    color: a.color('muted'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
