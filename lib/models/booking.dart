import 'package:flutter/foundation.dart';

@immutable
class Booking {
  final String id;
  final String userId;
  final String itemId;
  final String itemType;
  final String itemName;
  final String image;
  final String location;
  final String startDate;
  final String endDate;
  final int guests;
  final int rooms;

  final String travellerName;
  final String travellerEmail;
  final String travellerPhone;
  final String dateOfBirth;
  final String gender;

  // Kept for compatibility with existing Google Sheets columns.
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;

  final String emergencyContactName;
  final String emergencyContactPhone;

  final double basePrice;
  final double subtotal;
  final double taxes;
  final double discount;
  final double totalPrice;
  final String couponCode;

  final String status;
  final String paymentStatus;
  final String bookingReference;
  final String specialRequest;
  final String createdAt;

  const Booking({
    required this.id,
    this.userId = '',
    required this.itemId,
    required this.itemType,
    required this.itemName,
    this.image = '',
    this.location = '',
    required this.startDate,
    required this.endDate,
    this.guests = 1,
    this.rooms = 1,
    this.travellerName = '',
    this.travellerEmail = '',
    this.travellerPhone = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.pincode = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    required this.basePrice,
    this.subtotal = 0,
    this.taxes = 0,
    this.discount = 0,
    required this.totalPrice,
    this.couponCode = '',
    this.status = 'Pending',
    this.paymentStatus = 'Pending',
    this.bookingReference = '',
    this.specialRequest = '',
    this.createdAt = '',
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    String readString(
        List<String> keys, {
          String fallback = '',
        }) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
      return fallback;
    }

    double readDouble(
        List<String> keys, {
          double fallback = 0,
        }) {
      for (final key in keys) {
        final value = json[key];
        if (value == null || value.toString().trim().isEmpty) {
          continue;
        }

        final normalized = value
            .toString()
            .replaceAll(',', '')
            .replaceAll('₹', '')
            .trim();

        final parsed = double.tryParse(normalized);
        if (parsed != null) return parsed;
      }
      return fallback;
    }

    int readInt(
        List<String> keys, {
          int fallback = 1,
        }) {
      for (final key in keys) {
        final value = json[key];
        if (value == null || value.toString().trim().isEmpty) {
          continue;
        }

        final parsed = int.tryParse(value.toString().trim());
        if (parsed != null) return parsed;

        final parsedDouble = double.tryParse(value.toString().trim());
        if (parsedDouble != null) return parsedDouble.toInt();
      }
      return fallback;
    }

    return Booking(
      id: readString(['id']),
      userId: readString(['userId', 'user_id']),
      itemId: readString(['itemId', 'item_id']),
      itemType: readString(['itemType', 'item_type']),
      itemName: readString(['itemName', 'item_name']),
      image: readString(['image']),
      location: readString(['location']),
      startDate: readString(['startDate', 'start_date']),
      endDate: readString(['endDate', 'end_date']),
      guests: readInt(['guests', 'travellers', 'travelers']),
      rooms: readInt(['rooms', 'roomCount', 'room_count']),
      travellerName: readString(['travellerName', 'traveller_name']),
      travellerEmail: readString(['travellerEmail', 'traveller_email']),
      travellerPhone: readString(['travellerPhone', 'traveller_phone']),
      dateOfBirth: readString(['dateOfBirth', 'date_of_birth']),
      gender: readString(['gender']),
      address: readString(['address']),
      city: readString(['city']),
      state: readString(['state']),
      country: readString(['country']),
      pincode: readString(['pincode', 'pinCode', 'postalCode']),
      emergencyContactName: readString([
        'emergencyContactName',
        'emergency_contact_name',
      ]),
      emergencyContactPhone: readString([
        'emergencyContactPhone',
        'emergency_contact_phone',
      ]),
      basePrice: readDouble(['basePrice', 'base_price']),
      subtotal: readDouble(['subtotal']),
      taxes: readDouble(['taxes']),
      discount: readDouble(['discount']),
      totalPrice: readDouble(['totalPrice', 'total_price']),
      couponCode: readString(['couponCode', 'coupon_code']),
      status: readString(['status'], fallback: 'Pending'),
      paymentStatus: readString(
        ['paymentStatus', 'payment_status'],
        fallback: 'Pending',
      ),
      bookingReference: readString([
        'bookingReference',
        'booking_reference',
      ]),
      specialRequest: readString(['specialRequest', 'special_request']),
      createdAt: readString(['createdAt', 'created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'itemId': itemId,
      'itemType': itemType,
      'itemName': itemName,
      'image': image,
      'location': location,
      'startDate': startDate,
      'endDate': endDate,
      'guests': guests,
      'rooms': rooms,
      'travellerName': travellerName,
      'travellerEmail': travellerEmail,
      'travellerPhone': travellerPhone,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'basePrice': basePrice,
      'subtotal': subtotal,
      'taxes': taxes,
      'discount': discount,
      'totalPrice': totalPrice,
      'couponCode': couponCode,
      'status': status,
      'paymentStatus': paymentStatus,
      'bookingReference': bookingReference,
      'specialRequest': specialRequest,
      'createdAt': createdAt,
    };
  }

  Booking copyWith({
    String? id,
    String? userId,
    String? itemId,
    String? itemType,
    String? itemName,
    String? image,
    String? location,
    String? startDate,
    String? endDate,
    int? guests,
    int? rooms,
    String? travellerName,
    String? travellerEmail,
    String? travellerPhone,
    String? dateOfBirth,
    String? gender,
    String? address,
    String? city,
    String? state,
    String? country,
    String? pincode,
    String? emergencyContactName,
    String? emergencyContactPhone,
    double? basePrice,
    double? subtotal,
    double? taxes,
    double? discount,
    double? totalPrice,
    String? couponCode,
    String? status,
    String? paymentStatus,
    String? bookingReference,
    String? specialRequest,
    String? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      itemId: itemId ?? this.itemId,
      itemType: itemType ?? this.itemType,
      itemName: itemName ?? this.itemName,
      image: image ?? this.image,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      guests: guests ?? this.guests,
      rooms: rooms ?? this.rooms,
      travellerName: travellerName ?? this.travellerName,
      travellerEmail: travellerEmail ?? this.travellerEmail,
      travellerPhone: travellerPhone ?? this.travellerPhone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      emergencyContactName:
      emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
      emergencyContactPhone ?? this.emergencyContactPhone,
      basePrice: basePrice ?? this.basePrice,
      subtotal: subtotal ?? this.subtotal,
      taxes: taxes ?? this.taxes,
      discount: discount ?? this.discount,
      totalPrice: totalPrice ?? this.totalPrice,
      couponCode: couponCode ?? this.couponCode,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookingReference: bookingReference ?? this.bookingReference,
      specialRequest: specialRequest ?? this.specialRequest,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}