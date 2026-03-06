import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_config.dart';

class SettingsProvider with ChangeNotifier {
  bool _soundEffectsEnabled = true;
  bool _ttsEnabled = true;
  bool _colorBlindMode = false;
  double _ttsSpeed = 1.0;
  bool _isDarkMode = true;
  bool _useDeepFaceBackend = false;
  String _deepFaceApiUrl = AppConfig.defaultDeepFaceApiUrl;

  bool get soundEffectsEnabled => _soundEffectsEnabled;
  bool get ttsEnabled => _ttsEnabled;
  bool get colorBlindMode => _colorBlindMode;
  double get ttsSpeed => _ttsSpeed;
  bool get isDarkMode => _isDarkMode;
  bool get useDeepFaceBackend => _useDeepFaceBackend;
  String get deepFaceApiUrl => _deepFaceApiUrl;

  SettingsProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEffectsEnabled = prefs.getBool('sound_effects') ?? true;
    _ttsEnabled = prefs.getBool('tts_enabled') ?? true;
    _colorBlindMode = prefs.getBool('color_blind_mode') ?? false;
    _ttsSpeed = prefs.getDouble('tts_speed') ?? 1.0;
    _isDarkMode = prefs.getBool('is_dark_mode') ?? true;
    _useDeepFaceBackend = prefs.getBool('use_deepface_backend') ?? false;
    _deepFaceApiUrl = prefs.getString('deepface_api_url') ?? AppConfig.defaultDeepFaceApiUrl;
    notifyListeners();
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_effects', _soundEffectsEnabled);
    await prefs.setBool('tts_enabled', _ttsEnabled);
    await prefs.setBool('color_blind_mode', _colorBlindMode);
    await prefs.setDouble('tts_speed', _ttsSpeed);
    await prefs.setBool('is_dark_mode', _isDarkMode);
    await prefs.setBool('use_deepface_backend', _useDeepFaceBackend);
    await prefs.setString('deepface_api_url', _deepFaceApiUrl);
  }

  void toggleSoundEffects() {
    _soundEffectsEnabled = !_soundEffectsEnabled;
    notifyListeners();
    _savePrefs();
  }

  void toggleTTS() {
    _ttsEnabled = !_ttsEnabled;
    notifyListeners();
    _savePrefs();
  }

  void toggleColorBlindMode() {
    _colorBlindMode = !_colorBlindMode;
    notifyListeners();
    _savePrefs();
  }

  void setTTSSpeed(double speed) {
    _ttsSpeed = speed;
    notifyListeners();
    _savePrefs();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    _savePrefs();
  }

  void setDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
    _savePrefs();
  }

  void loadSettings({
    required bool soundEffects,
    required bool tts,
    required bool colorBlind,
    required double ttsSpeed,
  }) {
    _soundEffectsEnabled = soundEffects;
    _ttsEnabled = tts;
    _colorBlindMode = colorBlind;
    _ttsSpeed = ttsSpeed;
    notifyListeners();
    _savePrefs();
  }

  void toggleDeepFaceBackend() {
    _useDeepFaceBackend = !_useDeepFaceBackend;
    notifyListeners();
    _savePrefs();
  }

  void setDeepFaceApiUrl(String url) {
    _deepFaceApiUrl = url.trim().isEmpty ? AppConfig.defaultDeepFaceApiUrl : url.trim();
    notifyListeners();
    _savePrefs();
  }
}
