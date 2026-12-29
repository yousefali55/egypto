class CreatePropertyRequest {
  const CreatePropertyRequest({
    required this.title,
    required this.description,
    required this.beds,
    required this.rooms,
    required this.guests,
    required this.bathrooms,
    required this.nightlyPrice,
    required this.location,
    required this.amenityIds,
  });

  final String title;
  final String description;
  final int beds;
  final int rooms;
  final int guests;
  final int bathrooms;
  final double nightlyPrice;
  final PropertyLocationRequest location;
  final List<String> amenityIds;

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'beds': beds,
    'rooms': rooms,
    'guests': guests,
    'bathrooms': bathrooms,
    'nightlyPrice': nightlyPrice,
    'location': location.toJson(),
    'amenityIds': amenityIds,
  };
}

class PropertyLocationRequest {
  const PropertyLocationRequest({
    required this.country,
    required this.governorate,
    required this.city,
    this.district,
    this.street,
    this.buildingNumber,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String country;
  final String governorate;
  final String city;
  final String? district;
  final String? street;
  final String? buildingNumber;
  final String address;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
    'country': country,
    'governorate': governorate,
    'city': city,
    if (district != null) 'district': district,
    if (street != null) 'street': street,
    if (buildingNumber != null) 'buildingNumber': buildingNumber,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
  };
}

class UpdatePropertyRequest {
  const UpdatePropertyRequest({
    required this.title,
    required this.description,
    required this.beds,
    required this.rooms,
    required this.guests,
    required this.bathrooms,
    required this.nightlyPrice,
    required this.location,
    this.amenityIds,
  });

  final String title;
  final String description;
  final int beds;
  final int rooms;
  final int guests;
  final int bathrooms;
  final double nightlyPrice;
  final PropertyLocationRequest location;
  final List<String>? amenityIds;

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'beds': beds,
    'rooms': rooms,
    'guests': guests,
    'bathrooms': bathrooms,
    'nightlyPrice': nightlyPrice,
    'location': location.toJson(),
    if (amenityIds != null) 'amenityIds': amenityIds,
  };
}

class PropertyImageOrderRequest {
  const PropertyImageOrderRequest({
    required this.imageId,
    required this.displayOrder,
  });

  final String imageId;
  final int displayOrder;

  Map<String, dynamic> toJson() => {
    'imageId': imageId,
    'displayOrder': displayOrder,
  };
}

class ReorderPropertyImagesRequest {
  const ReorderPropertyImagesRequest({required this.imageOrders});

  final List<PropertyImageOrderRequest> imageOrders;

  Map<String, dynamic> toJson() => {
    'imageOrders': imageOrders.map((order) => order.toJson()).toList(),
  };
}

class Amenity {
  const Amenity({required this.id, required this.name});

  final String id;
  final String name;

  factory Amenity.fromJson(Map<String, dynamic> json) => Amenity(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
  );
}

class PropertyImageMetadata {
  const PropertyImageMetadata({
    required this.id,
    required this.url,
    required this.displayOrder,
    required this.isCover,
  });

  final String id;
  final String url;
  final int displayOrder;
  final bool isCover;

  factory PropertyImageMetadata.fromJson(Map<String, dynamic> json) =>
      PropertyImageMetadata(
        id: json['id']?.toString() ?? '',
        url: json['url']?.toString() ?? '',
        displayOrder: json['displayOrder'] is num
            ? (json['displayOrder'] as num).toInt()
            : -1,
        isCover: json['isCover'] is bool ? json['isCover'] as bool : false,
      );
}
