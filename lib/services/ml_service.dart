import 'dart:io';
import 'dart:typed_data';
import 'dart:isolate';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../shared/emotions.dart';

// ─── Isolate message ─────────────────────────────────────────────────────────

class _InferenceRequest {
  final SendPort replyPort;
  final String   imagePath;
  final String   modelPath;
  _InferenceRequest(this.replyPort, this.imagePath, this.modelPath);
}

// ─── Background isolate function (top-level, required for Isolate.spawn) ─────
//
// Model: fer2013_mini_XCEPTION.102-0.66.hdf5
// Input shape confirmed: (None, 64, 64, 1)  — grayscale
// Preprocessing: (pixel / 255.0 - 0.5) * 2.0  (from face_classification source)
// Labels: Angry, Disgust, Fear, Happy, Neutral, Sad, Surprise

void _inferenceIsolate(dynamic message) {
  final req = message as _InferenceRequest;
  try {
    // ── 1. Decode image ───────────────────────────────────────────────────
    final bytes   = File(req.imagePath).readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      req.replyPort.send({'error': 'Failed to decode image'});
      return;
    }

    // ── 2. Grayscale → resize 64×64 ───────────────────────────────────────
    final gray    = img.grayscale(decoded);
    final resized = img.copyResize(
      gray,
      width:  64,
      height: 64,
      interpolation: img.Interpolation.average,
    );

    // ── 3. Normalize: (pixel/255 - 0.5) × 2  →  Float32 [1×64×64×1] ─────
    final input = Float32List(64 * 64);
    int idx = 0;
    for (int y = 0; y < 64; y++) {
      for (int x = 0; x < 64; x++) {
        final pxVal = resized.getPixel(x, y).r; // grayscale: r == g == b
        input[idx++] = ((pxVal / 255.0) - 0.5) * 2.0;
      }
    }

    // ── 4. Build [1][64][64][1] nested list for Interpreter.run() ─────────
    final List<List<List<List<double>>>> inputTensor =
        List.generate(1, (_) =>
          List.generate(64, (y) =>
            List.generate(64, (x) =>
              [input[y * 64 + x]]
            )
          )
        );

    // ── 5. TFLite inference ───────────────────────────────────────────────
    final interp = Interpreter.fromFile(File(req.modelPath));
    interp.allocateTensors();

    final List<List<double>> outputTensor = [List<double>.filled(7, 0.0)];
    interp.run(inputTensor, outputTensor);
    interp.close();

    // ── 6. Build result map ───────────────────────────────────────────────
    // Must match FER2013 training label order in face_classification project
    const labels = ['Angry', 'Disgust', 'Fear', 'Happy', 'Neutral', 'Sad', 'Surprise'];
    final result = <String, double>{};
    for (int i = 0; i < labels.length; i++) {
      result[labels[i]] = outputTensor[0][i].clamp(0.0, 1.0);
    }

    req.replyPort.send(result);
  } catch (e) {
    req.replyPort.send({'error': e.toString()});
  }
}

// ─── MLService ───────────────────────────────────────────────────────────────

/// On-device emotion detection using mini-XCEPTION (FER2013).
/// Input: 64×64 grayscale. Output: 7-class softmax.
/// Runs inference in a background isolate — UI thread is never blocked.
/// Public API: [initialize], [predictFace], [predictVoice], [dispose].
class MLService {
  static String? _modelPath;
  static bool    _isInitialized = false;

  // ── Stability smoother state ─────────────────────────────────────────────
  static final List<Map<String, double>> _history = [];
  static const int _historySize = 3;
  static String? _lastEmotion;
  static double  _lastConfidence = 0.0;

  static const List<String> _ferLabels = [
    'Angry', 'Disgust', 'Fear', 'Happy', 'Neutral', 'Sad', 'Surprise',
  ];

  // ── Initialize ──────────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_isInitialized && _modelPath != null) return;

