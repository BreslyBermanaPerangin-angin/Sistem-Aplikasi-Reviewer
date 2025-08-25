class FoodItemParam {
  final String? id;
  final String? code;
  final String? name;
  final int? place;
  final double? price;
  final String? description;
  final String? image;
  final int? category;
  final String? status;
  final int? userCreate;
  final int? userUpdate;

  FoodItemParam({
    this.id,
    this.code,
    this.name,
    this.place,
    this.price,
    this.description,
    this.image,
    this.category,
    this.status,
    this.userCreate,
    this.userUpdate,
  });

  factory FoodItemParam.fromJson(Map<String, dynamic> json) {
    return FoodItemParam(
      id: json['id']?.toString(),
      code: json['code']?.toString(),
      name: json['name']?.toString(),
      place: json['place'] is int
          ? json['place']
          : int.tryParse(json['place']?.toString() ?? ''),
      price: json['price'] is double
          ? json['price']
          : double.tryParse(json['price']?.toString() ?? ''),
      description: json['description']?.toString(),
      image: json['image']?.toString(),
      category: json['category'] is int
          ? json['category']
          : int.tryParse(json['category']?.toString() ?? ''),
      status: json['status']?.toString(),
      userCreate: json['user_create'] is int
          ? json['user_create']
          : int.tryParse(json['user_create']?.toString() ?? ''),
      userUpdate: json['user_update'] is int
          ? json['user_update']
          : int.tryParse(json['user_update']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'place': place,
      'price': price,
      'description': description,
      'image': image,
      'category': category,
      'status': status,
      'user_create': userCreate,
      'user_update': userUpdate,
    };
  }
}
