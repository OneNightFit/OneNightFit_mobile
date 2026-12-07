int _toInt(Object? value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

String _toStr(Object? value) => value?.toString() ?? '';

class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.image,
    required this.size,
    required this.available,
    required this.selected,
    required this.days,
    required this.price,
    required this.priceDisplay,
    required this.subtotal,
    required this.subtotalDisplay,
    required this.storeSlug,
    required this.storeName,
  });

  final String id;
  final String name;
  final String image;
  final String size;
  final bool available;
  final bool selected;
  final int days;
  final int price;
  final String priceDisplay;
  final int subtotal;
  final String subtotalDisplay;
  final String storeSlug;
  final String storeName;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: _toStr(json['id']),
      name: _toStr(json['name']),
      image: _toStr(json['image']),
      size: _toStr(json['size']),
      available: json['available'] == true,
      selected: json['selected'] == true,
      days: _toInt(json['days'], fallback: 1),
      price: _toInt(json['price']),
      priceDisplay: _toStr(json['price_display']),
      subtotal: _toInt(json['subtotal']),
      subtotalDisplay: _toStr(json['subtotal_display']),
      storeSlug: _toStr(json['store_slug']),
      storeName: _toStr(json['store_name']),
    );
  }
}

class CartStore {
  const CartStore({
    required this.slug,
    required this.name,
    required this.items,
    required this.allSelected,
    required this.someSelected,
  });

  final String slug;
  final String name;
  final List<CartItem> items;
  final bool allSelected;
  final bool someSelected;

  bool get hasAvailableItem => items.any((item) => item.available);

  factory CartStore.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? const [];
    return CartStore(
      slug: _toStr(json['slug']),
      name: _toStr(json['name']),
      items: rawItems
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      allSelected: json['all_selected'] == true,
      someSelected: json['some_selected'] == true,
    );
  }
}

class CartSummary {
  const CartSummary({
    required this.stores,
    required this.total,
    required this.totalDisplay,
    required this.selectedCount,
    required this.itemCount,
    required this.canCheckout,
  });

  final List<CartStore> stores;
  final int total;
  final String totalDisplay;
  final int selectedCount;
  final int itemCount;
  final bool canCheckout;

  bool get isEmpty => itemCount == 0;

  factory CartSummary.fromJson(Map<String, dynamic> json) {
    final rawStores = (json['stores'] as List?) ?? const [];
    return CartSummary(
      stores: rawStores
          .map((e) => CartStore.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: _toInt(json['total']),
      totalDisplay: _toStr(json['total_display']),
      selectedCount: _toInt(json['selected_count']),
      itemCount: _toInt(json['item_count']),
      canCheckout: json['can_checkout'] == true,
    );
  }
}