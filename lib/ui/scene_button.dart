import 'package:flutter/material.dart';
import 'components.dart';
import 'realm.dart';

/// The illustrated object and its engraved nameplate share one touch target.
class SceneButton extends StatelessWidget {
  final String art, label;
  final double width, height;
  final bool primary;
  final VoidCallback onTap;
  const SceneButton({
    super.key,
    required this.art,
    required this.label,
    required this.width,
    required this.height,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = Realm.of(context), plateHeight = (height * .29).clamp(26.0, 43.0);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: height,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    top: 0,
                    left: 4,
                    right: 4,
                    bottom: plateHeight * .56,
                    child: Art(art),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: plateHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(r.art.image('plaque')),
                          fit: BoxFit.fill,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: plateHeight * .46,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: primary ? 19 : 15,
                              color: r.art.color(
                                primary ? 'goldLight' : 'light',
                              ),
                              fontWeight: FontWeight.w700,
                            ),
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
