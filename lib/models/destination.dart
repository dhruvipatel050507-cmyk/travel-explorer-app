class Destination {
  final String id;
  final String name;
  final String country;
  final String category;
  final String image;
  final double rating;
  final String description;
  final String bestTime;
  final double priceFrom;
  final String currency;
  final String createdAt;

  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.category,
    required this.image,
    required this.rating,
    required this.description,
    required this.bestTime,
    required this.priceFrom,
    required this.currency,
    required this.createdAt,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      rating: double.tryParse(
        json['rating']?.toString() ?? '0',
      ) ??
          0.0,
      description: json['description']?.toString() ?? '',
      bestTime: json['bestTime']?.toString() ??
          json['best_time']?.toString() ??
          '',
      priceFrom: double.tryParse(
        json['priceFrom']?.toString() ??
            json['price_from']?.toString() ??
            '0',
      ) ??
          0.0,
      currency: json['currency']?.toString() ?? 'INR',
      createdAt: json['createdAt']?.toString() ??
          json['created_at']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'category': category,
      'image': image,
      'rating': rating,
      'description': description,
      'bestTime': bestTime,
      'priceFrom': priceFrom,
      'currency': currency,
      'createdAt': createdAt,
    };
  }
}