import "package:material_ui/material_ui.dart";

import "../models/models.dart";
import "../theme/app_theme.dart";
import "../utils/formatters.dart";

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final WarrantyStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      WarrantyStatus.active => WbColors.active,
      WarrantyStatus.expiring => WbColors.expiring,
      WarrantyStatus.expired => WbColors.expired,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        statusLabel(status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
