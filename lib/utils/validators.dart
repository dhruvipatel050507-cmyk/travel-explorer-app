// validators.dart

class Validators {
  Validators._();

  // ============================================================
  // REQUIRED FIELD
  // ============================================================

  static String? required(
      String? value, {
        String fieldName = 'This field',
      }) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  // ============================================================
  // NAME
  // ============================================================

  static String? name(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Name is required';
    }

    if (text.length < 2) {
      return 'Name must be at least 2 characters';
    }

    if (text.length > 50) {
      return 'Name cannot exceed 50 characters';
    }

    final nameRegex = RegExp(
      r"^[a-zA-ZÀ-ÿ\s.'-]+$",
    );

    if (!nameRegex.hasMatch(text)) {
      return 'Please enter a valid name';
    }

    return null;
  }

  // ============================================================
  // EMAIL
  // ============================================================

  static String? email(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[\w\.-]+@[\w\.-]+\.\w+$',
    );

    if (!emailRegex.hasMatch(text)) {
      return 'Please enter a valid email';
    }

    return null;
  }

  // ============================================================
  // PASSWORD
  // ============================================================

  static String? password(String? value) {
    final text = value ?? '';

    if (text.isEmpty) {
      return 'Password is required';
    }

    if (text.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (text.length > 100) {
      return 'Password cannot exceed 100 characters';
    }

    return null;
  }

  // ============================================================
  // STRONG PASSWORD
  // ============================================================

  static String? strongPassword(String? value) {
    final text = value ?? '';

    if (text.isEmpty) {
      return 'Password is required';
    }

    if (text.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (!RegExp(r'[A-Z]').hasMatch(text)) {
      return 'Use at least one uppercase letter';
    }

    if (!RegExp(r'[a-z]').hasMatch(text)) {
      return 'Use at least one lowercase letter';
    }

    if (!RegExp(r'[0-9]').hasMatch(text)) {
      return 'Use at least one number';
    }

    return null;
  }

  // ============================================================
  // CONFIRM PASSWORD
  // ============================================================

  static String? confirmPassword(
      String? value,
      String password,
      ) {
    final text = value ?? '';

    if (text.isEmpty) {
      return 'Please confirm your password';
    }

    if (text != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  // ============================================================
  // PHONE
  // ============================================================

  static String? phone(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Phone number is required';
    }

    final phoneRegex = RegExp(
      r'^[0-9]{10}$',
    );

    if (!phoneRegex.hasMatch(text)) {
      return 'Enter a valid 10-digit phone number';
    }

    return null;
  }

  // ============================================================
  // SUBJECT
  // ============================================================

  static String? subject(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Subject is required';
    }

    if (text.length < 3) {
      return 'Subject must be at least 3 characters';
    }

    if (text.length > 100) {
      return 'Subject cannot exceed 100 characters';
    }

    return null;
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  static String? message(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Message is required';
    }

    if (text.length < 10) {
      return 'Message must be at least 10 characters';
    }

    if (text.length > 1000) {
      return 'Message cannot exceed 1000 characters';
    }

    return null;
  }

  // ============================================================
  // SEARCH
  // ============================================================

  static String? search(String? value) {
    final text = value?.trim() ?? '';

    if (text.length > 100) {
      return 'Search text is too long';
    }

    return null;
  }

  // ============================================================
  // COUPON CODE
  // ============================================================

  static String? couponCode(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Coupon code is required';
    }

    if (text.length < 3) {
      return 'Invalid coupon code';
    }

    if (text.length > 30) {
      return 'Coupon code is too long';
    }

    return null;
  }

  // ============================================================
  // GUEST COUNT
  // ============================================================

  static String? guests(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Number of guests is required';
    }

    final count = int.tryParse(text);

    if (count == null) {
      return 'Enter a valid number';
    }

    if (count < 1) {
      return 'At least 1 guest is required';
    }

    if (count > 20) {
      return 'Maximum 20 guests allowed';
    }

    return null;
  }

  // ============================================================
  // GENERAL TEXT
  // ============================================================

  static String? text(
      String? value, {
        String fieldName = 'This field',
        int minLength = 1,
        int maxLength = 500,
      }) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return '$fieldName is required';
    }

    if (text.length < minLength) {
      return '$fieldName must be at least '
          '$minLength characters';
    }

    if (text.length > maxLength) {
      return '$fieldName cannot exceed '
          '$maxLength characters';
    }

    return null;
  }
}