    try {
      final data = await rootBundle.load('assets/models/emotion_model.tflite');
      final dir  = await getTemporaryDirectory();
      final file = File('${dir.path}/emotion_model.tflite');
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
      _modelPath     = file.path;
      _isInitialized = true;
      print('✅ emotion_model.tflite loaded (${data.lengthInBytes ~/ 1024} KB)');
    } catch (e) {
      print('❌ Cannot load emotion_model.tflite: $e');
      print('   Run: python scripts/convert_hdf5_to_tflite.py');
      _isInitialized = false;
    }
  }

  // ── Public API ──────────────────────────────────────────────────────────

  /// Returns Map<String, double> of emotion → probability (0–1).
  /// Key 'Uncertain' is present when confidence < 50%.
  Future<Map<String, double>> predictFace(String imagePath) async {
    if (!_isInitialized || _modelPath == null) {
      return Emotions.mockProbs(seed: Emotions.seedFromString(imagePath));
    }
    try {
      final raw = await _runInIsolate(imagePath);
      return _applySmoothing(raw);
    } catch (e) {
      print('❌ predictFace error: $e');
      return Emotions.mockProbs(seed: Emotions.seedFromString(imagePath));
    }
  }

  Future<Map<String, double>> predictVoice(String audioPath) async =>
      Emotions.mockProbs(seed: Emotions.seedFromString(audioPath));

  void dispose() {
    _isInitialized  = false;
    _modelPath      = null;
    _history.clear();
    _lastEmotion    = null;
    _lastConfidence = 0.0;
  }

  // ── Background isolate runner ────────────────────────────────────────────

  Future<Map<String, double>> _runInIsolate(String imagePath) async {
    final port = ReceivePort();
    await Isolate.spawn(
      _inferenceIsolate,
      _InferenceRequest(port.sendPort, imagePath, _modelPath!),
    );
    final response = await port.first;
    if (response is Map<String, double>) return response;
    throw Exception((response as Map)['error'] ?? 'Isolate error');
  }

  // ── Stability Smoother ───────────────────────────────────────────────────
  //
  // Rule 1: confidence < 50%  → return Uncertain
  // Rule 2: different emotion, delta < 15% → keep previous label
  // Rule 3: accept update only if same emotion 2× or confidence gain ≥ 15%

  Map<String, double> _applySmoothing(Map<String, double> raw) {
    final probs = <String, double>{};
    for (final l in _ferLabels) probs[l] = raw[l] ?? 0.0;

    final dominant   = _argMax(probs);
    final confidence = probs[dominant] ?? 0.0;

    print('🔍 $dominant: ${(confidence * 100).toStringAsFixed(1)}%');

    // Rule 1 — low confidence
    if (confidence < 0.50) {
      print('⚠️ Low confidence → Uncertain');
      return Map<String, double>.from(probs)..['Uncertain'] = confidence;
    }

    // Rolling history
    _history.add(Map.from(probs));
    if (_history.length > _historySize) _history.removeAt(0);

    String finalEmotion    = dominant;
    double finalConfidence = confidence;

    if (_lastEmotion != null) {
      final delta = (confidence - _lastConfidence).abs();
      if (dominant != _lastEmotion && delta < 0.15) {
        // Rule 2 — small delta, different label: keep previous
        print('🔒 Keeping "$_lastEmotion" (delta ${(delta*100).toStringAsFixed(1)}%)');
        finalEmotion    = _lastEmotion!;
        finalConfidence = _lastConfidence;
      } else {
        // Rule 3 — accept only if 2× consecutive or significant gain
        final significantGain = (confidence - _lastConfidence) >= 0.15;
        if (!_consecutiveTwice(dominant) && !significantGain) {
          print('🔒 Rule 3: waiting for confirmation, keeping "$_lastEmotion"');
          finalEmotion    = _lastEmotion!;
          finalConfidence = _lastConfidence;
        }
      }
    }

    _lastEmotion    = finalEmotion;
    _lastConfidence = finalConfidence;
    print('✅ Stable: $finalEmotion ${(finalConfidence * 100).toStringAsFixed(1)}%');

    // Return raw distribution (for bar graph) — stable label tracked separately
    // detect_page reads Emotions.argMax(result) or 'Uncertain' key
    // Since smoother may differ from argMax, embed the stable answer:
    final out = Map<String, double>.from(probs);
    // Boost the stable emotion entry so argMax returns the correct stable label
    if (finalEmotion != dominant) {
      final dominantVal = probs[dominant] ?? 0.0;
      final stableVal   = probs[finalEmotion] ?? 0.0;
      if (dominantVal > stableVal) {
        out[finalEmotion] = dominantVal + 0.001; // nudge stable above raw dominant
        out[dominant]     = stableVal;
      }
    }
    return out;
  }

  bool _consecutiveTwice(String emotion) {
    if (_history.length < 2) return false;
    return _argMax(_history[_history.length - 1]) == emotion &&
           _argMax(_history[_history.length - 2]) == emotion;
  }

  String _argMax(Map<String, double> m) {
    String best  = m.keys.first;
    double bestV = -1;
    m.forEach((k, v) { if (v > bestV && k != 'Uncertain') { best = k; bestV = v; } });
    return best;
  }
}
