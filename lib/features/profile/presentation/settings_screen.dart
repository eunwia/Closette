import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../core/utils/image_helper.dart';
import '../../../data/providers/database_providers.dart';
import '../../../shared/widgets/closette_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Closet Data?'),
        content: const Text(
          'This removes all clothing items, saved outfits, planned dates, and photos stored in Closette. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(appDatabaseProvider).clearAllData();
      try {
        final dir = await ImageHelper.getImagesDirectory();
        if (await dir.exists()) {
          await for (final entity in dir.list()) {
            if (entity is File) {
              await entity.delete();
            }
          }
        }
      } catch (_) {}

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All closet data cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.closetteColors;
    final bgRemoval = ref.watch(bgRemovalEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(ClosetteSpacing.lg),
        children: [
          ClosetteCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.wb_sunny_outlined,
                    color: colors.deepBlue,
                  ),
                  title: const Text('Theme'),
                  subtitle: const Text('Cozy Café Cream (Light theme only)'),
                ),
                const Divider(),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: bgRemoval,
                  onChanged: (v) => ref
                      .read(bgRemovalEnabledProvider.notifier)
                      .setEnabled(v),
                  activeTrackColor: colors.powderBlue,
                  activeThumbColor: colors.deepBlue,
                  title: const Text('Background Removal (Beta)'),
                  subtitle: const Text(
                    'Default on for new photos; falls back safely if unsupported',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ClosetteSpacing.lg),
          ClosetteCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.delete_forever_rounded,
                color: colors.cherryRed,
              ),
              title: Text(
                'Clear All Data',
                style: TextStyle(
                  color: colors.cherryRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text('Delete all clothes, outfits, and plans'),
              onTap: () => _confirmClearData(context, ref),
            ),
          ),
          const SizedBox(height: ClosetteSpacing.lg),
          ClosetteCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.local_cafe_rounded,
                color: colors.softBrown,
              ),
              title: const Text('About Closette'),
              subtitle: const Text(
                'Closette v1.0.0 — Your cozy pocket closet & outfit studio.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
