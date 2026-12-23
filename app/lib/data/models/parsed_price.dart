/// What the AI suggested from the user's text. Always shown for review first.
class ParsedPrice {
  final String? itemId;
  final double? price;
  final bool inStock;
  final String? shopMentioned;
  final List<String> issues;

  const ParsedPrice({
    required this.itemId,
    required this.price,
    required this.inStock,
    required this.shopMentioned,
    required this.issues,
  });

  factory ParsedPrice.fromJson(Map<String, dynamic> j) {
    final p = j['parsed'] as Map<String, dynamic>? ?? const {};
    return ParsedPrice(
      itemId: p['itemId'] as String?,
      price: (p['price'] as num?)?.toDouble(),
      inStock: p['inStock'] != false,
      shopMentioned: p['shopMentioned'] as String?,
      issues: ((j['issues'] as List?) ?? const []).map((e) => '$e').toList(),
    );
  }

  bool get isComplete => itemId != null && (price != null || !inStock);
}
