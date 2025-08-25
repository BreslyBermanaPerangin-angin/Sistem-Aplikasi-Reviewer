import 'package:dio/dio.dart';
import '../../models/category/category_model.dart';

class CategoryRepository {
  Future<List<CategoryModel>> fetchCategories() async {
    final response = await Dio().get(
      'http://10.0.2.2:8000/api/categories/',
      options: Options(
        headers: {
          'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
        },
      ),
    );
    final List data = response.data;
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }
}
