import '../../models/food/food_item_model.dart';

class FoodItemCreateResponse {
  final FoodItemModel? foodItem;
  final String message;

  FoodItemCreateResponse({
    required this.foodItem,
    required this.message,
  });

  factory FoodItemCreateResponse.fromJson(Map<String, dynamic> json) {
    FoodItemModel? foodItem;
    return FoodItemCreateResponse(
      foodItem: json['data'] != null
          ? FoodItemModel.fromJson(json['data'])
          : foodItem,
      message: json['message'],
    );
  }
}

