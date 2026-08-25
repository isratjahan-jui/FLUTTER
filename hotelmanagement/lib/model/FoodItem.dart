class FoodItem {
  final int id;
  final String name;
  final double price;
  final String? imageUrl;
  final String? category;
  final int hotelId;

  FoodItem({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.category,
    required this.hotelId,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      name: json['name'],
      price: (json['price'] ?? 0.0).toDouble(),
      imageUrl: json['imageUrl'],
      category: json['category'],
      hotelId: json['hotelId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'hotelId': hotelId,
    };
  }
}
