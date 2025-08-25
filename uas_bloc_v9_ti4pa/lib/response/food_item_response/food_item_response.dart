class FoodItemResponse {
  final int? id;
  final String? code;
  final String? name;
  final int? place;
  final double? price;
  final String? description;

  FoodItemResponse({
    required this.id,
    required this.code,
    required this.name,
    required this.place,
    required this.price,
    required this.description,
  });

  factory FoodItemResponse.fromJson(Map<String, dynamic> json) {
    return FoodItemResponse(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      place: json['place'],
      price: json['price'] is int ? (json['price'] as int).toDouble() : json['price'],
      description: json['description'],
    );
  }
}

