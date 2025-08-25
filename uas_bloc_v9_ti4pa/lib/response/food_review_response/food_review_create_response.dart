import '../../models/food/food_review_model.dart';

class FoodReviewCreateResponse {
  final int status;
  final String message;
  final FoodReviewModel data;

  FoodReviewCreateResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory FoodReviewCreateResponse.fromJson(Map<String, dynamic> json) {
    return FoodReviewCreateResponse(
      status: json['status'],
      message: json['message'],
      data: FoodReviewModel.fromJson(json['data']),
    );
  }
}

