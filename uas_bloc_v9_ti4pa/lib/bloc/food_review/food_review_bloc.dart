import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../../models/food/food_review_model.dart';
import '../../repo/food_review_repository.dart';
import '../../param/food_review_param.dart';

part 'food_review_event.dart';
part 'food_review_state.dart';

class FoodReviewBloc extends Bloc<FoodReviewEvent, FoodReviewState> {
  final foodReviewRepository = FoodReviewRepository();

  FoodReviewBloc() : super(FoodReviewInitial()) {
    on<FetchFoodReviews>((event, emit) async {
      emit(FoodReviewLoading());
      try {
        List<FoodReviewModel> list = await foodReviewRepository
            .fetchFoodReviews();
        emit(FoodReviewLoaded(listFoodReview: list));
      } catch (e) {
        emit(FoodReviewError(message: e.toString()));
      }
    });
    on<AddFoodReview>((event, emit) async {
      emit(FoodReviewLoading());
      try {
        final param = FoodReviewParam.fromJson(event.foodReviewData);
        final response = await foodReviewRepository.addFoodReview(param);
        emit(FoodReviewAdded(review: response.data));
        add(FetchFoodReviews());
      } catch (e) {
        emit(FoodReviewError(message: e.toString()));
      }
    });
    on<UpdateFoodReview>((event, emit) async {
      emit(FoodReviewLoading());
      try {
        final param = FoodReviewParam.fromJson(event.foodReviewData);
        final response = await foodReviewRepository.updateFoodReview(param);
        emit(FoodReviewUpdated(review: response.data));
        add(FetchFoodReviews());
      } catch (e) {
        emit(FoodReviewError(message: e.toString()));
      }
    });
  }
}
