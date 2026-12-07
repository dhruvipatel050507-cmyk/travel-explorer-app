
class AppReview {
  final String id;
  final String userId;
  final String itemId;
  final String itemType;
  final double rating;
  final String review;
  final String createdAt;
  final String status;

  const AppReview({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.itemType,
    required this.rating,
    required this.review,
    required this.createdAt,
    this.status = 'Published',
  });

  factory AppReview.fromJson(Map<String, dynamic> json) {
    return AppReview(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      itemId: (json['itemId'] ?? '').toString(),
      itemType: (json['itemType'] ?? '').toString().toUpperCase(),
      rating: double.tryParse(
        (json['rating'] ?? 0).toString(),
      ) ??
          0,
      review: (json['review'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      status: (json['status'] ?? 'Published').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'itemId': itemId,
      'itemType': itemType,
      'rating': rating,
      'review': review,
      'createdAt': createdAt,
      'status': status,
    };
  }
}
