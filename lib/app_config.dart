/// 🛠 AAKAR App Configuration
///
/// Change [deepFaceApiUrl] to your EC2 public IP before deploying.
/// Toggle [useDeepFaceBackend] in the Settings page (persisted automatically).

class AppConfig {
  AppConfig._();

  // ── API ─────────────────────────────────────────────────────────────────────
  /// Base URL for the DeepFace FastAPI backend.
  /// Local Android emulator  → 'http://10.0.2.2:8000'
  /// Local physical device   → 'http://YOUR_LAPTOP_LAN_IP:8000'
  /// EC2 production          → 'http://YOUR_EC2_PUBLIC_IP:8000'
  static const String defaultDeepFaceApiUrl = 'http://localhost:8000';

  /// Endpoint for single-image emotion detection
  static String analyzeEndpoint(String baseUrl) => '$baseUrl/analyze-emotion';

  /// Endpoint for history retrieval
  static String historyEndpoint(String baseUrl, String userId) =>
      '$baseUrl/emotion-history/$userId';

  // ── Thresholds ───────────────────────────────────────────────────────────────
  /// If confidence is below this, show "Uncertain" instead of the emotion
  static const double uncertaintyThreshold = 0.60;

  /// Max image size in bytes before compression (500 KB)
  static const int maxImageBytes = 500 * 1024;

  /// HTTP request timeout — 180s to handle first-time DeepFace model download
  /// (DeepFace downloads ~500MB of models on first inference, can take 3-5 min)
  static const Duration requestTimeout = Duration(seconds: 180);
}
