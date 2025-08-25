part of 'food_item_bloc.dart';

@immutable
sealed class FoodItemState {}

final class FoodItemInitial extends FoodItemState {}
final class FoodItemLoading extends FoodItemState {}
final class FoodItemLoaded extends FoodItemState {
  final List<FoodItemModel> listFoodItem;
  FoodItemLoaded({required this.listFoodItem});
}
final class FoodItemAdded extends FoodItemState {
  final FoodItemModel item;
  FoodItemAdded({required this.item});
}
final class FoodItemUpdated extends FoodItemState {
  final FoodItemModel item;
  FoodItemUpdated({required this.item});
}
final class FoodItemDeleted extends FoodItemState {}
final class FoodItemError extends FoodItemState {
  final String message;
  FoodItemError({required this.message});
}
final class FoodItemFiltered extends FoodItemState {
  final List<FoodItemModel> listFoodItem;
  FoodItemFiltered({required this.listFoodItem});
}

