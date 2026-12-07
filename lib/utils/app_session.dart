// lib/utils/app_session.dart

import '../models/user.dart';

class AppSession {
  AppSession._();

  static User? currentUser;

  static bool get isLoggedIn {
    return currentUser != null;
  }

  static String get userId {
    return currentUser?.id ?? '';
  }

  static String get userName {
    if (currentUser == null) {
      return '';
    }

    final firstName = currentUser!.firstName.trim();
    final lastName = currentUser!.lastName.trim();

    return '$firstName $lastName'.trim();
  }

  static String get email {
    return currentUser?.email ?? '';
  }

  static void setUser(User user) {
    currentUser = user;
  }

  static void clear() {
    currentUser = null;
  }
}