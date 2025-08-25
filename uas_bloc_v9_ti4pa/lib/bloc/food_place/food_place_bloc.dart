import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../../models/food/food_place_model.dart';
import '../../repo/food_place_repository.dart';

part 'food_place_event.dart';
part 'food_place_state.dart';

class FoodPlaceBloc extends Bloc<FoodPlaceEvent, FoodPlaceState> {
  final foodPlaceRepository = FoodPlaceRepository();

  FoodPlaceBloc() : super(FoodPlaceInitial()) {
    on<FetchFoodPlaces>((event, emit) async {
      emit(FoodPlaceLoading());
      try {
        List<FoodPlaceModel> list = await foodPlaceRepository.fetchFoodPlaces();
        emit(FoodPlaceLoaded(listFoodPlace: list));
      } catch (e) {
        emit(FoodPlaceError(message: e.toString()));
      }
    });
  }
}
