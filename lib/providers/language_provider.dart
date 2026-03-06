import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../localization/app_localizations.dart';

/// 🌐 LanguageProvider — persists language choice via SharedPreferences.
///
/// Language codes:
///   "en" → English
///   "hi" → Hindi
class LanguageProvider extends ChangeNotifier {
  static const _key = 'selected_language';

  String _languageCode = 'en';
  bool _hasLanguage = false;

  /// The currently selected BCP-47 language code ('en' or 'hi').
  String get languageCode => _languageCode;

  /// True once a language choice has been persisted to SharedPreferences.
  /// Used by AuthWrapper to decide whether to show Language Selection.
  bool get hasLanguage => _hasLanguage;

  /// Load persisted language on app start. Call once from main().
  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      _languageCode = saved;
      _hasLanguage = true;
      setLocalizationLanguage(_languageCode);
    }
    notifyListeners();
  }

  /// Save the user's choice and update the localisation helper.
  Future<void> setLanguage(String code) async {
    _languageCode = code;
    _hasLanguage = true;
    setLocalizationLanguage(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    notifyListeners();
  }

  /// Clear saved language (e.g. on logout) so onboarding shows again.
  Future<void> clearLanguage() async {
    _hasLanguage = false;
    _languageCode = 'en';
    setLocalizationLanguage('en');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    notifyListeners();
  }
}
