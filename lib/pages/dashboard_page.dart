import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../widgets/item_report_card.dart';
import '../widgets/summary_counter_card.dart';

class DashboardPage extends StatefulWidget {
  final UserAccount activeUser;
  final List<ItemReport> reports;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenProfile;
  final VoidCallback onCreateReport;
  final ValueChanged<ItemReport> onSelectReport;

  const DashboardPage({
    super.key,
    required this.activeUser,
    required this.reports,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onOpenProfile,
    required this.onCreateReport,
    required this.onSelectReport,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  ReportStatus? _selectedStatus; // null = Semua

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ItemReport> get _filteredReports {
    final q = _searchQuery.trim().toLowerCase();
    return widget.reports.where((item) {
      final matchStatus =
          _selectedStatus == null || item.status == _selectedStatus;
      final matchQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.reporterName.toLowerCase().contains(q);
      return matchStatus && matchQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final lostCount = widget.reports
        .where((e) => e.status == ReportStatus.hilang)
        .length;
    final foundCount = widget.reports
        .where((e) => e.status == ReportStatus.ditemukan)
        .length;
    final filtered = _filteredReports;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lost&Found Kampus', style: theme.textTheme.labelSmall),
            Text('Halo, ${widget.activeUser.name}',
                style: theme.textTheme.headlineMedium),
          ],
        ),
        actions: [
          IconButton.outlined(
            onPressed: widget.onToggleTheme,
            tooltip: 'Ubah tema terang atau gelap',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
          const SizedBox(width: 4),
          IconButton.filledTonal(
            onPressed: widget.onOpenProfile,
            tooltip: 'Profil akun ${widget.activeUser.name}',
            icon: const Icon(Icons.account_circle, size: 22),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (Firebase.apps.isEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.storage_outlined,
                              size: 16, color: scheme.onTertiaryContainer),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Mode Database Lokal — Firebase Tidak Aktif',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onTertiaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCounterCard(
                          status: ReportStatus.hilang,
                          count: lostCount,
                          subtitle: 'laporan aktif',
                          onTap: () => setState(
                            () => _selectedStatus = ReportStatus.hilang,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCounterCard(
                          status: ReportStatus.ditemukan,
                          count: foundCount,
                          subtitle: 'siap diambil',
                          onTap: () => setState(
                            () => _selectedStatus = ReportStatus.ditemukan,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Cari nama barang atau lokasi kampus...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      fillColor: scheme.surfaceContainer,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(color: scheme.primary, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('Semua', null, scheme),
                        const SizedBox(width: 8),
                        _buildFilterChip('Hilang', ReportStatus.hilang, scheme),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                            'Ditemukan', ReportStatus.ditemukan, scheme),
                        const SizedBox(width: 8),
                        _buildFilterChip('Selesai', ReportStatus.selesai, scheme),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Laporan Terbaru', style: theme.textTheme.titleMedium),
                      Text(
                        '${filtered.length} barang',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.search_off, size: 32, color: scheme.outline),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada laporan yang cocok',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Coba ubah kata kunci pencarian atau pilih filter status lain.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.tonal(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedStatus = null;
                            });
                          },
                          child: const Text('Tampilkan Semua'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final report = filtered[index];
                  return ItemReportCard(
                    report: report,
                    onTap: () => widget.onSelectReport(report),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onCreateReport,
        icon: const Icon(Icons.add),
        label: const Text('Lapor'),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    ReportStatus? status,
    ColorScheme scheme,
  ) {
    final isSelected = _selectedStatus == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedStatus = status),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(
        color: isSelected ? scheme.primary : scheme.outlineVariant,
      ),
      selectedColor: scheme.primaryContainer,
      checkmarkColor: scheme.onPrimaryContainer,
    );
  }
}