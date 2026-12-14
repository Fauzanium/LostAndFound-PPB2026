import 'package:flutter/material.dart';

class ItemImageHeader extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String location;

  const ItemImageHeader({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.location,
  });

  void _openZoomDialog(BuildContext context, String url) {
    final theme = Theme.of(context);
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton.filled(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close),
                tooltip: 'Tutup pratinjau foto',
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: theme.colorScheme.surface,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.network(url, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: theme.textTheme.titleSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(location, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: hasImage
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _EmptyPhotoPlaceholder(
                      scheme: scheme,
                      textTheme: theme.textTheme,
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: IconButton.filledTonal(
                      onPressed: () => _openZoomDialog(context, imageUrl!),
                      tooltip: 'Perbesar foto barang',
                      style: IconButton.styleFrom(
                        backgroundColor: scheme.surface.withValues(alpha: 0.9),
                        foregroundColor: scheme.onSurface,
                      ),
                      icon: const Icon(Icons.zoom_in, size: 20),
                    ),
                  ),
                ],
              )
            : _EmptyPhotoPlaceholder(
                scheme: scheme,
                textTheme: theme.textTheme,
              ),
      ),
    );
  }
}

class _EmptyPhotoPlaceholder extends StatelessWidget {
  final ColorScheme scheme;
  final TextTheme textTheme;

  const _EmptyPhotoPlaceholder({
    required this.scheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: scheme.surfaceContainer,
          foregroundColor: scheme.outline,
          child: const Icon(Icons.image_not_supported_outlined, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          'Tidak ada foto dilampirkan',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}