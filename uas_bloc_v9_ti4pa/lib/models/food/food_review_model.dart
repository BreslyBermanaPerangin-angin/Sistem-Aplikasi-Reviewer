class FoodReviewModel {
  final int? id;
  final String? food;
  final String? place;
  final String? reviewer;
  final int? rating;
  final String? comment;
  final double? distanceKm;

  FoodReviewModel({
    this.id,
    this.food,
    this.place,
    this.reviewer,
    this.rating,
    this.comment,
    this.distanceKm,
  });

  factory FoodReviewModel.fromJson(Map<String, dynamic> json) {
    return FoodReviewModel(
      id: int.tryParse(json['id'].toString()),
      food: json['food']?.toString(),
      place: json['place']?.toString(),
      reviewer: json['reviewer']?.toString(),
      rating: int.tryParse(json['rating'].toString()),
      comment: json['comment']?.toString(),
      distanceKm: double.tryParse(json['distance_km'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'food': food,
    'reviewer': reviewer,
    'place': place,
    'rating': rating,
    'comment': comment,
    'distance_km': distanceKm,
  };
}
