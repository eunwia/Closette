import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:closette/core/utils/image_helper.dart';

void main() {
  test('processAndSaveImage removes uniform background to transparent PNG',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('closette_bg_test_');
    try {
      // Create a 100x100 white background with a 40x40 blue garment square in center.
      final synthetic = img.Image(width: 100, height: 100);
      img.fill(synthetic, color: img.ColorRgb8(245, 245, 245));
      img.fillRect(
        synthetic,
        x1: 30,
        y1: 30,
        x2: 70,
        y2: 70,
        color: img.ColorRgb8(47, 91, 234),
      );

      final sourceFile = File('${tempDir.path}/source.jpg');
      await sourceFile.writeAsBytes(img.encodeJpg(synthetic, quality: 95));

      final outputPath = await ImageHelper.processAndSaveImage(
        sourcePath: sourceFile.path,
        removeBackground: true,
        outputDirectory: tempDir,
      );

      expect(outputPath.endsWith('.png'), isTrue);
      final outBytes = await File(outputPath).readAsBytes();
      final decoded = img.decodePng(outBytes);
      expect(decoded, isNotNull);

      // Corner pixel should be transparent, center pixel should remain opaque.
      expect(decoded!.getPixel(2, 2).a, equals(0));
      expect(decoded.getPixel(50, 50).a, equals(255));
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}
