class FoodReviewParam {
  final String? id;
  final String? food;
  final String? reviewer;
  final String? place;
  final int? rating;
  final String? comment;
  final double? distanceKm;

  FoodReviewParam({
    this.id,
    this.food,
    this.reviewer,
    this.place,
    this.rating,
    this.comment,
    this.distanceKm,
  });

  factory FoodReviewParam.fromJson(Map<String, dynamic> json) {
    return FoodReviewParam(
      id: json['id']?.toString(),
      food: json['food']?.toString(),
      reviewer: json['reviewer']?.toString(),
      place: json['place']?.toString(),
      rating: json['rating'] is int
          ? json['rating']
          : int.tryParse(json['rating']?.toString() ?? ''),
      comment: json['comment']?.toString(),
      distanceKm: json['distance_km'] is double
          ? json['distance_km']
          : double.tryParse(json['distance_km']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'food': food,
      'reviewer': reviewer,
      'place': place,
      'rating': rating,
      'comment': comment,
      'distance_km': distanceKm,
    };
  }
}
