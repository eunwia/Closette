import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;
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
    Directory? outputDirectory,
  }) async {
    final imagesDir = outputDirectory ?? await getImagesDirectory();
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

  /// Attempts foreground segmentation via ML Kit (Android), and falls back to
  /// an on-device border-seeded flood-fill cutout so background removal works
  /// offline on all devices & emulators.
  static Future<String?> _tryRemoveBackground({
    required String inputJpegPath,
    required img.Image baseImage,
    required String outputPngPath,
  }) async {
    // 1. Try ML Kit Subject Segmentation on Android first.
    if (!kIsWeb && Platform.isAndroid) {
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
        if (foregroundBytes != null && foregroundBytes.isNotEmpty) {
          final fgDecoded = img.decodeImage(foregroundBytes);
          if (fgDecoded != null) {
            final pngBytes = img.encodePng(fgDecoded);
            await File(outputPngPath).writeAsBytes(pngBytes, flush: true);
            return outputPngPath;
          }
        }
      } catch (e) {
        debugPrint('ML Kit segmentation fallback: $e');
      } finally {
        await segmenter?.close();
      }
    }

    // 2. Pure-Dart offline fallback: border-seeded flood-fill cutout.
    try {
      final pngBytes = await compute(_removeBackgroundFloodFill, baseImage);
      if (pngBytes == null) return null;
      await File(outputPngPath).writeAsBytes(pngBytes, flush: true);
      return outputPngPath;
    } catch (e) {
      debugPrint('Flood-fill background removal fallback failed: $e');
      return null;
    }
  }

  /// Border-seeded BFS flood-fill that removes uniform/near-uniform backgrounds
  /// while preserving interior garment details of similar colors.
  static Uint8List? _removeBackgroundFloodFill(img.Image source) {
    final w = source.width;
    final h = source.height;
    if (w < 8 || h < 8) return null;

    // Sample edge pixels to estimate the dominant background color.
    final edgeR = <int>[];
    final edgeG = <int>[];
    final edgeB = <int>[];
    final stepX = math.max(1, w ~/ 40);
    final stepY = math.max(1, h ~/ 40);

    for (var x = 0; x < w; x += stepX) {
      final top = source.getPixel(x, 0);
      edgeR.add(top.r.toInt());
      edgeG.add(top.g.toInt());
      edgeB.add(top.b.toInt());
      final bottom = source.getPixel(x, h - 1);
      edgeR.add(bottom.r.toInt());
      edgeG.add(bottom.g.toInt());
      edgeB.add(bottom.b.toInt());
    }
    for (var y = 0; y < h; y += stepY) {
      final left = source.getPixel(0, y);
      edgeR.add(left.r.toInt());
      edgeG.add(left.g.toInt());
      edgeB.add(left.b.toInt());
      final right = source.getPixel(w - 1, y);
      edgeR.add(right.r.toInt());
      edgeG.add(right.g.toInt());
      edgeB.add(right.b.toInt());
    }

    edgeR.sort();
    edgeG.sort();
    edgeB.sort();
    final mid = edgeR.length ~/ 2;
    final bgR = edgeR[mid];
    final bgG = edgeG[mid];
    final bgB = edgeB[mid];

    const hardThreshold = 38.0;
    const softThreshold = 58.0;

    double colorDist(int r, int g, int b) {
      final dr = (r - bgR).toDouble();
      final dg = (g - bgG).toDouble();
      final db = (b - bgB).toDouble();
      return math.sqrt(dr * dr * 0.30 + dg * dg * 0.59 + db * db * 0.11) * 1.73;
    }

    final total = w * h;
    final visited = Uint8List(total);
    final isBg = Uint8List(total);
    final queue = ListQueue<int>();

    void trySeed(int x, int y) {
      final idx = y * w + x;
      if (visited[idx] != 0) return;
      final px = source.getPixel(x, y);
      if (colorDist(px.r.toInt(), px.g.toInt(), px.b.toInt()) <= softThreshold) {
        visited[idx] = 1;
        queue.add(idx);
      }
    }

    for (var x = 0; x < w; x++) {
      trySeed(x, 0);
      trySeed(x, h - 1);
    }
    for (var y = 0; y < h; y++) {
      trySeed(0, y);
      trySeed(w - 1, y);
    }

    var removedCount = 0;
    while (queue.isNotEmpty) {
      final idx = queue.removeFirst();
      isBg[idx] = 1;
      removedCount++;

      final x = idx % w;
      final y = idx ~/ w;

      if (x > 0) _visitNeighbor(x - 1, y, w, source, visited, queue, colorDist, softThreshold);
      if (x + 1 < w) _visitNeighbor(x + 1, y, w, source, visited, queue, colorDist, softThreshold);
      if (y > 0) _visitNeighbor(x, y - 1, w, source, visited, queue, colorDist, softThreshold);
      if (y + 1 < h) _visitNeighbor(x, y + 1, w, source, visited, queue, colorDist, softThreshold);
    }

    // Safety guard: if almost nothing or almost everything was marked background,
    // skip cutout to avoid ruining the photo.
    final ratio = removedCount / total;
    if (ratio < 0.03 || ratio > 0.94) {
      return null;
    }

    final out = img.Image(width: w, height: h, numChannels: 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final idx = y * w + x;
        final px = source.getPixel(x, y);
        final r = px.r.toInt();
        final g = px.g.toInt();
        final b = px.b.toInt();

        if (isBg[idx] == 1) {
          final d = colorDist(r, g, b);
          if (d <= hardThreshold) {
            out.setPixelRgba(x, y, r, g, b, 0);
          } else {
            final t = ((d - hardThreshold) / (softThreshold - hardThreshold))
                .clamp(0.0, 1.0);
            out.setPixelRgba(x, y, r, g, b, (t * 255).round());
          }
        } else {
          out.setPixelRgba(x, y, r, g, b, 255);
        }
      }
    }

    return Uint8List.fromList(img.encodePng(out));
  }

  static void _visitNeighbor(
    int x,
    int y,
    int w,
    img.Image source,
    Uint8List visited,
    ListQueue<int> queue,
    double Function(int, int, int) colorDist,
    double threshold,
  ) {
    final idx = y * w + x;
    if (visited[idx] != 0) return;
    visited[idx] = 1;
    final px = source.getPixel(x, y);
    if (colorDist(px.r.toInt(), px.g.toInt(), px.b.toInt()) <= threshold) {
      queue.add(idx);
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
