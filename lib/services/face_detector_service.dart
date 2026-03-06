import 'dart:io';
import 'dart:typed_data';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Detects the largest face in an image and returns a cropped file path.
/// Falls back to the original path if no face is found.
class FaceDetectorService {
  static final FaceDetector _detector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: false,
      enableLandmarks: false,
      enableClassification: false,
      minFaceSize: 0.1,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  /// Returns cropped face image path, or null if no face detected.
  /// Caller should fall back to original image path on null.
  static Future<String?> cropLargestFace(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final faces = await _detector.processImage(inputImage);

      if (faces.isEmpty) {
        print('⚠️ FaceDetector: No face found in image');
        return null;
      }

      // Select the largest face by bounding-box area
      final largest = faces.reduce((a, b) {
        final aArea = a.boundingBox.width * a.boundingBox.height;
        final bArea = b.boundingBox.width * b.boundingBox.height;
        return aArea >= bArea ? a : b;
      });

      final box = largest.boundingBox;

      // Load and crop with the image package
      final bytes = await File(imagePath).readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;

      // Add 20% padding around the face box for better context
      final padX = (box.width * 0.2).toInt();
      final padY = (box.height * 0.2).toInt();

      final left   = (box.left   - padX).clamp(0, image.width  - 1).toInt();
      final top    = (box.top    - padY).clamp(0, image.height - 1).toInt();
      final width  = (box.width  + padX * 2).clamp(1, image.width  - left).toInt();
      final height = (box.height + padY * 2).clamp(1, image.height - top).toInt();

      final cropped = img.copyCrop(
        image,
        x: left,
        y: top,
        width: width,
        height: height,
      );

      // Save to temp file
      final tmpDir  = await getTemporaryDirectory();
      final tmpPath = '${tmpDir.path}/face_crop_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(tmpPath).writeAsBytes(img.encodeJpg(cropped, quality: 90));

      print('✅ FaceDetector: Cropped face → $tmpPath (${width}x$height)');
      return tmpPath;
    } catch (e) {
      print('❌ FaceDetectorService error: $e');
      return null;
    }
  }

  /// Call when the app is being disposed.
  static Future<void> dispose() async {
    await _detector.close();
  }
}
