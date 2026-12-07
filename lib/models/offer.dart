
class Offer {
  final String id;
  final String title;
  final String image;
  final double discount;
  final String description;
  final String couponCode;
  final double originalPrice;
  final double discountedPrice;
  final String currency;
  final String validUntil;
  final String applicableOn;
  final String createdAt;

  const Offer({
    required this.id,
    required this.title,
    required this.image,
    required this.discount,
    required this.description,
    required this.couponCode,
    required this.originalPrice,
    required this.discountedPrice,
    required this.currency,
    required this.validUntil,
    required this.applicableOn,
    required this.createdAt,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    final data = <String, dynamic>{};

    for (final entry in json.entries) {
      final key = entry.key
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '');

      data[key] = entry.value;
    }

    dynamic getValue(List<String> keys) {
      for (final key in keys) {
        final normalized = key
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]'), '');

        final value = data[normalized];

        if (value != null && value.toString().trim().isNotEmpty) {
          return value;
        }
      }

      return null;
    }

    final originalPrice = _toDouble(
      getValue(['originalPrice', 'original_price']),
    );

    final discountedPrice = _toDouble(
      getValue(['discountedPrice', 'discounted_price']),
    );

    var discount = _parseDiscount(
      getValue(['discount', 'discountPercent', 'discountPercentage']),
    );

    if (discount == 0 &&
        originalPrice > 0 &&
        discountedPrice >= 0 &&
        discountedPrice <= originalPrice) {
      discount =
          ((originalPrice - discountedPrice) / originalPrice) * 100;
    }

    return Offer(
      id: getValue(['id'])?.toString().trim() ?? '',
      title: getValue(['title', 'offerTitle'])?.toString().trim() ?? '',
      image: getValue(['image', 'imageUrl'])?.toString().trim() ?? '',
      discount: discount,
      description: getValue(['description', 'details'])?.toString() ?? '',
      couponCode: getValue(['couponCode'])?.toString().trim() ?? '',
      originalPrice: originalPrice,
      discountedPrice: discountedPrice,
      currency: getValue(['currency'])?.toString().trim() ?? 'INR',
      validUntil: getValue(['validUntil'])?.toString().trim() ?? '',
      applicableOn: getValue(['applicableOn'])?.toString().trim() ?? '',
      createdAt: getValue(['createdAt'])?.toString().trim() ?? '',
    );
  }

  static double _parseDiscount(dynamic value) {
    if (value == null) return 0.0;

    if (value is num) {
      final number = value.toDouble();

      if (number > 0 && number < 1) {
        return number * 100;
      }

      return number < 0 ? 0.0 : number;
    }

    var text = value.toString().trim();

    if (text.isEmpty) return 0.0;

    final hasPercentSign = text.contains('%');

    text = text
        .replaceAll('%', '')
        .replaceAll(',', '')
        .trim();

    final number = double.tryParse(text);

    if (number == null || number < 0) return 0.0;

    if (!hasPercentSign && number > 0 && number < 1) {
      return number * 100;
    }

    return number;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;

    if (value is num) return value.toDouble();

    final text = value
        .toString()
        .trim()
        .replaceAll(',', '')
        .replaceAll('₹', '')
        .replaceAll('\$', '');

    return double.tryParse(text) ?? 0.0;
  }
}
