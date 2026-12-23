class Area {
  final String id;
  final String name;
  const Area(this.id, this.name);

  factory Area.fromJson(Map<String, dynamic> j) => Area('${j['id']}', '${j['name']}');
}

class Item {
  final String id;
  final String name;
  final String unit;
  const Item(this.id, this.name, this.unit);

  factory Item.fromJson(Map<String, dynamic> j) => Item('${j['id']}', '${j['name']}', '${j['unit']}');
}

class Meta {
  final List<Area> areas;
  final List<Item> items;
  const Meta(this.areas, this.items);

  factory Meta.fromJson(Map<String, dynamic> j) => Meta(
        (j['areas'] as List).map((e) => Area.fromJson(e as Map<String, dynamic>)).toList(),
        (j['items'] as List).map((e) => Item.fromJson(e as Map<String, dynamic>)).toList(),
      );

  Item? item(String? id) => items.where((i) => i.id == id).firstOrNull;
  Area? area(String? id) => areas.where((a) => a.id == id).firstOrNull;
}
