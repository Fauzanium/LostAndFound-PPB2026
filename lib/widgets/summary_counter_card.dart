import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class SummaryCounterCard extends StatelessWidget {
  final ReportStatus status;
  final int count;
  final String subtitle;
  final VoidCallback? onTap;

  const SummaryCounterCard({
    super.key,
    required this.status,
    required this.count,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColors =
        theme.extension<StatusColorExtension>() ?? StatusColorExtension.light;

    final IconData icon = status == ReportStatus.hilang
        ? Icons.search_off_outlined
        : Icons.inventory_2_outlined;
    final Color iconColor = status == ReportStatus.hilang
        ? statusColors.lost
        : statusColors.found;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusBadge(status: status),
                  Icon(icon, size: 20, color: iconColor),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$count',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      subtitle,
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}