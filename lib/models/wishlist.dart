class Wishlist {
  final String id;
  final String userId;
  final String itemId;
  final String itemType;
  final String createdAt;

  const Wishlist({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.itemType,
    required this.createdAt,
  });

  factory Wishlist.fromJson(Map<String, dynamic> json) {
    return Wishlist(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ??
          json['user_id']?.toString() ??
          '',
      itemId: json['itemId']?.toString() ??
          json['item_id']?.toString() ??
          '',
      itemType: json['itemType']?.toString() ??
          json['item_type']?.toString() ??
          '',
      createdAt: json['createdAt']?.toString() ??
          json['created_at']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'itemId': itemId,
      'itemType': itemType,
      'createdAt': createdAt,
    };
  }
}