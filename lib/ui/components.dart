import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'realm.dart';
import '../resources/catalog.dart';

class Scene extends StatelessWidget {
  final Widget child;
  final bool full, safeContent;
  const Scene({
    super.key,
    required this.child,
    this.full = false,
    this.safeContent = true,
  });
  @override
  Widget build(BuildContext context) {
    final a = Realm.of(context).art;
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, bounds) {
            final width = math.min(
              bounds.maxWidth,
              bounds.maxHeight * a.metric('sceneWidthRatio'),
            );
            final picture = Image.asset(
              a.image('scene'),
              fit: BoxFit.fill,
              width: width,
              height: bounds.maxHeight,
              excludeFromSemantics: true,
            );
            if (width >= bounds.maxWidth) return picture;
            return Stack(
              fit: StackFit.expand,
              children: [
                ClipRect(
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Image.asset(
                      a.image('scene'),
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                ColoredBox(color: a.color('veil')),
                Center(
                  child: ShaderMask(
                    shaderCallback: (rect) => LinearGradient(
                      colors: [
                        a.color('transparent'),
                        a.color('light'),
                        a.color('light'),
                        a.color('transparent'),
                      ],
                      stops: const [0, .055, .945, 1],
                    ).createShader(rect),
                    blendMode: BlendMode.dstIn,
                    child: picture,
                  ),
                ),
              ],
            );
          },
        ),
        ColoredBox(color: a.color(full ? 'overlay' : 'veil')),
        if (safeContent) SafeArea(child: child) else child,
      ],
    );
  }
}

BoxDecoration frame(ArtDirection a, {bool gold = false, Color? fill}) =>
    BoxDecoration(
      color: fill,
      gradient: fill == null
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [a.color('panel'), a.color('panelEnd')],
            )
          : null,
      borderRadius: BorderRadius.circular(a.metric('panelRadius')),
      border: Border.all(color: a.color(gold ? 'goldDark' : 'border')),
      boxShadow: [
        BoxShadow(
          color: a.color('shadow'),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );

class Art extends StatelessWidget {
  final String name;
  final double? width, height;
  const Art(this.name, {super.key, this.width, this.height});
  @override
  Widget build(BuildContext c) => Image.asset(
    Realm.of(c).art.image(name),
    width: width,
    height: height,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

class GameButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? art;
  final VoidCallback? action;
  final bool primary;
  const GameButton(
    this.label,
    this.action, {
    super.key,
    this.icon,
    this.art,
    this.primary = false,
  });
  @override
  Widget build(BuildContext c) {
    final a = Realm.of(c).art;
    final style = FilledButton.styleFrom(
      backgroundColor: a.color('transparent'),
      foregroundColor: a.color(primary ? 'goldLight' : 'light'),
      disabledBackgroundColor: a.color('transparent'),
      disabledForegroundColor: a.color('inactive'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      minimumSize: const Size(64, 44),
      padding: EdgeInsets.symmetric(
        horizontal: art == null ? 14 : 7,
        vertical: 8,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(a.image('plaque')),
          fit: BoxFit.fill,
          opacity: action == null ? .48 : 1,
        ),
      ),
      child: FilledButton(
        onPressed: action,
        style: style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (art != null) ...[
              Art(art!, width: 23, height: 23),
              const SizedBox(width: 3),
            ] else if (icon != null) ...[
              Icon(icon, size: 19),
              const SizedBox(width: 7),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext c) {
    final a = Realm.of(c).art;
    final line = Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 72),
        child: Divider(color: a.color('border')),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        line,
        Flexible(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        line,
      ],
    );
  }
}

class PageFrame extends StatelessWidget {
  final String titleKey;
  final Widget child;
  final bool scroll;
  const PageFrame(this.titleKey, this.child, {super.key, this.scroll = true});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c);
    return Scene(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Column(
              children: [
                SectionTitle(r.tr(titleKey)),
                const SizedBox(height: 14),
                Expanded(
                  child: scroll ? SingleChildScrollView(child: child) : child,
                ),
                const SizedBox(height: 8),
                GameButton(
                  r.tr('home'),
                  () => r.go(Screen.home),
                  icon: Icons.home_outlined,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Stars extends StatelessWidget {
  final int count;
  const Stars(this.count, {super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c);
    return Semantics(
      label: r.tr('stars', {'n': count}),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => Icon(
            i < count ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 19,
            color: r.art.color(i < count ? 'gold' : 'inactive'),
          ),
        ),
      ),
    );
  }
}

Future<bool> confirm(
  BuildContext c,
  String title,
  String body,
  String positive,
) async {
  final r = Realm.of(c);
  return await showDialog<bool>(
        context: c,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(r.tr('cancel')),
            ),
            GameButton(positive, () => Navigator.pop(ctx, true), primary: true),
          ],
        ),
      ) ??
      false;
}

Future<void> choose(
  BuildContext c,
  String title,
  List<Choice> options,
  String active, {
  bool locale = false,
}) async {
  final r = Realm.of(c);
  final id = await showDialog<String>(
    context: c,
    builder: (ctx) => SimpleDialog(
      title: Text(title),
      children: options
          .map(
            (e) => ListTile(
              selected: e.id == active,
              trailing: e.id == active ? const Icon(Icons.check_rounded) : null,
              title: Text(locale ? e.label : r.tr(e.label)),
              onTap: () => Navigator.pop(ctx, e.id),
            ),
          )
          .toList(),
    ),
  );
  if (id != null)
    await r.store.edit((a) {
      if (locale) {
        a.lang = id;
      } else {
        a.theme = id;
      }
    });
}

class Wallet extends StatelessWidget {
  const Wallet({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), value = r.store.account.coins;
    void shop() => r.go(Screen.shop);
    return Semantics(
      label: r.tr('wallet', {'n': value}),
      button: true,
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
                          r.tr.number(value),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: r.art.color('light'),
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
    );
  }
}
