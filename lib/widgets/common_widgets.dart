import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';

String fmtTaka(double value) {
  final sign = value < 0 ? '-' : '';
  final fmt = NumberFormat('#,##,##0.##', 'en_IN');
  return '$sign৳${fmt.format(value.abs())}';
}

String fmtTakaShort(double value) {
  final sign = value < 0 ? '-' : '';
  final fmt = NumberFormat('#,##,##0', 'en_IN');
  return '$sign৳${fmt.format(value.abs().round())}';
}

String todayIso() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

class KhataCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  const KhataCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).cardTheme;
    return Material(
      color: color ?? base.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: borderColor ?? Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String message;
  final Color? iconColor;

  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.message,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return KhataCard(
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? Colors.grey, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12.5, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

class CloudStatusBadge extends StatelessWidget {
  final KhataStore store;
  final VoidCallback onTap;

  const CloudStatusBadge({
    super.key,
    required this.store,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color color = Colors.grey;
    IconData icon = Icons.cloud_outlined;
    String label = store.t('cloudLocal');

    if (store.syncState == 'synced') {
      color = AppTheme.incomeGreen;
      icon = Icons.cloud_done_rounded;
      label = store.t('cloudSynced');
    } else if (store.syncState == 'pending') {
      color = AppTheme.payoutAmber;
      icon = Icons.cloud_outlined;
      label = store.t('cloudPending');
    } else if (store.syncState == 'syncing') {
      color = AppTheme.billsCyan;
      icon = Icons.cloud_sync_rounded;
      label = '...';
    }

    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
