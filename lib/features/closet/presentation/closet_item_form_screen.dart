import 'dart:io';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../core/utils/image_helper.dart' as img_helper;
import '../../../core/utils/permission_helper.dart';
import '../../../data/models/clothing_item_model.dart';
import '../../../data/providers/database_providers.dart';
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';

enum _CropPreset {
  full('Original', null),
  square('Square 1:1', 1.0),
  portrait('Portrait 3:4', 0.75);

  const _CropPreset(this.label, this.aspectRatio);
  final String label;
  final double? aspectRatio;
}

class ClosetItemFormScreen extends ConsumerStatefulWidget {
  const ClosetItemFormScreen({super.key, this.itemId});

  final String? itemId;

  bool get isEditing => itemId != null;

  @override
  ConsumerState<ClosetItemFormScreen> createState() =>
      _ClosetItemFormScreenState();
}

class _ClosetItemFormScreenState extends ConsumerState<ClosetItemFormScreen> {
  final _picker = ImagePicker();
  final _brandController = TextEditingController();
  final _notesController = TextEditingController();

  ClothingItemModel? _existingItem;
  String? _pickedRawPath;
  String? _savedImagePath;
  _CropPreset _cropPreset = _CropPreset.portrait;
  bool _removeBg = false;

  ClothingCategory _category = ClothingCategory.top;
  String _subtype = ClosetteSubtypes.tops.first;
  final Set<String> _selectedColors = {};
  final Set<String> _selectedStyles = {};
  bool _isFavorite = false;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _removeBg = ref.read(bgRemovalEnabledProvider);
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    if (!widget.isEditing) {
      setState(() => _isLoading = false);
      return;
    }

    final item = await ref
        .read(closetRepositoryProvider)
        .getItemById(widget.itemId!);
    if (!mounted) return;

    if (item != null) {
      _existingItem = item;
      _savedImagePath = item.imagePath;
      _category = item.category;
      _subtype = item.subtype;
      _selectedColors.addAll(item.colorTags);
      _selectedStyles.addAll(item.styleTags);
      _brandController.text = item.brand ?? '';
      _notesController.text = item.notes ?? '';
      _isFavorite = item.isFavorite;
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _brandController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final granted =
        await PermissionHelper.ensureMediaPermission(context, source);
    if (!granted || !mounted) return;

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 92,
      );
      if (picked == null || !mounted) return;

      final confirmed = await _showCropConfirmSheet(picked.path);
      if (confirmed == true && mounted) {
        setState(() {
          _pickedRawPath = picked.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load photo: $e')),
      );
    }
  }

