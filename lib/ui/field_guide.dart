import 'package:flutter/material.dart';
import 'reference_scene.dart';
import 'realm.dart';
import 'tile.dart';

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c);
    const diagrams = ['pick', 'arrows', 'equal', 'ten', 'tray', 'win'];
    return ReferenceScene(
      'guide',
      (l) => [
        l.place(
          'title',
          InsetPanel(child: PlateText(r.tr('guide'), gold: true)),
        ),
        for (int i = 0; i < diagrams.length; i++)
          l.place('row$i', const InsetPanel()),
        for (int i = 0; i < diagrams.length; i++)
          l.place(
            'row$i',
            LayoutBuilder(
              builder: (c, b) {
                final title = r.tr('g${i + 1}'),
                    detail = r.tr('d${i + 1}', {
                      'n': r.store.catalog.economy['firstClear'],
                    });
                return InkWell(
                  onTap: () => showDialog<void>(
                    context: c,
                    builder: (ctx) => AlertDialog(
                      title: Text(title),
                      content: Text(detail),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(r.tr('close')),
                        ),
                      ],
                    ),
                  ),
                  child: Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: diagrams[i] == 'arrows'
                              ? AspectRatio(
                                  aspectRatio: 1,
                                  child: Center(
                                    child: AspectRatio(
                                      aspectRatio: 1,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          CubeSurface(r.art.pigment(0)),
                                          CustomPaint(
                                            painter: EnamelArrows(
                                              3,
                                              r.art.color('deep'),
                                              r.art.color('goldLight'),
                                            ),
                                          ),
                                          Center(
                                            child: Text(
                                              r.tr.number(7),
                                              style: TextStyle(
                                                color: r.art.color('light'),
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              : SceneArt(
                                  'example-${diagrams[i]}',
                                  fit: BoxFit.contain,
                                ),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: b.maxWidth * .55,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      height: 1.12,
                                      fontSize: 16,
                                      color: r.art.color('goldLight'),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    detail,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.18,
                                      color: r.art.color('light'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        l.place('home', homeMedallion(c)),
      ],
    );
  }
}
