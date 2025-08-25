class FoodPlaceParam {
  final String? id;
  final String? name;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? address;
  final int? status;
  final int? userCreate;
  final int? userUpdate;

  FoodPlaceParam({
    this.id,
    this.name,
    this.description,
    this.latitude,
    this.longitude,
    this.address,
    this.status,
    this.userCreate,
    this.userUpdate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'status': status,
      'user_create': userCreate,
      'user_update': userUpdate,
    };
  }
}