  Future<bool?> _showCropConfirmSheet(String rawPath) {
    final colors = context.closetteColors;
    var tempPreset = _cropPreset;
    var tempRemoveBg = _removeBg;

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(ClosetteSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Crop & Confirm Photo',
                    style: ctx.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClosetteSpacing.md),
                  Center(
                    child: Container(
                      height: 240,
                      width: tempPreset.aspectRatio == null
                          ? 220
                          : 240 * tempPreset.aspectRatio!,
                      decoration: BoxDecoration(
                        color: colors.creamBackground,
                        borderRadius: BorderRadius.circular(ClosetteRadii.lg),
                        border:
                            Border.all(color: colors.softBrown, width: 1.5),
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(ClosetteRadii.lg - 2),
                        child: Image.file(
                          File(rawPath),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: ClosetteSpacing.lg),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: ClosetteSpacing.sm,
                    children: _CropPreset.values.map((preset) {
                      final selected = tempPreset == preset;
                      return ChoiceChip(
                        label: Text(preset.label),
                        selected: selected,
                        onSelected: (_) =>
                            setSheetState(() => tempPreset = preset),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: ClosetteSpacing.md),
                  SwitchListTile.adaptive(
                    value: tempRemoveBg,
                    onChanged: (v) => setSheetState(() => tempRemoveBg = v),
                    title: const Text('Remove background (beta)'),
                    subtitle: const Text(
                      'Uses on-device segmentation when supported',
                    ),
                    activeTrackColor: colors.powderBlue,
                    activeThumbColor: colors.deepBlue,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: ClosetteSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Retake'),
                        ),
                      ),
                      const SizedBox(width: ClosetteSpacing.md),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _cropPreset = tempPreset;
                            _removeBg = tempRemoveBg;
                            Navigator.of(ctx).pop(true);
                          },
                          child: const Text('Use Photo'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  img_helper.Rect? _normalizedCropRect(_CropPreset preset) {
    switch (preset) {
      case _CropPreset.full:
        return null;
      case _CropPreset.square:
        return const img_helper.Rect.fromLTWH(0.1, 0.1, 0.8, 0.8);
      case _CropPreset.portrait:
        return const img_helper.Rect.fromLTWH(0.125, 0.05, 0.75, 0.9);
    }
  }

  Future<void> _saveItem() async {
    final activePath = _pickedRawPath ?? _savedImagePath;
    if (activePath == null || activePath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a photo of your item first!'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      var finalPath = _savedImagePath ?? '';
      if (_pickedRawPath != null) {
        finalPath = await img_helper.ImageHelper.processAndSaveImage(
          sourcePath: _pickedRawPath!,
          cropRectNormalized: _normalizedCropRect(_cropPreset),
          removeBackground: _removeBg,
        );
        if (_existingItem != null && _existingItem!.imagePath != finalPath) {
          await img_helper.ImageHelper.deleteImageFile(
            _existingItem!.imagePath,
          );
        }
      }

      final repo = ref.read(closetRepositoryProvider);
      if (widget.isEditing && _existingItem != null) {
        await repo.updateItem(
          _existingItem!.copyWith(
            imagePath: finalPath,
            category: _category,
            subtype: _subtype,
            colorTags: _selectedColors.toList(),
            styleTags: _selectedStyles.toList(),
            brand: _brandController.text,
            clearBrand: _brandController.text.trim().isEmpty,
            notes: _notesController.text,
            clearNotes: _notesController.text.trim().isEmpty,
            isFavorite: _isFavorite,
          ),
        );
      } else {
        await repo.addItem(
          imagePath: finalPath,
          category: _category,
          subtype: _subtype,
          colorTags: _selectedColors.toList(),
          styleTags: _selectedStyles.toList(),
          brand: _brandController.text,
          notes: _notesController.text,
          isFavorite: _isFavorite,
        );
      }

      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save item: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final subtypes = ClosetteSubtypes.forCategory(_category);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Piece' : 'Add to Closet'),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove favorite' : 'Mark favorite',
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _isFavorite ? colors.cherryRed : colors.softBrown,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                ClosetteSpacing.lg,
                ClosetteSpacing.sm,
                ClosetteSpacing.lg,
                ClosetteSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPhotoSection(colors),
                  const SizedBox(height: ClosetteSpacing.xl),
                  Text('Category', style: context.textTheme.titleMedium),
                  const SizedBox(height: ClosetteSpacing.sm),
                  Row(
                    children: ClothingCategory.values.map((cat) {
                      final selected = _category == cat;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: cat == ClothingCategory.top
                                ? ClosetteSpacing.sm
                                : 0,
                          ),
                          child: ChoiceChip(
                            label: Center(child: Text(cat.label)),
                            selected: selected,
                            onSelected: (_) {
                              setState(() {
                                _category = cat;
                                final validSubtypes =
                                    ClosetteSubtypes.forCategory(cat);
                                if (!validSubtypes.contains(_subtype)) {
                                  _subtype = validSubtypes.first;
                                }
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: ClosetteSpacing.lg),
                  Text('Type', style: context.textTheme.titleMedium),
                  const SizedBox(height: ClosetteSpacing.sm),
                  Wrap(
                    spacing: ClosetteSpacing.sm,
                    runSpacing: ClosetteSpacing.xs,
                    children: subtypes.map((s) {
                      return ChoiceChip(
                        label: Text(s),
                        selected: _subtype == s,
                        onSelected: (_) => setState(() => _subtype = s),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: ClosetteSpacing.lg),
                  Text('Colors', style: context.textTheme.titleMedium),
                  const SizedBox(height: ClosetteSpacing.sm),
                  Wrap(
                    spacing: ClosetteSpacing.sm,
                    runSpacing: ClosetteSpacing.xs,
                    children: ClosetteColorTags.all.map((tag) {
                      final selected = _selectedColors.contains(tag.name);
                      return FilterChip(
                        avatar: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: tag.swatch,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.softBrown,
                              width: 1,
                            ),
                          ),
                        ),
                        label: Text(tag.name),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedColors.add(tag.name);
                            } else {
                              _selectedColors.remove(tag.name);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: ClosetteSpacing.lg),
                  Text('Style Vibes', style: context.textTheme.titleMedium),
                  const SizedBox(height: ClosetteSpacing.sm),
                  Wrap(
                    spacing: ClosetteSpacing.sm,
                    runSpacing: ClosetteSpacing.xs,
                    children: ClosetteStyles.all.map((style) {
                      final selected = _selectedStyles.contains(style);
                      return FilterChip(
                        label: Text(style),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedStyles.add(style);
                            } else {
                              _selectedStyles.remove(style);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: ClosetteSpacing.lg),
                  TextField(
                    controller: _brandController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Brand (optional)',
                      hintText: 'e.g. Uniqlo, Vintage, Handmade',
                    ),
                  ),
                  const SizedBox(height: ClosetteSpacing.md),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'e.g. Soft knit, pairs nicely with denim',
                    ),
                  ),
                  const SizedBox(height: ClosetteSpacing.xl),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveItem,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      _isSaving
                          ? 'Saving...'
                          : (widget.isEditing
                              ? 'Save Changes'
                              : 'Add to Closet'),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 240.ms),
            ),
    );
  }

  Widget _buildPhotoSection(ClosetteColors colors) {
    final previewPath = _pickedRawPath ?? _savedImagePath;
    return ClosetteCard(
      padding: const EdgeInsets.all(ClosetteSpacing.md),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: previewPath != null && previewPath.isNotEmpty
                ? ClosetteImage(
                    imagePath: previewPath,
                    borderRadius: ClosetteRadii.md,
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: colors.butterTint.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(ClosetteRadii.md),
                      border: Border.all(
                        color: colors.softBrown.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo_rounded,
                          size: 42,
                          color: colors.deepBlue,
                        ),
                        const SizedBox(height: ClosetteSpacing.sm),
                        Text(
                          'Snap or pick a clothing photo',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.softBrownMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: ClosetteSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: ClosetteSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
