import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'realm.dart';

class ChallengeGate extends StatefulWidget {
  final bool available;
  const ChallengeGate({super.key, required this.available});
  @override
  State<ChallengeGate> createState() => _ChallengeGateState();
}

class _ChallengeGateState extends State<ChallengeGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController glow = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ChallengeGate old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final r = Realm.of(context);
    glow.duration = r.art.motion('ambient');
    if (widget.available &&
        !r.store.account.prefs['reduce']! &&
        !MediaQuery.disableAnimationsOf(context)) {
      if (!glow.isAnimating) glow.repeat();
    } else {
      glow.stop();
      glow.value = .25;
    }
  }

  @override
  void dispose() {
    glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context), a = r.art;
    final opening = Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        widthFactor: .279,
        heightFactor: .52,
        child: CustomPaint(
          painter: _GateLight(
            glow,
            widget.available,
            a.color('goldLight'),
            a.color('accent'),
            a.color('deep'),
          ),
        ),
      ),
    );
    if (!widget.available)
      return IgnorePointer(child: ExcludeSemantics(child: opening));
    void open() => r.go(Screen.challenge);
    final title = r.tr('endless');
    return Semantics(
      button: true,
      label: title,
      onTap: open,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: open,
          borderRadius: BorderRadius.circular(36),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: a.color('goldLight'),
                      shadows: [
                        Shadow(color: a.color('deep'), blurRadius: 3),
                        Shadow(color: a.color('deep'), blurRadius: 7),
                        Shadow(
                          color: a.color('deep'),
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              opening,
            ],
          ),
        ),
      ),
    );
  }
}

class _GateLight extends CustomPainter {
  final Animation<double> phase;
  final bool active;
  final Color gold, light, stone;
  _GateLight(this.phase, this.active, this.gold, this.light, this.stone)
    : super(repaint: phase);
  @override
  void paint(Canvas canvas, Size s) {
    if (s.isEmpty) return;
    final w = s.width, h = s.height;
    final aperture = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * .32)
      ..quadraticBezierTo(0, h * .13, w * .5, 0)
      ..quadraticBezierTo(w, h * .13, w, h * .32)
      ..lineTo(w, h)
      ..close();
    canvas.clipPath(aperture);
    final rect = Offset.zero & s;
    if (!active) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: [stone, Color.lerp(stone, light, .18)!, stone],
          ).createShader(rect),
      );
      final seams = Paint()
        ..color = stone
        ..strokeWidth = 1.4;
      for (final x in [.18, .37, .56, .75]) {
        canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), seams);
      }
      final iron = Paint()
        ..color = Color.lerp(stone, gold, .28)!
        ..strokeWidth = 2;
      for (final y in [.48, .82]) {
        canvas.drawLine(Offset(0, h * y), Offset(w, h * y), iron);
      }
      return;
    }
    final intensity = .5 + .5 * math.sin(phase.value * 2 * math.pi);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, .1),
          radius: .85,
          colors: [
            light.withValues(alpha: .4 + .2 * intensity),
            stone.withValues(alpha: .08),
          ],
        ).createShader(rect),
    );
    final path = Path();
    for (var i = 0; i <= 80; i++) {
      final t = i * 2 * math.pi / 80;
      final x = w * (.5 + .38 * math.sin(t)),
          y = h * (.52 + .105 * math.sin(2 * t));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = gold;
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = light
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(path, pen);
    for (var i = 0; i < 4; i++) {
      final y = (phase.value + i * .27) % 1;
      canvas.drawCircle(
        Offset(w * (.22 + .56 * ((i * .37) % 1)), h * (.92 - .7 * y)),
        .9,
        Paint()..color = gold.withValues(alpha: math.sin(y * math.pi)),
      );
    }
  }

  @override
  bool shouldRepaint(_GateLight old) =>
      old.phase != phase ||
      old.active != active ||
      old.gold != gold ||
      old.light != light ||
      old.stone != stone;
}
