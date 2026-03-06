import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import '../app_config.dart';

/// 🌐 DeepFace Service
///
/// Sends a face image to the AAKAR FastAPI backend and returns
/// a Map<String, double> of emotion → probability (0.0–1.0),
/// matching the same shape used by on-device MLService.
class DeepFaceService {
  DeepFaceService._();

  // ─── Public API ─────────────────────────────────────────────────────────────

  /// Analyzes facial emotion from [imageFile] using the DeepFace backend.
  ///
  /// Returns a `Map<String, double>` where keys are emotion labels and
  /// values are probabilities (0.0–1.0), e.g.:
  /// ```json
  /// { "Happy": 0.82, "Sad": 0.05, "Angry": 0.03, ... }
  /// ```
  ///
  /// Returns `{ "Uncertain": 1.0 }` when confidence < threshold (60%).
  /// Returns `{ "No Face": 1.0 }` when no face is detected.
  /// Returns `{ "Offline": 1.0 }` on network errors.
  static Future<Map<String, double>> analyze(
    File imageFile, {
    String userId = 'anonymous',
    String? apiBaseUrl,
  }) async {
    final baseUrl = apiBaseUrl ?? AppConfig.defaultDeepFaceApiUrl;

    try {
      // ── 1. Compress image to < 500 KB ────────────────────────────────────
      final compressed = await _compressImage(imageFile);

      // ── 2. Build multipart request ────────────────────────────────────────
      final uri = Uri.parse(AppConfig.analyzeEndpoint(baseUrl));
      final request = http.MultipartRequest('POST', uri)
        ..fields['user_id'] = userId
        ..files.add(http.MultipartFile.fromBytes(
          'image',
          compressed,
          filename: 'face.jpg',
        ));

      // ── 3. Send with timeout ──────────────────────────────────────────────
      print('🌐 DeepFace: Sending to $uri (${compressed.length} bytes)');
      final streamed = await request.send().timeout(AppConfig.requestTimeout);
      final response = await http.Response.fromStream(streamed);
      print('🌐 DeepFace: Status ${response.statusCode}');
      print('🌐 DeepFace: Body: ${response.body.substring(0, response.body.length.clamp(0, 300))}');

      if (response.statusCode == 200) {
        return _parseSuccess(response.body);
      } else if (response.statusCode == 422) {
        return {'No Face': 1.0};
      } else {
        return {'Error': 1.0};
      }
    } on SocketException catch (e) {
      print('🌐 DeepFace: SocketException: $e');
      return {'Offline': 1.0};
    } on TimeoutException catch (e) {
      print('🌐 DeepFace: TimeoutException: $e');
      return {'Timeout': 1.0};
    } on Exception catch (e) {
      print('🌐 DeepFace: Exception: $e');
      return {'Error': 1.0};
    }
  }

  /// Quick connectivity check. Returns true if the backend is reachable.
  static Future<bool> checkConnectivity(String apiBaseUrl) async {
    try {
      final response = await http
          .get(Uri.parse(apiBaseUrl))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─── Private helpers ─────────────────────────────────────────────────────────

  /// Compresses [file] to JPEG ≤ [AppConfig.maxImageBytes].
  static Future<Uint8List> _compressImage(File file) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;

    // Resize if either dimension > 512px
    final resized = (decoded.width > 512 || decoded.height > 512)
        ? img.copyResize(decoded, width: 512)
        : decoded;

    // Encode at 80% quality first
    Uint8List encoded = Uint8List.fromList(img.encodeJpg(resized, quality: 80));

    // If still too large, reduce to 60%
    if (encoded.length > AppConfig.maxImageBytes) {
      encoded = Uint8List.fromList(img.encodeJpg(resized, quality: 60));
    }

    return encoded;
  }

  /// The 7 FER2013 emotion labels used by both the AAKAR app and DeepFace.
  /// Capitalized to match the Flutter app's Emotions.ferLabels.
  static const List<String> _appEmotions = [
    'Angry', 'Disgust', 'Fear', 'Happy', 'Neutral', 'Sad', 'Surprise',
  ];

  /// Parses the backend JSON response into `Map<String, double>`.
  ///
  /// Backend already returns capitalized, normalized keys (0.0–1.0).
  /// This method ensures ONLY the 7 known app emotions are present.
  static Map<String, double> _parseSuccess(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      final emotion = data['emotion'] as String? ?? 'Neutral';
      final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;
      final raw = data['all_emotions'] as Map<String, dynamic>? ?? {};

      // Build probability map — only the 7 known FER2013 emotions
      final probabilities = <String, double>{};
      for (final label in _appEmotions) {
        probabilities[label] = (raw[label] as num?)?.toDouble() ?? 0.0;
      }

      // Renormalize in case of floating-point drift
      final total = probabilities.values.fold(0.0, (a, b) => a + b);
      if (total > 0) {
        for (final key in probabilities.keys.toList()) {
          probabilities[key] = probabilities[key]! / total;
        }
      }

      // Apply uncertainty threshold
      if (confidence < AppConfig.uncertaintyThreshold) {
        return {'Uncertain': 1.0, ...probabilities};
      }

      return probabilities;
    } catch (e) {
      print('🌐 DeepFace: parseSuccess error: $e');
      return {'Error': 1.0};
    }
  }

}
