import '../../models/food/food_place_model.dart';

class FoodPlaceCreateResponse {
  final int status;
  final String message;
  final FoodPlaceModel data;

  FoodPlaceCreateResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory FoodPlaceCreateResponse.fromJson(Map<String, dynamic> json) {
    return FoodPlaceCreateResponse(
      status: json['status'],
      message: json['message'],
      data: FoodPlaceModel.fromJson(json['data']),
    );
  }
}

