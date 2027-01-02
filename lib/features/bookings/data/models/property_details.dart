class PropertyDetails {
  const PropertyDetails({
    required this.id,
    required this.title,
    this.description,
    this.city,
    this.governorate,
    this.address,
    this.nightlyPrice,
    this.guests,
    this.rooms,
    this.beds,
    this.bathrooms,
    this.latitude,
    this.longitude,
    this.coverImageUrl,
    this.hostId,
    this.hostFirstName,
    this.hostLastName,
    this.images = const [],
  });

  final String id;
  final String title;
  final String? description;
  final String? city;
  final String? governorate;
  final String? address;
  final double? nightlyPrice;
  final int? guests;
  final int? rooms;
  final int? beds;
  final int? bathrooms;
  final double? latitude;
  final double? longitude;
  final String? coverImageUrl;
  final String? hostId;
  final String? hostFirstName;
  final String? hostLastName;
  final List<PropertyDetailsImage> images;

  factory PropertyDetails.fromJson(Map<String, dynamic> value) {
    final json = value['property'] is Map
        ? Map<String, dynamic>.from(value['property'] as Map)
        : value;
    final location = json['location'] is Map
        ? Map<String, dynamic>.from(json['location'] as Map)
        : const <String, dynamic>{};
    final price = json['nightlyPrice'];
    final latitude = json['latitude'] ?? location['latitude'];
    final longitude = json['longitude'] ?? location['longitude'];
    final host = json['host'] is Map
        ? Map<String, dynamic>.from(json['host'] as Map)
        : const <String, dynamic>{};
    return PropertyDetails(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      city: (json['city'] ?? location['city'])?.toString(),
      governorate: (json['governorate'] ?? location['governorate'])?.toString(),
      address: (json['address'] ?? location['address'])?.toString(),
      nightlyPrice: price is num ? price.toDouble() : null,
      guests: _asInt(json['guests']),
      rooms: _asInt(json['rooms']),
      beds: _asInt(json['beds']),
      bathrooms: _asInt(json['bathrooms']),
      latitude: _asDouble(latitude),
      longitude: _asDouble(longitude),
      coverImageUrl: (json['coverImageUrl'] ?? json['imageUrl'])?.toString(),
      hostId: (json['hostId'] ?? host['id'])?.toString(),
      hostFirstName: host['firstName']?.toString(),
      hostLastName: host['lastName']?.toString(),
      images: json['images'] is List
          ? (json['images'] as List)
                .whereType<Map>()
                .map(
                  (image) => PropertyDetailsImage.fromJson(
                    Map<String, dynamic>.from(image),
                  ),
                )
                .where((image) => image.url.isNotEmpty)
                .toList(growable: false)
          : const [],
    );
  }
}

int? _asInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

double? _asDouble(Object? value) =>
    value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');

class PropertyDetailsImage {
  const PropertyDetailsImage({
    required this.id,
    required this.url,
    required this.displayOrder,
    required this.isCover,
  });

  final String id;
  final String url;
  final int displayOrder;
  final bool isCover;

  factory PropertyDetailsImage.fromJson(Map<String, dynamic> json) =>
      PropertyDetailsImage(
        id: json['id']?.toString() ?? '',
        url: json['url']?.toString() ?? '',
        displayOrder: json['displayOrder'] is num
            ? (json['displayOrder'] as num).toInt()
            : -1,
        isCover: json['isCover'] == true,
      );
}
