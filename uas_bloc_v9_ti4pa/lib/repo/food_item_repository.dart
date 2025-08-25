import 'package:dio/dio.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import '../core/api_client.dart';
import '../models/food/food_item_model.dart';
import '../param/food_item_param.dart';
import '../response/food_item_response/food_item_create_response.dart';

class FoodItemRepository extends ApiClient {
  Future<List<FoodItemModel>> getFoodItems() async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.get('foods', options: options);
      debugPrint('FoodItemModel GET ALL : ${response.data}');
      var data = response.data['data'];
      List<FoodItemModel> listFoodItem = [];
      if (data is List) {
        listFoodItem = data
            .map(
              (element) =>
                  FoodItemModel.fromJson(Map<String, dynamic>.from(element)),
            )
            .toList();
      } else if (data is Map) {
        listFoodItem = [
          FoodItemModel.fromJson(Map<String, dynamic>.from(data)),
        ];
      } else {
        throw Exception('Unexpected response format for food items');
      }
      return listFoodItem;
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodItemCreateResponse> addFoodItem(
    FoodItemParam foodItemParam,
  ) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.post(
        'foods',
        options: options,
        data: foodItemParam.toJson(),
      );
      debugPrint('FoodItem POST: ${response.data}');
      return FoodItemCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodItemCreateResponse> updateFoodItem(
    FoodItemParam foodItemParam, {
    File? imageFile,
  }) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
          // 'Content-Type': 'multipart/form-data', // Dio akan set otomatis
        },
      );

      FormData formData = FormData.fromMap(foodItemParam.toJson());
      if (imageFile != null) {
        formData.files.add(
          MapEntry(
            'image',
            await MultipartFile.fromFile(
              imageFile.path,
              filename: imageFile.path.split('/').last,
            ),
          ),
        );
      }

      var response = await dio.put(
        'foods/${foodItemParam.id}/',
        options: options,
        data: formData,
      );
      debugPrint('FoodItem UPDATE: ${response.data}');
      return FoodItemCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<FoodItemCreateResponse> deleteFoodItem(String id) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.delete('foods/$id/', options: options);
      debugPrint('FoodItem DELETE: ${response.data}');
      return FoodItemCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  Future<List<FoodItemModel>> filterFoodItems(String categoryName) async {
    try {
      Options options = Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      );
      var response = await dio.get(
        'foods/filter/?category__name=$categoryName',
        options: options,
      );
      debugPrint('FoodItem FILTER: ${response.data}');
      List list = response.data['data'];
      List<FoodItemModel> listFoodItem = list
          .map((element) => FoodItemModel.fromJson(element))
          .toList();
      return listFoodItem;
    } on DioException catch (e) {
      throw Exception(e);
    }
  }
}
