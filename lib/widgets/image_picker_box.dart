import 'package:flutter/material.dart';

class ImagePickerBox extends StatelessWidget {
  final ImageProvider? imageProvider;
  final VoidCallback onPickImage;
  final VoidCallback? onRemoveImage;

  const ImagePickerBox({
    super.key,
    this.imageProvider,
    required this.onPickImage,
    this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Foto Barang (Opsional)', style: theme.textTheme.labelMedium),
        const SizedBox(height: 6),
        AspectRatio(
          aspectRatio: 16 / 9,
          child: InkWell(
            onTap: onPickImage,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: imageProvider != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image(image: imageProvider!, fit: BoxFit.cover),
                        if (onRemoveImage != null)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton.filledTonal(
                              onPressed: onRemoveImage,
                              tooltip: 'Hapus foto',
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: scheme.primaryContainer,
                          foregroundColor: scheme.onPrimaryContainer,
                          child: const Icon(Icons.add_a_photo_outlined),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ketuk untuk unggah foto barang',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rasio 16:9 disarankan',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}