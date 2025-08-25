import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../core/api_client.dart';
import '../models/food/food_place_model.dart';
import '../param/food_place_param.dart';
import '../response/food_place_response/food_place_create_response.dart';

class FoodPlaceRepository extends ApiClient {
  Future<List<FoodPlaceModel>> getFoodPlaces() async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.get('places', options: options);
      debugPrint('FoodPlaceModel GET ALL : ${response.data}');
      List list = response.data;
      List<FoodPlaceModel> listFoodPlace =
          list.map((element) => FoodPlaceModel.fromJson(element)).toList();
      return listFoodPlace;
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodPlaceCreateResponse> addFoodPlace(FoodPlaceParam foodPlaceParam) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.post(
        'places',
        options: options,
        data: foodPlaceParam.toJson(),
      );
      debugPrint('FoodPlace POST: ${response.data}');
      return FoodPlaceCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodPlaceCreateResponse> updateFoodPlace(FoodPlaceParam foodPlaceParam) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.put(
        'places/${foodPlaceParam.id}/',
        options: options,
        data: foodPlaceParam.toJson(),
      );
      debugPrint('FoodPlace UPDATE: ${response.data}');
      return FoodPlaceCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodPlaceCreateResponse> deleteFoodPlace(String id) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.delete(
        'places/$id/',
        options: options,
      );
      debugPrint('FoodPlace DELETE: ${response.data}');
      return FoodPlaceCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<List<FoodPlaceModel>> fetchFoodPlaces() async {
    return await getFoodPlaces();
  }
}
