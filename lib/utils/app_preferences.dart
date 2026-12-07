
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences extends ChangeNotifier {
  AppPreferences._();

  static final AppPreferences instance = AppPreferences._();

  static const String _languageKey = 'app_language';
  static const String _currencyKey = 'app_currency';

  String _language = 'English';
  String _currency = 'INR ₹';

  String get language => _language;
  String get currency => _currency;

  String get languageCode {
    switch (_language) {
      case 'Hindi':
        return 'hi';
      case 'Gujarati':
        return 'gu';
      default:
        return 'en';
    }
  }

  String get currencyCode {
    switch (_currency) {
      case 'USD \$':
        return 'USD';
      case 'EUR €':
        return 'EUR';
      case 'GBP £':
        return 'GBP';
      default:
        return 'INR';
    }
  }

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    _language = prefs.getString(_languageKey) ?? 'English';
    _currency = prefs.getString(_currencyKey) ?? 'INR ₹';

    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    if (!['English', 'Hindi', 'Gujarati'].contains(language)) return;

    _language = language;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);

    notifyListeners();
  }

  Future<void> setCurrency(String currency) async {
    if (!['INR ₹', 'USD \$', 'EUR €', 'GBP £'].contains(currency)) return;

    _currency = currency;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency);

    notifyListeners();
  }
}
