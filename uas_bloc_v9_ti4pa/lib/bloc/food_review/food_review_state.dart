part of 'food_review_bloc.dart';

@immutable
sealed class FoodReviewState {}

final class FoodReviewInitial extends FoodReviewState {}
final class FoodReviewLoading extends FoodReviewState {}
final class FoodReviewLoaded extends FoodReviewState {
  final List<FoodReviewModel> listFoodReview;
  FoodReviewLoaded({required this.listFoodReview});
}
final class FoodReviewAdded extends FoodReviewState {
  final FoodReviewModel review;
  FoodReviewAdded({required this.review});
}
final class FoodReviewUpdated extends FoodReviewState {
  final FoodReviewModel review;
  FoodReviewUpdated({required this.review});
}
final class FoodReviewDeleted extends FoodReviewState {}
final class FoodReviewError extends FoodReviewState {
  final String message;
  FoodReviewError({required this.message});
}

