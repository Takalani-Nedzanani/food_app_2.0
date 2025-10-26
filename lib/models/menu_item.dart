class MenuItem {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String category;
  final List<String> sizes;
  final List<AddOn> addOns;

  MenuItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.sizes = const [],
    this.addOns = const [],
  });

  factory MenuItem.fromFirestore(Map<String, dynamic> data, String id) {
    return MenuItem(
      id: id,
      restaurantId: data['restaurantId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      category: data['category'] ?? '',
      sizes: List<String>.from(data['sizes'] ?? []),
      addOns: (data['addOns'] as List<dynamic>? ?? [])
          .map((addOn) => AddOn.fromMap(addOn))
          .toList(),
    );
  }
}

class AddOn {
  final String name;
  final double price;

  AddOn({required this.name, required this.price});

  factory AddOn.fromMap(Map<String, dynamic> data) {
    return AddOn(
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
    );
  }
}