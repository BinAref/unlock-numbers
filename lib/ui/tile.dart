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
    final ink = locked ? Color.lerp(base, a.color('deep'), .48)! : base;
    return LayoutBuilder(
      builder: (context, bounds) {
        final side = bounds.biggest.shortestSide;
        final radius = BorderRadius.circular(side * .18);
        return ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CubeSurface(ink),
              if (showArrows && level.arrows != null)
                CustomPaint(
                  painter: EnamelArrows(
                    level.arrows![id],
                    a.color('deep'),
                    Color.lerp(ink, a.color('light'), locked ? .59 : .88)!,
                  ),
                ),
              Center(
                child: Text(
                  r.tr.number(level.digit(id)),
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: a.color(locked ? 'muted' : 'light'),
                    fontSize: side * .50,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: a.color('deep'),
                        offset: Offset(0, side * .013),
                        blurRadius: side * .025,
                      ),
                    ],
                  ),
                ),
              ),
              if (locked)
                Align(
                  alignment: const Alignment(.60, .67),
                  child: Icon(
                    Icons.lock_rounded,
                    size: side * .19,
                    color: a.color('light'),
                    shadows: [Shadow(color: a.color('deep'), blurRadius: 3)],
                  ),
                ),
              if (highlight)
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: a.color('highlight'),
                      width: (side * .055).clamp(1.7, 4),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The same unlettered cube from the component sheet is used for all pigments.
class CubeSurface extends StatelessWidget {
  final Color pigment;
  const CubeSurface(this.pigment, {super.key});

  @override
  Widget build(BuildContext context) {
    final a = Realm.of(context).art;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        for (final channel in [pigment.r, pigment.g, pigment.b]) ...[
          .22,
          .73,
          .15,
          0,
          145 * channel - 18,
        ],
        0,
        0,
        0,
        1,
        0,
      ]),
      child: Image.asset(
        a.image('tileShell'),
        fit: BoxFit.fill,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// A recessed chevron is cut into the enamel on the corresponding physical side.
class EnamelArrows extends CustomPainter {
  final int mask;
  final Color shadow, lip;
  const EnamelArrows(this.mask, this.shadow, this.lip);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;
    for (final dir in TileDirection.read(mask)) {
      canvas.save();
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(dir.index * 1.5707963267948966);
      canvas.scale(side, side);
      final cut = Path()
        ..moveTo(-.098, -.274)
        ..lineTo(0, -.383)
        ..lineTo(.098, -.274)
        ..lineTo(.045, -.274)
        ..lineTo(0, -.319)
        ..lineTo(-.045, -.274)
        ..close();
      canvas.drawPath(cut.shift(const Offset(0, .014)), Paint()..color = lip);
      canvas.drawPath(cut, Paint()..color = shadow);
      final ridge = Path()
        ..moveTo(-.08, -.283)
        ..lineTo(0, -.368)
        ..lineTo(.08, -.283);
      canvas.drawPath(
        ridge,
        Paint()
          ..color = lip
          ..style = PaintingStyle.stroke
          ..strokeWidth = .009,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(EnamelArrows old) =>
      old.mask != mask || old.shadow != shadow || old.lip != lip;
}
