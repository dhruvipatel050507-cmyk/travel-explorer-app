
class PendingCoupon {
  PendingCoupon._();

  static String code = '';

  static void set(String value) {
    code = value.trim().toUpperCase();
  }

  static String consume() {
    final value = code;
    code = '';
    return value;
  }

  static void clear() {
    code = '';
  }
}
