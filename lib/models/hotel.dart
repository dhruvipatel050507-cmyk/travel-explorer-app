
class Hotel {
  final String id;
  final String name;
  final String location;
  final String image;
  final double rating;
  final double pricePerNight;
  final String currency;
  final List<String> amenities;
  final String roomType;
  final String hotelType;
  final String description;
  final String createdAt;

  // Maximum guests allowed per room, fetched from Google Sheets.
  final int roomCapacity;

  const Hotel({
    required this.id,
    required this.name,
    required this.location,
    required this.image,
    required this.rating,
    required this.pricePerNight,
    required this.currency,
    required this.amenities,
    required this.roomType,
    required this.hotelType,
    required this.description,
    required this.createdAt,
    this.roomCapacity = 2,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      image: json['image']?.toString() ?? '',

      rating: double.tryParse(
        json['rating']?.toString() ?? '0',
      ) ??
          0.0,

      pricePerNight: double.tryParse(
        json['pricePerNight']?.toString() ??
            json['price_per_night']?.toString() ??
            '0',
      ) ??
          0.0,

      currency: json['currency']?.toString() ?? 'INR',

      amenities: _parseAmenities(json['amenities']),

      roomType: json['roomType']?.toString() ??
          json['room_type']?.toString() ??
          '',

      hotelType: json['hotelType']?.toString() ??
          json['hotel_type']?.toString() ??
          '',

      description: json['description']?.toString() ?? '',

      createdAt: json['createdAt']?.toString() ??
          json['created_at']?.toString() ??
          '',

      // Supports the exact Google Sheets column name: roomCapacity.
      // Also supports room_capacity as a fallback.
      // Defaults to 2 if the value is missing or invalid.
      roomCapacity: _parseRoomCapacity(
        json['roomCapacity'] ?? json['room_capacity'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'image': image,
      'rating': rating,
      'pricePerNight': pricePerNight,
      'currency': currency,
      'amenities': amenities.join(', '),
      'roomType': roomType,
      'hotelType': hotelType,
      'description': description,
      'createdAt': createdAt,
      'roomCapacity': roomCapacity,
    };
  }

  static int _parseRoomCapacity(dynamic value) {
    final parsed = int.tryParse(value?.toString().trim() ?? '');

    // Capacity must be at least one guest per room.
    if (parsed == null || parsed < 1) {
      return 2;
    }

    return parsed;
  }

  static List<String> _parseAmenities(dynamic value) {
    if (value == null) {
      return [];
    }

    if (value is List) {
      return value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    final text = value.toString().trim();

    if (text.isEmpty) {
      return [];
    }

    return text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }
}
