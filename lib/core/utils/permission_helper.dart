import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants.dart';
import '../theme.dart';

/// Requests camera and photo library permissions with friendly explanations.
class PermissionHelper {
  PermissionHelper._();

  static Future<bool> ensureMediaPermission(
    BuildContext context,
    ImageSource source,
  ) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return true;
    }

    final permission = source == ImageSource.camera
        ? Permission.camera
        : Permission.photos;

    final status = await permission.status;
    if (status.isGranted || status.isLimited) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      if (!context.mounted) return false;
      await _showOpenSettingsDialog(context, source);
      return false;
    }

    if (!context.mounted) return false;
    final shouldAsk = await _showRationaleDialog(context, source);
    if (!shouldAsk) return false;

    final result = await permission.request();
    if (result.isGranted || result.isLimited) {
      return true;
    }

    // On Android 12 and below, Permission.photos maps to storage if needed.
    if (source == ImageSource.gallery && Platform.isAndroid) {
      final storageStatus = await Permission.storage.request();
      if (storageStatus.isGranted) return true;
    }

    if (result.isPermanentlyDenied && context.mounted) {
      await _showOpenSettingsDialog(context, source);
    }
    return false;
  }

  static Future<bool> _showRationaleDialog(
    BuildContext context,
    ImageSource source,
  ) async {
    final isCamera = source == ImageSource.camera;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isCamera ? Icons.camera_alt_rounded : Icons.photo_library_rounded,
              color: ctx.closetteColors.deepBlue,
            ),
            const SizedBox(width: ClosetteSpacing.sm),
            Expanded(
              child: Text(
                isCamera ? 'Camera Access' : 'Photo Library Access',
              ),
            ),
          ],
        ),
        content: Text(
          isCamera
              ? 'Closette needs your camera so you can snap photos of your tops and bottoms for your digital closet.'
              : 'Closette needs access to your photos so you can pick clothes you already photographed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static Future<void> _showOpenSettingsDialog(
    BuildContext context,
    ImageSource source,
  ) async {
    final isCamera = source == ImageSource.camera;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isCamera ? 'Camera Permission Needed' : 'Photos Permission Needed',
        ),
        content: Text(
          isCamera
              ? 'Camera access is currently disabled. Open Settings to allow Closette to take photos of your clothes.'
              : 'Photo library access is currently disabled. Open Settings to let Closette import your clothing photos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
