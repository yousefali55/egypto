class PropertyDetails {
  const PropertyDetails({
    required this.id,
    required this.title,
    this.description,
    this.city,
    this.address,
    this.nightlyPrice,
    this.guests,
    this.coverImageUrl,
    this.hostId,
    this.images = const [],
  });

  final String id;
  final String title;
  final String? description;
  final String? city;
  final String? address;
  final double? nightlyPrice;
  final int? guests;
  final String? coverImageUrl;
  final String? hostId;
  final List<PropertyDetailsImage> images;

  factory PropertyDetails.fromJson(Map<String, dynamic> value) {
    final json = value['property'] is Map
        ? Map<String, dynamic>.from(value['property'] as Map)
        : value;
    final location = json['location'] is Map
        ? Map<String, dynamic>.from(json['location'] as Map)
        : const <String, dynamic>{};
    final price = json['nightlyPrice'];
    final capacity = json['guests'];
    final host = json['host'] is Map
        ? Map<String, dynamic>.from(json['host'] as Map)
        : const <String, dynamic>{};
    return PropertyDetails(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      city: (json['city'] ?? location['city'])?.toString(),
      address: (json['address'] ?? location['address'])?.toString(),
      nightlyPrice: price is num ? price.toDouble() : null,
      guests: capacity is num ? capacity.toInt() : null,
      coverImageUrl: (json['coverImageUrl'] ?? json['imageUrl'])?.toString(),
      hostId: (json['hostId'] ?? host['id'])?.toString(),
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
