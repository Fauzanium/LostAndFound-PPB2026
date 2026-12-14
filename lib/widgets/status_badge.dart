import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final ReportStatus status;
  final bool large;

  const StatusBadge({
    super.key,
    required this.status,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusColors =
        Theme.of(context).extension<StatusColorExtension>() ??
            StatusColorExtension.light;
    final textTheme = Theme.of(context).textTheme;

    late final Color dotColor;
    late final Color bgColor;
    late final Color fgColor;

    switch (status) {
      case ReportStatus.hilang:
        dotColor = statusColors.lost;
        bgColor = statusColors.lostContainer;
        fgColor = statusColors.onLostContainer;
        break;
      case ReportStatus.ditemukan:
        dotColor = statusColors.found;
        bgColor = statusColors.foundContainer;
        fgColor = statusColors.onFoundContainer;
        break;
      case ReportStatus.selesai:
        dotColor = statusColors.resolved;
        bgColor = statusColors.resolvedContainer;
        fgColor = statusColors.onResolvedContainer;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 12,
        vertical: large ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: large ? 10 : 8,
            height: large ? 10 : 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: large ? 8 : 6),
          Text(
            status.label,
            style: (large ? textTheme.labelLarge : textTheme.labelMedium)
                ?.copyWith(color: fgColor),
          ),
        ],
      ),
    );
  }
}