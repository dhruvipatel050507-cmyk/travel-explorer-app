
import 'package:dio/dio.dart';

import '../models/booking.dart';
import '../models/destination.dart';
import '../models/hotel.dart';
import '../models/notification.dart';
import '../models/offer.dart';
import '../models/tour_package.dart';
import '../models/user.dart';
import '../models/wishlist.dart';
import '../models/review.dart';

class ApiService {
  // ============================================================
  // DIO
  // ============================================================

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 25),
      sendTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
      followRedirects: true,
      maxRedirects: 5,
    ),
  );

  // ============================================================
  // GOOGLE APPS SCRIPT WEB APP URL
  // ============================================================

  static const String baseUrl =
      'https://script.google.com/macros/s/AKfycbxVd84ithRRbQVslRxL1TI-v8ZqrwoFB3JbKhY9VCevKFCBeCfQdD81qYEsKQ-qZrTFvQ/exec';

  // ============================================================
  // CACHE
  // ============================================================

  static final Map<String, List<Map<String, dynamic>>> _cache = {};

  static void clearCache() {
    _cache.clear();
  }

  static void clearSheetCache(String sheetName) {
    _cache.remove(sheetName);
  }

  // ============================================================
  // ERROR FORMATTER
  // ============================================================

  static String _formatError(
      Object? error, {
        required String action,
      }) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Connection timeout while trying to $action.';

        case DioExceptionType.sendTimeout:
          return 'Request timeout while trying to $action.';

        case DioExceptionType.receiveTimeout:
          return 'Server response timeout while trying to $action.';

        case DioExceptionType.connectionError:
          return 'Unable to connect to Travel Explorer server.';

        case DioExceptionType.badResponse:
          return 'Server returned an error while trying to $action.';

        case DioExceptionType.cancel:
          return 'Request was cancelled.';

        default:
          return error.message ?? 'Unable to $action.';
      }
    }

    String message = error?.toString() ?? 'Unable to $action.';

    if (message.startsWith('Exception: ')) {
      message = message.substring(11);
    }

    return message;
  }

  // ============================================================
  // GET DATA
  // ============================================================

  static Future<List<Map<String, dynamic>>> _getData(
      String sheetName, {
        bool forceRefresh = false,
      }) async {
    if (!forceRefresh && _cache.containsKey(sheetName)) {
      return List<Map<String, dynamic>>.from(_cache[sheetName]!);
    }

    Object? lastError;

    for (int attempt = 1; attempt <= 3; attempt++) {
      try {
        final response = await _dio.get(
          baseUrl,
          queryParameters: {
            'action': 'getData',
            'sheet': sheetName,
          },
        ).timeout(const Duration(seconds: 25));

        final data = response.data;

        if (data is Map &&
            data['success'] == true &&
            data['data'] is List) {
          final result = List<Map<String, dynamic>>.from(
            (data['data'] as List).map(
                  (item) => Map<String, dynamic>.from(item as Map),
            ),
          );

          _cache[sheetName] = result;
          return result;
        }

        lastError = Exception(
          data is Map
              ? data['message']?.toString() ?? 'Failed to load $sheetName'
              : 'Invalid server response',
        );
      } catch (e) {
        lastError = e;
      }

      if (attempt < 3) {
        await Future<void>.delayed(
          Duration(milliseconds: 700 * attempt),
        );
      }
    }

    if (_cache.containsKey(sheetName)) {
      return List<Map<String, dynamic>>.from(_cache[sheetName]!);
    }

    throw Exception(
      _formatError(lastError, action: 'load $sheetName'),
    );
  }

  // ============================================================
  // USERS
  // ============================================================

  static Future<List<User>> getUsers({
    bool forceRefresh = false,
  }) async {
    final data = await _getData(
      'Users',
      forceRefresh: forceRefresh,
    );

    return data.map((item) => User.fromJson(item)).toList();
  }

  // ============================================================
  // DESTINATIONS
  // ============================================================

  static Future<List<Destination>> getDestinations({
    bool forceRefresh = false,
  }) async {
    final data = await _getData(
      'Destinations',
      forceRefresh: forceRefresh,
    );

    return data.map((item) => Destination.fromJson(item)).toList();
  }

  // ============================================================
  // HOTELS
  // ============================================================

  static Future<List<Hotel>> getHotels({
    bool forceRefresh = false,
  }) async {
    final data = await _getData(
      'Hotels',
      forceRefresh: forceRefresh,
    );

    return data.map((item) => Hotel.fromJson(item)).toList();
  }

  // ============================================================
  // TOUR PACKAGES
  // ============================================================

  static Future<List<TourPackage>> getTourPackages({
    bool forceRefresh = false,
  }) async {
    final data = await _getData(
      'TourPackages',
      forceRefresh: forceRefresh,
    );

    return data.map((item) => TourPackage.fromJson(item)).toList();
  }

  // ============================================================
  // OFFERS
  // ============================================================

  static Future<List<Offer>> getOffers({
    bool forceRefresh = false,
  }) async {
    final data = await _getData(
      'Offers',
      forceRefresh: forceRefresh,
    );

    return data.map((item) => Offer.fromJson(item)).toList();
  }

  // ============================================================
  // NOTIFICATIONS
  // ============================================================

  static Future<List<AppNotification>> getNotifications([
    String? userId,
    bool forceRefresh = false,
  ]) async {
    final data = await _getData(
      'Notifications',
      forceRefresh: forceRefresh,
    );

    if (userId == null || userId.trim().isEmpty) {
      return data.map((item) => AppNotification.fromJson(item)).toList();
    }

    final normalizedUserId = userId.trim();

    return data
        .where(
          (item) =>
      item['userId']?.toString().trim() == normalizedUserId,
    )
        .map((item) => AppNotification.fromJson(item))
        .toList();
  }

  // ============================================================
  // BOOKINGS
  // ============================================================

  static Future<List<Booking>> getBookings([
    String? userId,
    bool forceRefresh = false,
  ]) async {
    final data = await _getData(
      'Bookings',
      forceRefresh: forceRefresh,
    );

    if (userId == null || userId.trim().isEmpty) {
      return data.map((item) => Booking.fromJson(item)).toList();
    }

    final normalizedUserId = userId.trim();

    return data
        .where(
          (item) => item['userId']?.toString().trim() == normalizedUserId,
    )
        .map((item) => Booking.fromJson(item))
        .toList();
  }

  // ============================================================
  // WISHLIST
  // ============================================================

  static Future<List<Wishlist>> getWishlist([
    String? userId,
    bool forceRefresh = false,
  ]) async {
    final data = await _getData(
      'Wishlist',
      forceRefresh: forceRefresh,
    );

    if (userId == null || userId.trim().isEmpty) {
      return data.map((item) => Wishlist.fromJson(item)).toList();
    }

    final normalizedUserId = userId.trim();

    return data
        .where(
          (item) => item['userId']?.toString().trim() == normalizedUserId,
    )
        .map((item) => Wishlist.fromJson(item))
        .toList();
  }

  // ============================================================
  // LOGIN
  // ============================================================

  static Future<User?> login(
      String email,
      String password,
      ) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'login',
          'email': email.trim(),
          'password': password,
        },
      ).timeout(const Duration(seconds: 25));

      final data = response.data;

      if (data is Map &&
          data['success'] == true &&
          data['data'] != null) {
        return User.fromJson(
          Map<String, dynamic>.from(data['data'] as Map),
        );
      }

      if (data is Map && data['success'] == false) {
        return null;
      }

      return null;
    } on DioException catch (e) {
      throw Exception(_formatError(e, action: 'login'));
    } catch (e) {
      throw Exception(_formatError(e, action: 'login'));
    }
  }

  // ============================================================
  // SEND EMAIL OTP
  // ============================================================

  static Future<void> sendEmailOtp(String email) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'sendEmailOtp',
          'email': email.trim(),
        },
      ).timeout(const Duration(seconds: 30));

      final data = response.data;

      if (data is Map && data['success'] == true) {
        return;
      }

      throw Exception(
        data is Map
            ? data['message']?.toString() ?? 'Unable to send OTP.'
            : 'Invalid response from server.',
      );
    } on DioException catch (e) {
      throw Exception(
        _formatError(e, action: 'send email verification code'),
      );
    } catch (e) {
      String message = e.toString();

      if (message.startsWith('Exception: ')) {
        message = message.substring(11);
      }

      throw Exception(message);
    }
  }

  // ============================================================
  // VERIFY EMAIL OTP
  // ============================================================

  static Future<String> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'verifyEmailOtp',
          'email': email.trim(),
          'otp': otp.trim(),
        },
      ).timeout(const Duration(seconds: 30));

      final data = response.data;

      if (data is Map && data['success'] == true) {
        final token = data['verificationToken']?.toString() ?? '';

        if (token.isEmpty) {
          throw Exception(
            'Email verified, but the server did not return a verification token.',
          );
        }

        return token;
      }

      throw Exception(
        data is Map
            ? data['message']?.toString() ?? 'OTP verification failed.'
            : 'Invalid response from server.',
      );
    } on DioException catch (e) {
      throw Exception(_formatError(e, action: 'verify your email'));
    } catch (e) {
      String message = e.toString();

      if (message.startsWith('Exception: ')) {
        message = message.substring(11);
      }

      throw Exception(message);
    }
  }

  // ============================================================
  // SIGN UP
  // ============================================================

  static Future<bool> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required String country,
    required String city,
    required String verificationToken,
  }) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'signup',
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'email': email.trim(),
          'password': password,
          'phone': phone.trim(),
          'country': country.trim(),
          'city': city.trim(),
          'profileImage': '',
          'createdAt': DateTime.now().toIso8601String(),
          'verificationToken': verificationToken,
        },
      ).timeout(const Duration(seconds: 30));

      final data = response.data;

      if (data is Map && data['success'] == true) {
        clearSheetCache('Users');
        return true;
      }

      if (data is Map && data['success'] == false) {
        throw Exception(
          data['message']?.toString() ?? 'Signup failed.',
        );
      }

      throw Exception('Invalid signup response from server.');
    } on DioException catch (e) {
      throw Exception(
        _formatError(e, action: 'create your account'),
      );
    } catch (e) {
      String message = e.toString();

      if (message.startsWith('Exception: ')) {
        message = message.substring(11);
      }

      throw Exception(message);
    }
  }

  // ============================================================
  // ADD RECORD
  // ============================================================

  static Future<bool> addRecord(
      String sheetName,
      Map<String, dynamic> data,
      ) async {
    try {
      final queryParameters = <String, dynamic>{
        'action': 'add',
        'sheet': sheetName,
      };

      data.forEach((key, value) {
        queryParameters[key] = value?.toString() ?? '';
      });

      final response = await _dio.get(
        baseUrl,
        queryParameters: queryParameters,
      ).timeout(const Duration(seconds: 30));

      final responseData = response.data;

      if (responseData is Map && responseData['success'] == true) {
        clearSheetCache(sheetName);
        return true;
      }

      throw Exception(
        responseData is Map
            ? responseData['message']?.toString() ?? 'Request failed'
            : 'Invalid server response',
      );
    } on DioException catch (e) {
      throw Exception(
        _formatError(e, action: 'add data to $sheetName'),
      );
    } catch (e) {
      String message = e.toString();

      if (message.startsWith('Exception: ')) {
        message = message.substring(11);
      }

      throw Exception(message);
    }
  }

  // ============================================================
  // UPDATE RECORD
  // ============================================================

  static Future<bool> updateRecord(
      String sheetName,
      String id,
      Map<String, dynamic> data,
      ) async {
    try {
      final queryParameters = <String, dynamic>{
        'action': 'update',
        'sheet': sheetName,
        'id': id,
      };

      data.forEach((key, value) {
        queryParameters[key] = value?.toString() ?? '';
      });

      final response = await _dio.get(
        baseUrl,
        queryParameters: queryParameters,
      ).timeout(const Duration(seconds: 30));

      final responseData = response.data;

      if (responseData is Map && responseData['success'] == true) {
        clearSheetCache(sheetName);
        return true;
      }

      throw Exception(
        responseData is Map
            ? responseData['message']?.toString() ?? 'Update failed'
            : 'Invalid server response',
      );
    } on DioException catch (e) {
      throw Exception(
        _formatError(e, action: 'update data in $sheetName'),
      );
    } catch (e) {
      String message = e.toString();

      if (message.startsWith('Exception: ')) {
        message = message.substring(11);
      }

      throw Exception(message);
    }
  }

  // ============================================================
  // DELETE RECORD
  // ============================================================

  static Future<bool> deleteRecord(
      String sheetName,
      String id,
      ) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'delete',
          'sheet': sheetName,
          'id': id,
        },
      ).timeout(const Duration(seconds: 30));

      final responseData = response.data;

      if (responseData is Map && responseData['success'] == true) {
        clearSheetCache(sheetName);
        return true;
      }

      throw Exception(
        responseData is Map
            ? responseData['message']?.toString() ?? 'Delete failed'
            : 'Invalid server response',
      );
    } on DioException catch (e) {
      throw Exception(
        _formatError(e, action: 'delete data from $sheetName'),
      );
    } catch (e) {
      String message = e.toString();

      if (message.startsWith('Exception: ')) {
        message = message.substring(11);
      }

      throw Exception(message);
    }
  }

  // ============================================================
  // UPDATE PASSWORD
  // ============================================================

  static Future<bool> updatePassword(
      String email,
      String newPassword,
      ) async {
    try {
      final users = await _getData(
        'Users',
        forceRefresh: true,
      );

      final normalizedEmail = email.trim().toLowerCase();

      final matchingUsers = users.where(
            (user) =>
        user['email']?.toString().trim().toLowerCase() ==
            normalizedEmail,
      );

      if (matchingUsers.isEmpty) {
        return false;
      }

      final userId = matchingUsers.first['id']?.toString() ?? '';

      if (userId.isEmpty) {
        return false;
      }

      return await updateRecord(
        'Users',
        userId,
        {
          'password': newPassword,
        },
      );
    } catch (e) {
      String message = e.toString();

      if (message.startsWith('Exception: ')) {
        message = message.substring(11);
      }

      throw Exception('Password update error: $message');
    }
  }

  // ============================================================
  // MARK NOTIFICATION AS READ
  // ============================================================

  static Future<bool> markNotificationRead(
      String notificationId,
      ) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'markRead',
          'id': notificationId,
        },
      ).timeout(const Duration(seconds: 25));

      final data = response.data;

      if (data is Map && data['success'] == true) {
        clearSheetCache('Notifications');
        return true;
      }

      return false;
    } on DioException catch (e) {
      throw Exception(
        _formatError(e, action: 'mark notification as read'),
      );
    } catch (_) {
      throw Exception('Unable to mark notification as read.');
    }
  }


  // ============================================================
  // RATINGS & REVIEWS
  // ============================================================


  static Future<List<AppReview>> getReviews({
    required String itemId,
    required String itemType,
    bool forceRefresh = false,
  }) async {
    final data = await _getData(
      'Reviews',
      forceRefresh: forceRefresh,
    );

    return data
        .map((item) => AppReview.fromJson(item))
        .where((review) =>
    review.itemId.trim() == itemId.trim() &&
        review.itemType.trim().toUpperCase() ==
            itemType.trim().toUpperCase() &&
        review.status.trim().toLowerCase() == 'published' &&
        review.rating >= 1 &&
        review.rating <= 5)
        .toList();
  }


  static Future<double> getAverageRating({
    required String itemId,
    required String itemType,
  }) async {
    final reviews = await getReviews(
      itemId: itemId,
      itemType: itemType,
    );

    if (reviews.isEmpty) return 0;

    final total = reviews.fold<double>(
      0,
          (sum, review) => sum + review.rating,
    );

    return total / reviews.length;
  }


  static Future<bool> submitReview({
    required String userId,
    required String itemId,
    required String itemType,
    required double rating,
    required String review,
  }) async {
    final normalizedUserId = userId.trim();
    final normalizedItemId = itemId.trim();
    final normalizedType = itemType.trim().toUpperCase();
    final normalizedReview = review.trim();

    if (normalizedUserId.isEmpty ||
        normalizedItemId.isEmpty) {
      throw Exception('User or item information is missing.');
    }

    if (normalizedType != 'HOTEL' &&
        normalizedType != 'PACKAGE') {
      throw Exception('Invalid review item type.');
    }

    if (rating < 1 || rating > 5) {
      throw Exception('Please select a rating from 1 to 5.');
    }

    if (normalizedReview.isEmpty) {
      throw Exception('Please write a review.');
    }

    final reviews = await getReviews(
      itemId: normalizedItemId,
      itemType: normalizedType,
      forceRefresh: true,
    );

    final duplicate = reviews.any(
          (item) => item.userId.trim() == normalizedUserId,
    );

    if (duplicate) {
      throw Exception('You have already reviewed this item.');
    }

    final now = DateTime.now();

    final record = AppReview(
      id: 'review_${now.millisecondsSinceEpoch}',
      userId: normalizedUserId,
      itemId: normalizedItemId,
      itemType: normalizedType,
      rating: rating,
      review: normalizedReview,
      createdAt: now.toIso8601String(),
      status: 'Pending',
    );

    final saved = await addRecord(
      'Reviews',
      record.toJson(),
    );

    clearSheetCache('Reviews');

    return saved;
  }


  // ============================================================
  // FORGOT PASSWORD - SEND OTP
  // ============================================================
  static Future<Map<String, dynamic>> sendPasswordResetOtp(
      String email,
      ) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'sendPasswordResetOtp',
          'email': email.trim().toLowerCase(),
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      if (data['success'] != true) {
        throw Exception(
          data['message']?.toString() ?? 'Unable to send reset OTP.',
        );
      }

      return data;
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // FORGOT PASSWORD - VERIFY OTP
  // ============================================================
  static Future<String> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'verifyPasswordResetOtp',
          'email': email.trim().toLowerCase(),
          'otp': otp.trim(),
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      if (data['success'] != true) {
        throw Exception(
          data['message']?.toString() ?? 'Invalid or expired OTP.',
        );
      }

      final token = data['resetToken']?.toString() ?? '';

      if (token.isEmpty) {
        throw Exception('Reset token was not returned by the server.');
      }

      return token;
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // FORGOT PASSWORD - SAVE NEW PASSWORD
  // ============================================================
  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String newPassword,
    required String resetToken,
  }) async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'resetPassword',
          'email': email.trim().toLowerCase(),
          'newPassword': newPassword,
          'resetToken': resetToken,
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      if (data['success'] != true) {
        throw Exception(
          data['message']?.toString() ?? 'Unable to reset password.',
        );
      }

      return data;
    } catch (e) {
      rethrow;
    }
  }


  // ============================================================
  // HEALTH CHECK
  // ============================================================

  static Future<bool> checkHealth() async {
    try {
      final response = await _dio.get(
        baseUrl,
        queryParameters: {
          'action': 'health',
        },
      ).timeout(const Duration(seconds: 15));

      final data = response.data;

      return data is Map && data['success'] == true;
    } catch (_) {
      return false;
    }
  }
}
