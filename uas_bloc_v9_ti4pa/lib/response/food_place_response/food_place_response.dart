
class FoodPlaceResponse {
  final int? id;
  final String? name;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? address;
  final int? status;
  final int? userCreate;
  final int? userUpdate;
  final String? createdOn;
  final String? updatedOn;

  FoodPlaceResponse({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.status,
    required this.userCreate,
    required this.userUpdate,
    required this.createdOn,
    required this.updatedOn,
  });

  factory FoodPlaceResponse.fromJson(Map<String, dynamic> json) {
    return FoodPlaceResponse(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      latitude: json['latitude'] is int ? (json['latitude'] as int).toDouble() : json['latitude'],
      longitude: json['longitude'] is int ? (json['longitude'] as int).toDouble() : json['longitude'],
      address: json['address'],
      status: json['status'],
      userCreate: json['user_create'],
      userUpdate: json['user_update'],
      createdOn: json['created_on'],
      updatedOn: json['updated_on'],
    );
  }
}

