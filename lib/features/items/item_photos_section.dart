import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../data/models/item_photo.dart';
import '../../data/photos/photo_picker.dart';
import '../../data/repository/photo_repository.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';
import 'photo_image.dart';

const _thumbnailSize = 88.0;

/// A row of an item's photo thumbnails with a tile to add more.
class ItemPhotosSection extends ConsumerWidget {
  const ItemPhotosSection({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final photos = ref.watch(itemPhotosProvider(itemId)).value ?? const [];
    final canAdd = photos.length < PhotoRepository.maxPhotosPerItem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            l10n.itemPhotosTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        SizedBox(
          height: _thumbnailSize,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final (index, photo) in photos.indexed)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _Thumbnail(
                    photo: photo,
                    onTap: () => context.push(
                      AppRoutes.itemPhotos(itemId, index: index),
                    ),
                  ),
                ),
              if (canAdd)
                _AddTile(onTap: () => addItemPhoto(context, ref, itemId)),
            ],
          ),
        ),
        if (photos.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l10n.photosEmpty,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Asks for camera or gallery, then adds the chosen photo to the item.
Future<void> addItemPhoto(
  BuildContext context,
  WidgetRef ref,
  String itemId,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final picker = ref.read(photoPickerProvider);
  final repository = ref.read(photoRepositoryProvider);

  final source = await showModalBottomSheet<PhotoSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.photoFromCamera),
            onTap: () => Navigator.of(context).pop(PhotoSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoFromGallery),
            onTap: () => Navigator.of(context).pop(PhotoSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return;

  try {
    final path = await picker.pick(source);
    if (path == null) return;
    await repository.addPhoto(itemId, path);
  } on PhotoLimitReachedException {
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.photoLimitReached(PhotoRepository.maxPhotosPerItem)),
      ),
    );
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.photoAddFailed)));
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.photo, required this.onTap});

  final ItemPhoto photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pixels = (_thumbnailSize * MediaQuery.devicePixelRatioOf(context))
        .round();
    return Semantics(
      button: true,
      label: l10n.photoOpen,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox.square(
          dimension: _thumbnailSize,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PhotoImage(photo: photo, cacheWidth: pixels),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: ValueKey('item-photo-${photo.id}'),
                  onTap: onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: _thumbnailSize,
      child: OutlinedButton(
        key: const ValueKey('item-photo-add'),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: colors.primary),
            const SizedBox(height: 4),
            Text(
              l10n.photoAdd,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
