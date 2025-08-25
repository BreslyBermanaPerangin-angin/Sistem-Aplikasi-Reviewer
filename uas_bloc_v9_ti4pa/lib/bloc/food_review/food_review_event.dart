part of 'food_review_bloc.dart';

@immutable
sealed class FoodReviewEvent {}

final class FetchFoodReviews extends FoodReviewEvent {}

final class AddFoodReview extends FoodReviewEvent {
  final Map<String, dynamic> foodReviewData;
  AddFoodReview(this.foodReviewData);
}

final class UpdateFoodReview extends FoodReviewEvent {
  final int id;
  final Map<String, dynamic> foodReviewData;
  UpdateFoodReview(this.id, this.foodReviewData);
}

final class DeleteFoodReview extends FoodReviewEvent {
  final int id;
  DeleteFoodReview(this.id);
}

