class FoodPlaceModel {
  final int? id;
  final String? name;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? address;
  final int? status;

  FoodPlaceModel({
    this.id,
    this.name,
    this.description,
    this.latitude,
    this.longitude,
    this.address,
    this.status,
  });

  factory FoodPlaceModel.fromJson(Map<String, dynamic> json) {
    return FoodPlaceModel(
      id: int.tryParse(json['id'].toString()),
      name: json['name'] as String?,
      description: json['description'] as String?,
      latitude: double.tryParse(json['latitude'].toString()),
      longitude: double.tryParse(json['longitude'].toString()),
      address: json['address'] as String?,
      status: int.tryParse(json['status'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'status': status,
  };
}
