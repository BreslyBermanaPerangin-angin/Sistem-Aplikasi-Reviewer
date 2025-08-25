part of 'food_place_bloc.dart';

@immutable
sealed class FoodPlaceState {}

final class FoodPlaceInitial extends FoodPlaceState {}
final class FoodPlaceLoading extends FoodPlaceState {}
final class FoodPlaceLoaded extends FoodPlaceState {
  final List<FoodPlaceModel> listFoodPlace;
  FoodPlaceLoaded({required this.listFoodPlace});
}
final class FoodPlaceAdded extends FoodPlaceState {
  final FoodPlaceModel place;
  FoodPlaceAdded({required this.place});
}
final class FoodPlaceUpdated extends FoodPlaceState {
  final FoodPlaceModel place;
  FoodPlaceUpdated({required this.place});
}
final class FoodPlaceDeleted extends FoodPlaceState {}
final class FoodPlaceError extends FoodPlaceState {
  final String message;
  FoodPlaceError({required this.message});
}

