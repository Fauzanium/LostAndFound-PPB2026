import 'package:flutter/material.dart';

class DeleteConfirmDialog extends StatelessWidget {
  final String itemTitle;

  const DeleteConfirmDialog({
    super.key,
    required this.itemTitle,
  });

  static Future<bool> show(BuildContext context, {required String itemTitle}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmDialog(itemTitle: itemTitle),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: scheme.error),
          const SizedBox(width: 8),
          Text('Hapus Laporan?', style: theme.textTheme.headlineMedium),
        ],
      ),
      content: Text(
        'Laporan "$itemTitle" akan dihapus permanen dari daftar barang kampus dan tidak dapat dikembalikan.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Hapus'),
        ),
      ],
    );
  }
}