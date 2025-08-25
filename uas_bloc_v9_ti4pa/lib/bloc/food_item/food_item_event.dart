part of 'food_item_bloc.dart';

@immutable
sealed class FoodItemEvent {}

final class FetchFoodItems extends FoodItemEvent {}

final class AddFoodItem extends FoodItemEvent {
  final Map<String, dynamic> foodItemData;
  AddFoodItem(this.foodItemData);
}

final class UpdateFoodItem extends FoodItemEvent {
  final int id;
  final Map<String, dynamic> foodItemData;
  final File? imageFile;
  UpdateFoodItem(this.id, this.foodItemData, {this.imageFile});
}

final class DeleteFoodItem extends FoodItemEvent {
  final int id;
  DeleteFoodItem(this.id);
}

final class FilterFoodItems extends FoodItemEvent {
  final String categoryName;
  FilterFoodItems(this.categoryName);
}
