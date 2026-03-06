import 'english.dart';
import 'hindi.dart';

/// Localization helper for A.A.K.A.R.
/// Use [translate] anywhere in the app to get the localized string for a key.

// ── Global language code ──────────────────────────────────────────────────────
/// Set by [LanguageProvider] whenever the user changes language.
String _currentLanguageCode = 'en';

/// Call this from [LanguageProvider] whenever the language changes.
void setLocalizationLanguage(String code) {
  if (code == 'hi') {
    _currentLanguageCode = code;
  } else {
    _currentLanguageCode = 'en';
  }
}

/// Returns the translated string for [key] in the currently active language.
/// Falls back to English if the key is missing from the selected language map.
String translate(String key) {
  Map<String, String> map;
  switch (_currentLanguageCode) {
    case 'hi':
      map = hi;
      break;
    default:
      map = en;
  }
  return map[key] ?? en[key] ?? key;
}
