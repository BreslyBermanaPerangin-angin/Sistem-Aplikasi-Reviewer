class FoodReviewResponse {
  final int? id;
  final int? food;
  final int? reviewer;
  final int? place;
  final int? rating;
  final String? comment;
  final double? distanceKm;
  final String? createdAt;

  FoodReviewResponse({
    required this.id,
    required this.food,
    required this.reviewer,
    required this.place,
    required this.rating,
    required this.comment,
    required this.distanceKm,
    required this.createdAt,
  });

  factory FoodReviewResponse.fromJson(Map<String, dynamic> json) {
    return FoodReviewResponse(
      id: json['id'],
      food: json['food'],
      reviewer: json['reviewer'],
      place: json['place'],
      rating: json['rating'],
      comment: json['comment'],
      distanceKm: json['distance_km'] is int ? (json['distance_km'] as int).toDouble() : json['distance_km'],
      createdAt: json['created_at'],
    );
  }
}

