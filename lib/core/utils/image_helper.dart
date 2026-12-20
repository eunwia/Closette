import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_subject_segmentation/google_mlkit_subject_segmentation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Handles image compression, resizing, optional cropping, optional
/// background removal, and persistence in the app documents directory.
class ImageHelper {
  ImageHelper._();

  static const int maxDimension = 1080;
  static const int jpegQuality = 84;
  static const _uuid = Uuid();

  /// Returns the dedicated directory for Closette garment photos.
  static Future<Directory> getImagesDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(docsDir.path, 'closette_images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  /// Processes a picked image:
  /// 1. Decodes & bakes EXIF orientation
  /// 2. Optionally crops to [cropRectNormalized] (values in 0..1)
  /// 3. Resizes to max [maxDimension]px on the longest side
  /// 4. Optionally removes background with ML Kit Subject Segmentation
  ///    (falls back gracefully to the compressed image if unavailable/fails)
  /// 5. Saves to app documents directory and returns the saved file path.
  static Future<String> processAndSaveImage({
    required String sourcePath,
    Rect? cropRectNormalized,
    bool removeBackground = false,
  }) async {
    final imagesDir = await getImagesDirectory();
    final rawBytes = await File(sourcePath).readAsBytes();

    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const FormatException('Could not decode the selected image.');
    }

    var working = img.bakeOrientation(decoded);

    if (cropRectNormalized != null) {
      final left = (cropRectNormalized.left * working.width)
          .round()
          .clamp(0, working.width - 1);
      final top = (cropRectNormalized.top * working.height)
          .round()
          .clamp(0, working.height - 1);
      final width = (cropRectNormalized.width * working.width)
          .round()
          .clamp(1, working.width - left);
      final height = (cropRectNormalized.height * working.height)
          .round()
          .clamp(1, working.height - top);
      working = img.copyCrop(
        working,
        x: left,
        y: top,
        width: width,
        height: height,
      );
    }

    if (working.width > maxDimension || working.height > maxDimension) {
      if (working.width >= working.height) {
        working = img.copyResize(working, width: maxDimension);
      } else {
        working = img.copyResize(working, height: maxDimension);
      }
    }

    // Save compressed JPEG first (also serves as ML Kit input & fallback).
    final tempId = _uuid.v4();
    final jpegPath = p.join(imagesDir.path, '$tempId.jpg');
    final jpegBytes = img.encodeJpg(working, quality: jpegQuality);
    await File(jpegPath).writeAsBytes(jpegBytes, flush: true);

    if (!removeBackground) {
      return jpegPath;
    }

    final cutoutPath = await _tryRemoveBackground(
      inputJpegPath: jpegPath,
      baseImage: working,
      outputPngPath: p.join(imagesDir.path, '$tempId.png'),
    );

    if (cutoutPath != null) {
      // Remove intermediate JPEG when cutout succeeded.
      await deleteImageFile(jpegPath);
      return cutoutPath;
    }

    return jpegPath;
  }

  /// Attempts foreground segmentation via ML Kit. Returns null on any error or
  /// unsupported platform so the caller falls back to the normal JPEG.
  static Future<String?> _tryRemoveBackground({
    required String inputJpegPath,
    required img.Image baseImage,
    required String outputPngPath,
  }) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return null;
    }

    SubjectSegmenter? segmenter;
    try {
      final options = SubjectSegmenterOptions(
        enableForegroundBitmap: true,
        enableForegroundConfidenceMask: false,
        enableMultipleSubjects: SubjectResultOptions(
          enableConfidenceMask: false,
          enableSubjectBitmap: false,
        ),
      );
      segmenter = SubjectSegmenter(options: options);
      final inputImage = InputImage.fromFilePath(inputJpegPath);
      final result = await segmenter.processImage(inputImage);
      final foregroundBytes = result.foregroundBitmap;
      if (foregroundBytes == null || foregroundBytes.isEmpty) {
        return null;
      }

      final fgDecoded = img.decodeImage(foregroundBytes);
      if (fgDecoded == null) {
        return null;
      }

      final pngBytes = img.encodePng(fgDecoded);
      await File(outputPngPath).writeAsBytes(pngBytes, flush: true);
      return outputPngPath;
    } catch (e) {
      debugPrint('Background removal fallback: $e');
      return null;
    } finally {
      await segmenter?.close();
    }
  }

  /// Safely deletes a stored image file if it exists.
  static Future<void> deleteImageFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Could not delete image file $path: $e');
    }
  }
}

/// Simple normalized crop rectangle (0..1 in each dimension).
class Rect {
  const Rect.fromLTWH(this.left, this.top, this.width, this.height);
  final double left;
  final double top;
  final double width;
  final double height;
}
