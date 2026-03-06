/// 🌐 Language Controller for A.A.K.A.R
///
/// Re-exports the [translate] helper and language mutation functions
/// from [app_localizations.dart] so any screen can import a single file.
///
/// Usage:
/// ```dart
/// import 'package:aakar_app/localization/language_controller.dart';
///
/// Text(translate('welcome_title'))
/// ```
export 'app_localizations.dart' show translate, setLocalizationLanguage;
