import 'package:material_ui/material_ui.dart';

/// Icons a category can use. Categories store the key, so the icon set can
/// change without a database migration.
abstract final class CategoryIcons {
  static const fallback = 'category';

  static const Map<String, IconData> all = {
    'category': Icons.category,
    'kitchen': Icons.kitchen,
    'bed': Icons.bed,
    'bathtub': Icons.bathtub,
    'weekend': Icons.weekend,
    'tv': Icons.tv,
    'checkroom': Icons.checkroom,
    'dining': Icons.dining,
    'coffee': Icons.coffee,
    'blender': Icons.blender,
    'local_laundry_service': Icons.local_laundry_service,
    'cleaning_services': Icons.cleaning_services,
    'light': Icons.light,
    'chair': Icons.chair,
    'diamond': Icons.diamond,
    'spa': Icons.spa,
  };

  static IconData resolve(String key) => all[key] ?? all[fallback]!;
}
