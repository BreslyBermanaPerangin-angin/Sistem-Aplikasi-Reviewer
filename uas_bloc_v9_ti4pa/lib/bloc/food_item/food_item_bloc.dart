import 'package:bloc/bloc.dart';
import 'dart:io';
import 'package:meta/meta.dart';
import '../../models/food/food_item_model.dart';
import '../../repo/food_item_repository.dart';
import '../../param/food_item_param.dart';

part 'food_item_event.dart';
part 'food_item_state.dart';

class FoodItemBloc extends Bloc<FoodItemEvent, FoodItemState> {
  final foodItemRepository = FoodItemRepository();

  FoodItemBloc() : super(FoodItemInitial()) {
    on<FetchFoodItems>((event, emit) async {
      emit(FoodItemLoading());
      try {
        List<FoodItemModel> list = await foodItemRepository.getFoodItems();
        emit(FoodItemLoaded(listFoodItem: list));
      } catch (e) {
        emit(FoodItemError(message: e.toString()));
      }
    });
    on<AddFoodItem>((event, emit) async {
      emit(FoodItemLoading());
      try {
        final param = FoodItemParam.fromJson(event.foodItemData);
        final response = await foodItemRepository.addFoodItem(param);
        emit(FoodItemAdded(item: response.foodItem!));
        add(FetchFoodItems());
      } catch (e) {
        emit(FoodItemError(message: e.toString()));
      }
    });

    on<UpdateFoodItem>((event, emit) async {
      emit(FoodItemLoading());
      try {
        final param = FoodItemParam.fromJson(event.foodItemData);
        final response = await foodItemRepository.updateFoodItem(param);
        emit(FoodItemUpdated(item: response.foodItem!));
        add(FetchFoodItems());
      } catch (e) {
        emit(FoodItemError(message: e.toString()));
      }
    });

    on<DeleteFoodItem>((event, emit) async {
      emit(FoodItemLoading());
      try {
        await foodItemRepository.deleteFoodItem(event.id.toString());
        emit(FoodItemDeleted());
        add(FetchFoodItems());
      } catch (e) {
        emit(FoodItemError(message: e.toString()));
      }
    });
  }
}
