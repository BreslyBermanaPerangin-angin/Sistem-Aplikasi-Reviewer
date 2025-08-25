class FoodItemModel {
  final int? id;
  final String? code;
  final String? place;
  final String? name;
  final double? price;
  final String? description;
  final String? image;
  final String? category;
  final String? status;

  FoodItemModel({
    this.id,
    this.code,
    this.place,
    this.name,
    this.price,
    this.description,
    this.image,
    this.category,
    this.status,
  });

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    return FoodItemModel(
      id: int.tryParse(json['id'].toString()),
      code: json['code']?.toString(),
      place: json['place']?.toString(),
      name: json['name'] as String?,
      price: json['price'] is double
          ? json['price']
          : double.tryParse(json['price'].toString()),
      description: json['description'] as String?,
      image: json['image'] as String?,
      category: json['category']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'place': place,
    'name': name,
    'price': price,
    'description': description,
    'image': image,
    'category': category,
    'status': status,
  };
}
