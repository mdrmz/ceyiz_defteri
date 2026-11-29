import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../data/models/item_photo.dart';

/// Shows an item photo from its local file, or a placeholder icon when the
/// file is missing.
class PhotoImage extends StatelessWidget {
  const PhotoImage({
    super.key,
    required this.photo,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });

  final ItemPhoto photo;
  final BoxFit fit;

  /// Decoded width in physical pixels, so thumbnails stay small in memory.
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final path = photo.localPath;
    if (path == null) return const _Placeholder();
    return Image.file(
      File(path),
      fit: fit,
      cacheWidth: cacheWidth,
      errorBuilder: (context, error, stackTrace) => const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
