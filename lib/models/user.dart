class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String phone;
  final String country;
  final String city;
  final String profileImage;
  final String createdAt;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.phone,
    required this.country,
    required this.city,
    required this.profileImage,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ??
          json['first_name']?.toString() ??
          '',
      lastName: json['lastName']?.toString() ??
          json['last_name']?.toString() ??
          '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      profileImage: json['profileImage']?.toString() ??
          json['profile_image']?.toString() ??
          '',
      createdAt: json['createdAt']?.toString() ??
          json['created_at']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
      'phone': phone,
      'country': country,
      'city': city,
      'profileImage': profileImage,
      'createdAt': createdAt,
    };
  }

  String get fullName {
    return '$firstName $lastName'.trim();
  }
}