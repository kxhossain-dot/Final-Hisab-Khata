import 'package:material_ui/material_ui.dart';

import '../models/khata_models.dart';
import '../services/khata_store.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class PayoutsScreen extends StatefulWidget {
  final KhataStore store;

  const PayoutsScreen({super.key, required this.store});

  @override
  State<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends State<PayoutsScreen> {
  String _search = '';
  String _category = 'All';
  String _sort = 'highest';

  void _openGiveModal({PayoutRecipient? preset}) {
    final store = widget.store;
    final nameCtrl = TextEditingController(text: preset?.name ?? '');
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String category = preset?.category ?? 'Family';
    String method = 'Cash';
    bool deduct = true;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(store.t('giveMoney')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: InputDecoration(labelText: store.t('category')),
                  items: [
                    'Wages/Staff',
                    'Family',
                    'Service',
                    'Donation/Help',
                    'Gift',
                    'Other',
                  ]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDlg(() => category = v ?? 'Family'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: InputDecoration(labelText: store.t('method')),
                  items: ['Cash', 'bKash', 'Nagad', 'Bank']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setDlg(() => method = v ?? 'Cash'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(labelText: store.t('note')),
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: deduct,
                  onChanged: (v) => setDlg(() => deduct = v ?? true),
                  title: Text(
                    store.t('deductCash'),
                    style: const TextStyle(fontSize: 12),
                  ),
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
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.payoutAmber,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                final name = nameCtrl.text.trim();
                if (amt <= 0 || name.isEmpty) return;
                store.addPayout(
                  recipientId: preset?.name == name ? preset?.id : null,
                  recipientName: name,
                  category: category,
                  amount: amt,
                  method: method,
                  note: noteCtrl.text.trim(),
                  date: todayIso(),
                  deductFromCash: deduct,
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

  void _openBulkSheet() {
    final store = widget.store;
    final equalCtrl = TextEditingController();
    final selected = <String, TextEditingController>{};

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                store.t('bulkTitle'),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              if (store.recipients.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    store.t('emptyPayouts'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: equalCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: store.t('amount'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      onPressed: () {
                        final txt = equalCtrl.text.trim();
                        if (txt.isEmpty) return;
                        setSheet(() {
                          for (final c in selected.values) {
                            c.text = txt;
                          }
                        });
                      },
                      child: Text(store.t('applyAll')),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...store.recipients.map((r) {
                  final isChecked = selected.containsKey(r.id);
                  return Row(
                    children: [
                      Checkbox(
                        value: isChecked,
                        onChanged: (_) => setSheet(() {
                          if (isChecked) {
                            selected.remove(r.id)?.dispose();
                          } else {
                            selected[r.id] = TextEditingController();
                          }
                        }),
                      ),
                      Expanded(child: Text(r.name)),
                      if (isChecked)
                        SizedBox(
                          width: 90,
                          child: TextField(
                            controller: selected[r.id],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(hintText: '৳'),
                          ),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.payoutAmber,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    final map = <String, double>{};
                    selected.forEach((id, ctrl) {
                      final v = double.tryParse(ctrl.text.trim()) ?? 0;
                      if (v > 0) map[id] = v;
                    });
                    if (map.isEmpty) return;
                    store.bulkAddPayouts(
                      selectedAmounts: map,
                      method: 'Cash',
                      note: 'Bulk payout',
                      date: todayIso(),
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: Text(store.t('save')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _openPersonHistory(PayoutRecipient recipient) {
    final store = widget.store;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: store,
        builder: (ctx, _) {
          final current = store.recipients.firstWhere(
            (r) => r.id == recipient.id,
            orElse: () => recipient,
          );
          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.65,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          current.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        fmtTaka(current.total),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.payoutAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: current.entries.isEmpty
                        ? Center(
                            child: Text(
                              store.t('emptyPayouts'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: current.entries.length,
                            itemBuilder: (_, i) {
                              final e = current.entries[i];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(e.purpose),
                                subtitle: Text(
                                  '${e.date} • ${e.method} • ${e.khata}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      fmtTakaShort(e.amount),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.payoutAmber,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => store.deletePayoutEntry(
                                        current.id,
                                        e.id,
                                      ),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppTheme.expenseRed,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.payoutAmber,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _openGiveModal(preset: current);
                          },
                          child: Text(store.t('giveAgain')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              PdfService.exportPayoutSlip(store, current),
                          icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                          label: Text(store.t('pdfSlip')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final list = store.recipients.where((r) {
      final okQ = r.name.toLowerCase().contains(_search.toLowerCase());
      final okC = _category == 'All' || r.category == _category;
      return okQ && okC;
    }).toList();

    if (_sort == 'highest') {
      list.sort((a, b) => b.total.compareTo(a.total));
    } else {
      list.sort(
        (a, b) => (b.lastEntry?.date ?? '').compareTo(a.lastEntry?.date ?? ''),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        KhataCard(
          color: AppTheme.payoutAmber.withValues(alpha: 0.1),
          borderColor: AppTheme.payoutAmber.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.t('payoutTitle'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.payoutAmber,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                store.t('payoutBadge'),
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KhataCard(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Text(
                      store.t('totalGiven'),
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fmtTakaShort(store.totalPayouts),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.payoutAmber,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KhataCard(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Text(
                      store.t('peoplePaid'),
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${store.peoplePaidCount}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KhataCard(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Text(
                      store.t('paymentsCount'),
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${store.totalPayoutEntries}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.payoutAmber,
                  foregroundColor: Colors.black,
                ),
                onPressed: () => _openGiveModal(),
                child: Text(store.t('giveMoney')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: _openBulkSheet,
                child: Text(store.t('bulkPay')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  hintText: store.t('searchPeople'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: _sort == 'highest'
                  ? store.t('sortHighest')
                  : store.t('sortRecent'),
              onPressed: () => setState(
                () => _sort = _sort == 'highest' ? 'recent' : 'highest',
              ),
              icon: const Icon(Icons.sort_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'All',
              'Wages/Staff',
              'Family',
              'Service',
              'Donation/Help',
              'Other',
            ]
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          EmptyStateCard(
            icon: Icons.groups_outlined,
            iconColor: AppTheme.payoutAmber,
            message: store.recipients.isEmpty
                ? store.t('emptyPayouts')
                : store.t('noMatches'),
          )
        else
          ...list.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openPersonHistory(p),
                child: KhataCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            Color(p.colorHex).withValues(alpha: 0.2),
                        foregroundColor: Color(p.colorHex),
                        child: Text(
                          p.initials,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${p.category} • ${p.entries.length}x',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        fmtTakaShort(p.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.payoutAmber,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => store.deleteRecipient(p.id),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
