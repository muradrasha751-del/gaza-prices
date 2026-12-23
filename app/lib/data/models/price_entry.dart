/// One item's price at one shop.
class PriceEntry {
  final String itemId;
  final double? price;
  final bool inStock;
  final DateTime updatedAt;
  final int confirmations;
  final bool sample;

  /// Far below other shops and confirmed by fewer than two people.
  final bool suspicious;

  const PriceEntry({
    required this.itemId,
    required this.price,
    required this.inStock,
    required this.updatedAt,
    required this.confirmations,
    required this.sample,
    this.suspicious = false,
  });

  factory PriceEntry.fromJson(Map<String, dynamic> j) => PriceEntry(
        itemId: '${j['itemId']}',
        price: (j['price'] as num?)?.toDouble(),
        inStock: j['inStock'] != false,
        updatedAt: DateTime.tryParse('${j['updatedAt']}')?.toLocal() ?? DateTime.now(),
        confirmations: (j['confirmations'] as num?)?.toInt() ?? 0,
        sample: j['sample'] == true,
        suspicious: j['suspicious'] == true,
      );
}

/// A search result row: a shop and its price for the searched item.
class ShopPrice {
  final String shopId;
  final String shopName;
  final PriceEntry entry;
  const ShopPrice(this.shopId, this.shopName, this.entry);

  factory ShopPrice.fromJson(Map<String, dynamic> j) =>
      ShopPrice('${j['shopId']}', '${j['shopName']}', PriceEntry.fromJson(j));
}

class Shop {
  final String id;
  final String name;
  final String area;
  final List<PriceEntry> prices;
  const Shop(this.id, this.name, this.area, this.prices);

  factory Shop.fromJson(Map<String, dynamic> j) => Shop(
        '${j['id']}',
        '${j['name']}',
        '${j['area']}',
        (j['prices'] as List).map((e) => PriceEntry.fromJson(e as Map<String, dynamic>)).toList(),
      );
}
