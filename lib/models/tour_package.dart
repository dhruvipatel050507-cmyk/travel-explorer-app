class TourPackage {
  final String id;
  final String title;
  final String destination;
  final String image;
  final String category;
  final String duration;
  final double rating;
  final String description;
  final double price;
  final String currency;
  final String highlights;
  final String createdAt;

  const TourPackage({
    required this.id,
    required this.title,
    required this.destination,
    required this.image,
    required this.category,
    required this.duration,
    required this.rating,
    required this.description,
    required this.price,
    required this.currency,
    required this.highlights,
    required this.createdAt,
  });

  factory TourPackage.fromJson(Map<String, dynamic> json) {
    return TourPackage(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      destination: json['destination']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      rating: _toDouble(json['rating']),
      description: json['description']?.toString() ?? '',
      price: _toDouble(json['price']),
      currency: json['currency']?.toString() ?? 'INR',
      highlights: json['highlights']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ??
          json['created_at']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'destination': destination,
      'image': image,
      'category': category,
      'duration': duration,
      'rating': rating,
      'description': description,
      'price': price,
      'currency': currency,
      'highlights': highlights,
      'createdAt': createdAt,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is double) {
      return value;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value?.toString() ?? '',
    ) ??
        0.0;
  }
}