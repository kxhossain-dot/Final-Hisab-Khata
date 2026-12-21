import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class BakiScreen extends StatelessWidget {
  final KhataStore store;

  const BakiScreen({super.key, required this.store});

  void _openAddBakiDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String type = 'pabo';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(store.t('addBaki')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'pabo', label: Text(store.t('pabo'))),
                    ButtonSegment(value: 'debo', label: Text(store.t('debo'))),
                  ],
                  selected: {type},
                  onSelectionChanged: (s) => setDlg(() => type = s.first),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: store.t('recipient')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: amtCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: store.t('amount')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(labelText: store.t('note')),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(store.t('cancel')),
            ),
            FilledButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (name.isEmpty || amt <= 0) return;
                store.addBaki(
                  name: name,
                  type: type,
                  amount: amt,
                  note: noteCtrl.text.trim(),
                  date: todayIso(),
                );
                Navigator.of(ctx).pop();
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          store.t('bakiTitle'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        KhataCard(
          color: AppTheme.expenseRed.withValues(alpha: 0.08),
          borderColor: AppTheme.expenseRed.withValues(alpha: 0.3),
          child: Text(
            store.t('bakiBanner'),
            style: const TextStyle(fontSize: 12),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KhataCard(
                borderColor: AppTheme.incomeGreen.withValues(alpha: 0.4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.t('pabo'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.incomeGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fmtTakaShort(store.totalPabo),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.incomeGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: KhataCard(
                borderColor: AppTheme.expenseRed.withValues(alpha: 0.4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.t('debo'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.expenseRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fmtTakaShort(store.totalDebo),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.expenseRed,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => _openAddBakiDialog(context),
          child: Text(store.t('addBaki')),
        ),
        const SizedBox(height: 12),
        if (store.bakiList.isEmpty)
          EmptyStateCard(
            icon: Icons.check_circle_outline_rounded,
            iconColor: AppTheme.incomeGreen,
            message: store.t('emptyBaki'),
          )
        else
          ...store.bakiList.map((b) {
            final col =
                b.type == 'pabo' ? AppTheme.incomeGreen : AppTheme.expenseRed;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: KhataCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${b.note} • ${b.date}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      fmtTakaShort(b.amount),
                      style: TextStyle(fontWeight: FontWeight.w800, color: col),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => store.deleteBaki(b.id),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
