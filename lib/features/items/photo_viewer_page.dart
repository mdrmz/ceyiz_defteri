import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/confirm_dialog.dart';
import '../../data/models/item_photo.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';
import 'photo_image.dart';

/// Full screen, zoomable view of an item's photos.
class PhotoViewerPage extends ConsumerStatefulWidget {
  const PhotoViewerPage({
    super.key,
    required this.itemId,
    this.initialIndex = 0,
  });

  final String itemId;
  final int initialIndex;

  @override
  ConsumerState<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends ConsumerState<PhotoViewerPage> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _delete(List<ItemPhoto> photos) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(photoRepositoryProvider);
    final photo = photos[_index.clamp(0, photos.length - 1)];
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: l10n.photoDeleteTitle,
      message: l10n.photoDeleteMessage,
    );
    if (!confirmed || !mounted) return;
    // Leave the viewer first when this is the last photo, so it never shows
    // an empty page.
    if (photos.length == 1) context.pop();
    await repository.deletePhoto(photo.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.photoDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos =
        ref.watch(itemPhotosProvider(widget.itemId)).value ?? const [];
    final count = photos.length;
    final index = count == 0 ? 0 : _index.clamp(0, count - 1);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: count == 0
            ? null
            : Text(l10n.photoViewerTitle(index + 1, count)),
        actions: [
          if (count > 0)
            IconButton(
              tooltip: l10n.actionDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(photos),
            ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: count,
        onPageChanged: (value) => setState(() => _index = value),
        itemBuilder: (context, i) => InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: PhotoImage(
              key: ValueKey('photo-viewer-${photos[i].id}'),
              photo: photos[i],
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
