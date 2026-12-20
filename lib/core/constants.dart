import 'package:material_ui/material_ui.dart';

/// Consistent spacing scale (4 / 8 / 12 / 16 / 24 / 32).
abstract final class ClosetteSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Consistent corner radii (20-28px for cards/containers).
abstract final class ClosetteRadii {
  static const double sm = 12;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 28;
  static const double pill = 999;
}

/// Clothing categories.
enum ClothingCategory {
  top('top', 'Top'),
  bottom('bottom', 'Bottom');

  const ClothingCategory(this.id, this.label);
  final String id;
  final String label;

  static ClothingCategory fromId(String id) {
    return ClothingCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => ClothingCategory.top,
    );
  }
}

/// Default subtypes per category.
abstract final class ClosetteSubtypes {
  static const List<String> tops = [
    'T-Shirt',
    'Blouse',
    'Hoodie',
    'Sweater',
    'Cardigan',
    'Tank Top',
    'Shirt',
    'Jacket',
  ];

  static const List<String> bottoms = [
    'Jeans',
    'Skirt',
    'Shorts',
    'Trousers',
    'Leggings',
    'Cargo Pants',
    'Sweatpants',
  ];

  static List<String> forCategory(ClothingCategory category) =>
      category == ClothingCategory.top ? tops : bottoms;
}

/// Style tags for clothing items.
abstract final class ClosetteStyles {
  static const List<String> all = [
    'Casual',
    'Formal',
    'Cozy',
    'Sporty',
    'Chic',
    'Vintage',
  ];
}

/// Occasion tags for saved outfits.
abstract final class ClosetteOccasions {
  static const List<String> all = [
    'Everyday',
    'Coffee Run',
    'Work',
    'Date Night',
    'Weekend',
    'Party',
    'Travel',
  ];
}

/// Named color tag with a swatch color for UI chips.
class ClosetteColorTag {
  const ClosetteColorTag({required this.name, required this.swatch});
  final String name;
  final Color swatch;
}

abstract final class ClosetteColorTags {
  static const List<ClosetteColorTag> all = [
    ClosetteColorTag(name: 'Cream', swatch: Color(0xFFFBF4E4)),
    ClosetteColorTag(name: 'White', swatch: Color(0xFFFFFFFF)),
    ClosetteColorTag(name: 'Black', swatch: Color(0xFF2D2724)),
    ClosetteColorTag(name: 'Soft Brown', swatch: Color(0xFF8D6E63)),
    ClosetteColorTag(name: 'Powder Blue', swatch: Color(0xFFA9C9E6)),
    ClosetteColorTag(name: 'Denim', swatch: Color(0xFF4F759B)),
    ClosetteColorTag(name: 'Cherry Red', swatch: Color(0xFFC23B3B)),
    ClosetteColorTag(name: 'Blush Pink', swatch: Color(0xFFF2B8C6)),
    ClosetteColorTag(name: 'Sage', swatch: Color(0xFFA7C4A0)),
    ClosetteColorTag(name: 'Butter', swatch: Color(0xFFF4D37E)),
    ClosetteColorTag(name: 'Lavender', swatch: Color(0xFFC7B8EA)),
    ClosetteColorTag(name: 'Charcoal', swatch: Color(0xFF5A5A5E)),
  ];

  static Color swatchFor(String name) {
    return all
        .firstWhere(
          (t) => t.name.toLowerCase() == name.toLowerCase(),
          orElse: () => const ClosetteColorTag(
            name: 'Cream',
            swatch: Color(0xFFFBF4E4),
          ),
        )
        .swatch;
  }
}

/// SharedPreferences keys.
abstract final class ClosettePrefsKeys {
  static const String onboardingCompleted = 'onboarding_completed';
  static const String bgRemovalEnabled = 'bg_removal_enabled';
}
