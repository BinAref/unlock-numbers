import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../resources/catalog.dart';
import 'realm.dart';

/// Every interactive region shares the illustrator's physical coordinate system.
/// Only text follows locale direction. Physical arrow and map positions never mirror.
class ReferenceScene extends StatelessWidget {
  final String name;
  final List<Widget> Function(SceneLayout) buildLayers;
  const ReferenceScene(this.name, this.buildLayers, {super.key});

  @override
  Widget build(BuildContext context) {
    final art = Realm.of(context).art, source = art.sceneSize(name);
    return LayoutBuilder(
      builder: (context, bounds) {
        final safe = MediaQuery.paddingOf(context);
        final w = bounds.maxWidth - safe.horizontal,
            h = bounds.maxHeight - safe.vertical;
        final width = math.min(w, h * source.aspectRatio * 1.13);
        final centered = width < bounds.maxWidth - 1 || safe.vertical > 0;
        final layout = SceneLayout(art, name, Size(width, h), source);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (centered)
              ClipRect(
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 17, sigmaY: 17),
                  child: SceneArt('scene-$name', fit: BoxFit.cover),
                ),
              ),
            SafeArea(
              child: Center(
                child: SizedBox(
                  width: width,
                  height: h,
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    fit: StackFit.expand,
                    children: [SceneArt('scene-$name'), ...buildLayers(layout)],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class SceneLayout {
  final ArtDirection art;
  final String name;
  final Size size, source;
  const SceneLayout(this.art, this.name, this.size, this.source);
  Rect rect(String region) {
    final v = art.sceneRect(name, region),
        x = size.width / source.width,
        y = size.height / source.height;
    return Rect.fromLTRB(v.left * x, v.top * y, v.right * x, v.bottom * y);
  }

  Widget place(String region, Widget child) =>
      Positioned.fromRect(rect: rect(region), child: child);
  Widget sprite(String region, String asset) => place(region, SceneArt(asset));
  Widget caption(
    String parent,
    String region,
    String value, {
    bool gold = false,
  }) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fromRect(
        rect: rect(region).shift(-rect(parent).topLeft),
        child: PlateText(value, gold: gold),
      ),
    ],
  );
  Widget label(String region, String value, {bool gold = false}) =>
      place(region, PlateText(value, gold: gold));
}

/// Interior paint underneath live text preserves the illustrated outer bevel.
class InsetPanel extends StatelessWidget {
  final Widget? child;
  final double radius;
  const InsetPanel({super.key, this.child, this.radius = 9});
  @override
  Widget build(BuildContext c) {
    final a = Realm.of(c).art;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [a.color('enamelTop'), a.color('enamelBottom')],
        ),
      ),
      child: child,
    );
  }
}

class SceneArt extends StatelessWidget {
  final String asset;
  final BoxFit fit;
  const SceneArt(this.asset, {super.key, this.fit = BoxFit.fill});
  @override
  Widget build(BuildContext context) {
    final a = Realm.of(context).art;
    return ColorFiltered(
      colorFilter: a.illumination,
      child: Image.asset(
        a.image(asset),
        fit: fit,
        excludeFromSemantics: true,
        gaplessPlayback: true,
      ),
    );
  }
}

class PlateText extends StatelessWidget {
  final String value;
  final bool gold;
  const PlateText(this.value, {super.key, this.gold = false});
  @override
  Widget build(BuildContext context) {
    final a = Realm.of(context).art;
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          value,
          maxLines: 1,
          style: TextStyle(
            fontSize: 64,
            height: 1.18,
            color: a.color(gold ? 'goldLight' : 'light'),
            fontWeight: FontWeight.w800,
            shadows: [
              Shadow(
                color: a.color('deep'),
                blurRadius: 2,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SceneAction extends StatelessWidget {
  final String label;
  final VoidCallback? action;
  final Widget child;
  const SceneAction(
    this.label,
    this.action, {
    super.key,
    this.child = const SizedBox.expand(),
  });
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: action != null,
    label: label,
    onTap: action,
    child: ExcludeSemantics(
      child: InkWell(onTap: action, child: child),
    ),
  );
}

Widget homeMedallion(BuildContext c, {bool painted = true}) {
  final r = Realm.of(c);
  return SceneAction(
    r.tr('home'),
    () => r.go(Screen.home),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (!painted)
          Expanded(child: SceneArt('homeIcon', fit: BoxFit.contain)),
        Flexible(
          flex: painted ? 1 : 0,
          child: Text(
            r.tr('home'),
            style: TextStyle(
              fontSize: 11,
              color: r.art.color('light'),
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: r.art.color('deep'), blurRadius: 4)],
            ),
          ),
        ),
      ],
    ),
  );
}
