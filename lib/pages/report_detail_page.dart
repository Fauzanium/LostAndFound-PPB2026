import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';
import '../widgets/delete_confirm_dialog.dart';
import '../widgets/item_image_header.dart';
import '../widgets/status_badge.dart';

class ReportDetailPage extends StatelessWidget {
  final ItemReport report;
  final UserAccount activeUser;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onMarkResolved;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onContactReporter;

  const ReportDetailPage({
    super.key,
    required this.report,
    required this.activeUser,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onMarkResolved,
    required this.onEdit,
    required this.onDelete,
    required this.onContactReporter,
  });

  bool get _isOwner => report.reporterNim == activeUser.nim;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColors =
        theme.extension<StatusColorExtension>() ?? StatusColorExtension.light;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        actions: [
          IconButton.outlined(
            onPressed: onToggleTheme,
            tooltip: 'Ubah tema terang atau gelap',
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ItemImageHeader(
            imageUrl: report.imageUrl,
            title: report.title,
            location: report.location,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge(status: report.status, large: true),
                      Text(
                        '#${report.id}',
                        style: AppTheme.monoStyle.copyWith(color: scheme.outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(report.title, style: theme.textTheme.headlineLarge),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(
                    icon: Icons.category_outlined,
                    label: 'Kategori',
                    value: report.category,
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi Kejadian',
                    value: report.location,
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Tanggal Kejadian',
                    value: report.formattedDate,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: scheme.outlineVariant),
                  ),
                  _DetailRow(
                    icon: Icons.description_outlined,
                    label: 'Deskripsi Ciri-Ciri Lengkap',
                    value: report.description,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: scheme.outlineVariant),
                  ),
                  _DetailRow(
                    icon: Icons.person_outline,
                    label: 'Nama Pelapor',
                    value: '${report.reporterName} (${report.reporterNim})',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _DetailRow(
                          icon: Icons.call_outlined,
                          label: 'Kontak WhatsApp',
                          value: report.reporterWhatsapp,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: onContactReporter,
                        icon: const Icon(Icons.chat_outlined, size: 18),
                        label: const Text('Hubungi Pelapor'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isOwner) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Aksi Pemilik Laporan',
                          style: theme.textTheme.titleSmall),
                      Text(
                        'Pembuat: ${report.reporterName}',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (report.status != ReportStatus.selesai) ...[
                    OutlinedButton.icon(
                      onPressed: onMarkResolved,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: statusColors.resolvedContainer,
                        foregroundColor: statusColors.onResolvedContainer,
                        side: BorderSide(color: statusColors.resolved),
                      ),
                      icon: const Icon(Icons.check_circle_outline, size: 20),
                      label: const Text('Tandai Sudah Dikembalikan (Selesai)'),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Laporan'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final confirmed = await DeleteConfirmDialog.show(
                              context,
                              itemTitle: report.title,
                            );
                            if (confirmed) onDelete();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: scheme.error,
                            side: BorderSide(color: scheme.error),
                          ),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Hapus Laporan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: scheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}