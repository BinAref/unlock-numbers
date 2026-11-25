import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'realm.dart';
import 'components.dart';

class VictoryMark extends StatelessWidget {
  final int stars;
  const VictoryMark(this.stars, {super.key});
  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context), reduced = r.store.account.prefs['reduce']!;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : 0.0, end: 1.0),
      duration: reduced ? Duration.zero : r.art.motion('win'),
      curve: Curves.easeOut,
      child: Stars(stars),
      builder: (c, t, child) => SizedBox(
        width: 170,
        height: 49,
        child: CustomPaint(
          painter: _Starburst(t, r.art.color('gold'), r.art.color('accent')),
          child: Center(
            child: Transform.scale(scale: .79 + .21 * t, child: child),
          ),
        ),
      ),
    );
  }
}

class _Starburst extends CustomPainter {
  final double time;
  final Color gold, accent;
  _Starburst(this.time, this.gold, this.accent);
  @override
  void paint(Canvas canvas, Size size) {
    if (time >= 1) return;
    final center = size.center(Offset.zero), p = Paint();
    for (var i = 0; i < 14; i++) {
      final angle = i * math.pi / 7;
      final pos =
          center +
          Offset(
            math.cos(angle) * (34 + 40 * time),
            math.sin(angle) * (9 + 14 * time),
          );
      p.color = (i.isEven ? gold : accent).withValues(alpha: (1 - time) * .85);
      canvas.drawCircle(pos, 1.2 + 1.5 * (1 - time), p);
    }
  }

  @override
  bool shouldRepaint(_Starburst old) => old.time != time || old.gold != gold;
}
