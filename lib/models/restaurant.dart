class Restaurant {
  final String id;
  final String name;
  final String category;
  final double rating;
  final int ratingCount;
  final double distance;
  final String price;
  final String imageUrl;

  Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.ratingCount,
    required this.distance,
    required this.price,
    required this.imageUrl,
  });

  factory Restaurant.fromFirestore(Map<String, dynamic> data, String id) {
    return Restaurant(
      id: id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      ratingCount: data['ratingCount'] ?? 0,
      distance: (data['distance'] ?? 0).toDouble(),
      price: data['price'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
    );
  }
}