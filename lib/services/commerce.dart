import 'dart:math';

typedef Confirm = Future<bool> Function();

class Receipt {
  final String id, product;
  Receipt(this.id, this.product);
}

abstract interface class Commerce {
  Future<Receipt?> purchase(String product, Confirm confirm);
  Future<bool> rewarded(String placement, Confirm confirm);
}

class DemoCommerce implements Commerce {
  @override
  Future<Receipt?> purchase(String product, Confirm confirm) async {
    if (!await confirm()) return null;
    return Receipt(
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}',
      product,
    );
  }

  @override
  Future<bool> rewarded(String placement, Confirm confirm) => confirm();
}
