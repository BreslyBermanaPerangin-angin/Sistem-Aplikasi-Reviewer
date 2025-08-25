part of 'food_place_bloc.dart';

@immutable
sealed class FoodPlaceEvent {}

final class FetchFoodPlaces extends FoodPlaceEvent {}

final class AddFoodPlace extends FoodPlaceEvent {
  final Map<String, dynamic> foodPlaceData;
  AddFoodPlace(this.foodPlaceData);
}

final class UpdateFoodPlace extends FoodPlaceEvent {
  final int id;
  final Map<String, dynamic> foodPlaceData;
  UpdateFoodPlace(this.id, this.foodPlaceData);
}

final class DeleteFoodPlace extends FoodPlaceEvent {
  final int id;
  DeleteFoodPlace(this.id);
}

