import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../core/api_client.dart';
import '../models/food/food_review_model.dart';
import '../param/food_review_param.dart';
import '../response/food_review_response/food_review_create_response.dart';

class FoodReviewRepository extends ApiClient {
  Future<List<FoodReviewModel>> getFoodReviews() async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.get('reviews', options: options);
      debugPrint('FoodReviewModel GET ALL : ${response.data}');
      var data = response.data['data'];
      List<FoodReviewModel> listFoodReview = [];
      if (data is List) {
        listFoodReview = data.map((element) => FoodReviewModel.fromJson(Map<String, dynamic>.from(element))).toList();
      } else if (data is Map) {
        listFoodReview = [FoodReviewModel.fromJson(Map<String, dynamic>.from(data))];
      } else {
        throw Exception('Unexpected response format for food reviews');
      }
      return listFoodReview;
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodReviewCreateResponse> addFoodReview(FoodReviewParam foodReviewParam) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.post(
        'reviews/',
        options: options,
        data: foodReviewParam.toJson(),
      );
      debugPrint('FoodReview POST: ${response.data}');
      return FoodReviewCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodReviewCreateResponse> updateFoodReview(FoodReviewParam foodReviewParam) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.put(
        'reviews/${foodReviewParam.id}/',
        options: options,
        data: foodReviewParam.toJson(),
      );
      debugPrint('FoodReview UPDATE: ${response.data}');
      return FoodReviewCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodReviewCreateResponse> deleteFoodReview(String id) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.delete(
        'reviews/$id/',
        options: options,
      );
      debugPrint('FoodReview DELETE: ${response.data}');
      return FoodReviewCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<List<FoodReviewModel>> fetchFoodReviews() async {
    return await getFoodReviews();
  }
}
