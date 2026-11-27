import 'package:flutter/material.dart';
import '../game/model.dart';
import '../game/directions.dart';
import '../resources/catalog.dart';
import 'realm.dart';

String boardTileLabel(Texts tr, Level level, int id, bool locked) {
  final tile = tr(locked ? 'lockedTile' : 'openTile', {'n': level.digit(id)});
  final arrows = level.arrows;
  if (arrows == null) return tile;
  final directions = TileDirection.read(
    arrows[id],
  ).map((d) => tr('arrow${d.name}')).toList();
  return tr('tileDirections', {
    'tile': tile,
    'directions': directions.isEmpty
        ? tr('arrowNone')
        : directions.length == 1
        ? directions.first
        : tr('twoDirections', {
            'first': directions.first,
            'second': directions.last,
          }),
  });
}

class NumberTile extends StatelessWidget {
  final Level level;
  final int id;
  final bool locked, highlight, showArrows;
  const NumberTile(
    this.level,
    this.id, {
    super.key,
    this.locked = false,
    this.highlight = false,
    this.showArrows = false,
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
            image: DecorationImage(
              image: AssetImage(a.image('tileShell')),
              fit: BoxFit.fill,
              colorFilter: ColorFilter.mode(surface, BlendMode.color),
              opacity: locked ? .55 : .64,
            ),
            borderRadius: BorderRadius.circular(
              (side * .19).clamp(2.0, a.metric('tileRadius')),
            ),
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
              if (showArrows && level.arrows != null)
                for (final dir in TileDirection.read(level.arrows![id]))
                  Align(
                    alignment: Alignment(dir.col * .98, dir.row * .98),
                    child: RotatedBox(
                      quarterTurns: dir.index,
                      child: CustomPaint(
                        size: Size(side * .22, side * .15),
                        painter: _Arrowhead(
                          a.color(locked ? 'muted' : 'goldLight'),
                        ),
                      ),
                    ),
                  ),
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

class _Arrowhead extends CustomPainter {
  final Color color;
  const _Arrowhead(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Arrowhead oldDelegate) => color != oldDelegate.color;
}
