import 'dart:math';

class Emotions {
  // FER2013 label order — MUST match face_classification mini-XCEPTION training order
  static const List<String> labels = [
    'Angry', 'Disgust', 'Fear', 'Happy', 'Neutral', 'Sad', 'Surprise', 'Uncertain'
  ];

  // Core 7 FER2013 labels (without Uncertain)
  static const List<String> ferLabels = [
    'Angry', 'Disgust', 'Fear', 'Happy', 'Neutral', 'Sad', 'Surprise',
  ];

  static const Map<String, String> emoji = {
    'Angry':     '😠',
    'Disgust':   '🤢',
    'Fear':      '😨',
    'Happy':     '😊',
    'Neutral':   '😐',
    'Sad':       '😢',
    'Surprise':  '😲',
    'Uncertain': '🤔',
  };

  static int seedFromString(String s) {
    int h = 0;
    for (final code in s.codeUnits) {
      h = 0x1fffffff & (h + code);
      h = 0x1fffffff & (h + ((0x0007ffff & h) << 10));
      h ^= (h >> 6);
    }
    h = 0x1fffffff & (h + ((0x03ffffff & h) << 3));
    h ^= (h >> 11);
    h = 0x1fffffff & (h + ((0x00003fff & h) << 15));
    return h & 0x7fffffff;
  }

  static Map<String, double> mockProbs({int? seed}) {
    final rand    = Random(seed);
    final weights = [0.5, 0.4, 0.4, 2.5, 2.0, 0.6, 1.2];  // aligned to ferLabels
    final values  = List<double>.generate(
        ferLabels.length, (i) => rand.nextDouble() * weights[i]);
    final sum = values.fold<double>(0, (a, b) => a + b);
    final probs = <String, double>{};
    for (int i = 0; i < ferLabels.length; i++) {
      probs[ferLabels[i]] = values[i] / (sum == 0 ? 1 : sum);
    }
    return probs;
  }

  static Map<String, double> oneHot(String label) =>
      {for (final l in labels) l: l == label ? 1.0 : 0.0};

  // argMax over FER core labels only (ignores Uncertain)
  static String argMax(Map<String, double> probs) {
    String best  = ferLabels.first;
    double bestV = -1;
    for (final l in ferLabels) {
      final v = probs[l] ?? 0.0;
      if (v > bestV) { best = l; bestV = v; }
    }
    return best;
  }

  // Second highest emotion label (skips the top one)
  static String argSecondMax(Map<String, double> probs) {
    String first  = ferLabels.first;
    String second = ferLabels.first;
    double firstV = -1, secondV = -1;
    for (final l in ferLabels) {
      final v = probs[l] ?? 0.0;
      if (v > firstV) {
        second = first; secondV = firstV;
        first = l;      firstV  = v;
      } else if (v > secondV) {
        second = l; secondV = v;
      }
    }
    return second;
  }

  static Map<String, double> combineWeighted(
      Map<String, double>? a, Map<String, double>? b,
      {double wA = 0.6, double wB = 0.4}) {
    final result = <String, double>{for (final l in ferLabels) l: 0.0};
    if (a != null) { for (final l in ferLabels) result[l] = result[l]! + wA * (a[l] ?? 0.0); }
    if (b != null) { for (final l in ferLabels) result[l] = result[l]! + wB * (b[l] ?? 0.0); }
    final sum = result.values.fold<double>(0, (s, v) => s + v);
    if (sum > 0) { for (final l in ferLabels) result[l] = result[l]! / sum; }
    return result;
  }

  static String getEmoji(String emotion) => emoji[emotion] ?? '🤔';
}
