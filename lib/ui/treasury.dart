import 'package:flutter/material.dart';
import 'components.dart';
import 'realm.dart';
import 'reference_scene.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  String category = 'coins';
  Future<void> buy(Map product) async {
    final r = Realm.of(context);
    final ok = await r.store.buy(
      product['id'],
      () => confirm(
        context,
        r.tr('buyTitle'),
        r.tr('buyBody', {'n': product['amount']}),
        r.tr('confirmBuy'),
      ),
    );
    if (mounted && ok == true) {
      r.sound('reward');
      announce(context, 'bought');
    }
  }

  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c),
        products = r.store.catalog.economy['products'] as List;
    final portrait = MediaQuery.sizeOf(c).aspectRatio < 1;
    final entries = products
        .where((e) => category == 'coins' || e['section'] == category)
        .toList();
    return ReferenceScene(
      portrait ? 'shopPortrait' : 'shop',
      (l) => [
        l.place('shopInterior', const InsetPanel(radius: 14)),
        l.label('title', r.tr('shop'), gold: true),
        l.label('coins', r.tr.number(r.store.account.coins)),
        l.place(
          'tabs',
          Flex(
            direction: portrait ? Axis.horizontal : Axis.vertical,
            children: [
              for (final tab in ['coins', 'offers', 'bundles'])
                Expanded(
                  child: SceneAction(
                    r.tr('tab-$tab'),
                    () => setState(() => category = tab),
                    child: Opacity(
                      opacity: category == tab ? 1 : .79,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SceneArt('tab-$tab'),
                          Align(
                            alignment: const Alignment(0, .69),
                            child: FractionallySizedBox(
                              widthFactor: .8,
                              heightFactor: .25,
                              child: PlateText(
                                r.tr('tab-$tab'),
                                gold: category == tab,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        l.place(
          'products',
          LayoutBuilder(
            builder: (c, b) {
              final cols = portrait ? 2 : 3, rows = portrait ? 3 : 2;
              return Column(
                children: [
                  for (var row = 0; row < rows; row++)
                    Expanded(
                      child: Row(
                        textDirection: TextDirection.ltr,
                        children: [
                          for (var col = 0; col < cols; col++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Builder(
                                  builder: (c) {
                                    final i = row * cols + col;
                                    if (i >= entries.length)
                                      return const SizedBox.shrink();
                                    final p = entries[i];
                                    final price = r.tr('price', {
                                      'price': p['demoPrice'],
                                    });
                                    return SceneAction(
                                      price,
                                      () => buy(p),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          SceneArt(p['cardArt']),
                                          Align(
                                            alignment: const Alignment(0, .19),
                                            child: FractionallySizedBox(
                                              widthFactor: .74,
                                              heightFactor: .19,
                                              child: PlateText(
                                                r.tr.number(p['amount']),
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: const Alignment(0, .73),
                                            child: FractionallySizedBox(
                                              widthFactor: .65,
                                              heightFactor: .15,
                                              child: PlateText(price),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        l.place('notice', InsetPanel(child: PlateText(r.tr('demoStore')))),
        l.place(
          'home',
          InsetPanel(radius: 35, child: homeMedallion(c, painted: false)),
        ),
      ],
    );
  }
}
