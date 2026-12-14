import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';
import '../widgets/item_report_card.dart';

class ProfilePage extends StatelessWidget {
  final UserAccount activeUser;
  final List<ItemReport> allReports;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;
  final ValueChanged<ItemReport> onSelectReport;

  const ProfilePage({
    super.key,
    required this.activeUser,
    required this.allReports,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogout,
    required this.onSelectReport,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final myReports = allReports
        .where((r) => r.reporterNim == activeUser.nim)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Laporan Saya'),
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        child: Text(
                          activeUser.initial,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: scheme.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(activeUser.name,
                                style: theme.textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.badge_outlined,
                                    size: 16, color: scheme.onSurfaceVariant),
                                const SizedBox(width: 4),
                                Text(
                                  activeUser.nim,
                                  style: AppTheme.monoStyle.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(Icons.call_outlined,
                                    size: 16, color: scheme.onSurfaceVariant),
                                const SizedBox(width: 4),
                                Text(
                                  activeUser.whatsapp,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: onLogout,
                    icon: const Icon(Icons.swap_horiz, size: 18),
                    label: const Text('Ganti Akun / Logout'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Riwayat Laporan Saya', style: theme.textTheme.titleMedium),
              Text(
                '${myReports.length} laporan',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (myReports.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.inbox_outlined, size: 32, color: scheme.outline),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada laporan yang dibuat',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Laporan barang hilang atau ditemukan yang Anda buat akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          else
            ...myReports.map(
              (report) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ItemReportCard(
                  report: report,
                  showReporter: false,
                  onTap: () => onSelectReport(report),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
