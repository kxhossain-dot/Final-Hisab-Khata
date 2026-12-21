import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import '../widgets/calculator_sheet.dart';
import '../widgets/common_widgets.dart';

class HomeDashboardScreen extends StatefulWidget {
  final KhataStore store;
  final ValueChanged<int> onNavigateTab;

  const HomeDashboardScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  String _ledgerFilter = 'All';

  void _openAddTxDialog(String type) {
    final store = widget.store;
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    String method = 'Cash';
    String category = type == 'in' ? 'Income' : 'Expense';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(
            type == 'in' ? store.t('cashInBtn') : store.t('expenseBtn'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: store.t('title')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amtCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: store.t('amount')),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: InputDecoration(labelText: store.t('category')),
                  items: (type == 'in'
                          ? ['Income', 'Sales', 'Salary', 'Other']
                          : ['Expense', 'Food', 'Bills', 'Transport', 'Other'])
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDlg(() => category = v ?? category),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: InputDecoration(labelText: store.t('method')),
                  items: ['Cash', 'bKash', 'Nagad', 'Bank']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setDlg(() => method = v ?? 'Cash'),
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
                final title = titleCtrl.text.trim();
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0) return;
                store.addTransaction(
                  title: title.isEmpty ? category : title,
                  category: category,
                  method: method,
                  type: type,
                  amount: amt,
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
    final store = widget.store;
    final layout = store.settings.layout;

    if (layout == 'calc') {
      return _buildCalcLayout(store);
    }
    if (layout == 'ledger') {
      return _buildLedgerLayout(store);
    }
    if (layout == 'multi') {
      return _buildMultiKhataLayout(store);
    }
    return _buildBentoLayout(store);
  }

  Widget _heroBalanceCard(KhataStore store) {
    final accent =
        AppTheme.accents[store.settings.accent] ?? AppTheme.incomeGreen;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [accent, const Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                store.t('netBalance'),
                style: const TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  store.settings.activeKhata,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            fmtTaka(store.netBalance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${store.t('cashIn')}: ${fmtTakaShort(store.totalCashIn)}',
                style: const TextStyle(
                  color: Color(0xFF6EE7B7),
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
              Text(
                '${store.t('cashOut')}: ${fmtTakaShort(store.totalCashOut)}',
                style: const TextStyle(
                  color: Color(0xFFFDA4AF),
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionRow(KhataStore store) => Row(
        children: [
          Expanded(
            child: FilledButton.tonal(
              style: FilledButton.styleFrom(
                foregroundColor: AppTheme.incomeGreen,
              ),
              onPressed: () => _openAddTxDialog('in'),
              child: Text(store.t('cashInBtn')),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.tonal(
              style: FilledButton.styleFrom(
                foregroundColor: AppTheme.expenseRed,
              ),
              onPressed: () => _openAddTxDialog('out'),
              child: Text(store.t('expenseBtn')),
            ),
          ),
        ],
      );

  Widget _txList(KhataStore store, List<dynamic> list) {
    if (list.isEmpty) {
      return EmptyStateCard(
        icon: Icons.receipt_long_outlined,
        message: store.t('emptyTx'),
      );
    }
    return Column(
      children: list.map((tx) {
        final col = tx.type == 'in'
            ? AppTheme.incomeGreen
            : (tx.category == 'Payout'
                ? AppTheme.payoutAmber
                : AppTheme.expenseRed);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: KhataCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: col.withValues(alpha: 0.15),
                  child: Icon(
                    tx.type == 'in'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: 16,
                    color: col,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        '${tx.date} • ${tx.khata} • ${tx.method}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${tx.type == 'in' ? '+' : '-'}${fmtTakaShort(tx.amount)}',
                  style: TextStyle(fontWeight: FontWeight.w800, color: col),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => store.deleteTransaction(tx.id),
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
      }).toList(),
    );
  }

  Widget _buildBentoLayout(KhataStore store) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _heroBalanceCard(store),
          const SizedBox(height: 12),
          _actionRow(store),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => widget.onNavigateTab(1),
                  child: KhataCard(
                    borderColor: AppTheme.payoutAmber.withValues(alpha: 0.45),
                    color: AppTheme.payoutAmber.withValues(alpha: 0.09),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.t('navPayouts'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.payoutAmber,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fmtTakaShort(store.totalPayouts),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${store.peoplePaidCount} • ${store.totalPayoutEntries}x',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => widget.onNavigateTab(2),
                  child: KhataCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.t('navBaki'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fmtTakaShort(store.totalPabo),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.incomeGreen,
                          ),
                        ),
                        Text(
                          '${store.t('debo')}: ${fmtTakaShort(store.totalDebo)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.expenseRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            store.t('recentTx'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          _txList(store, store.transactions),
        ],
      );

  Widget _buildLedgerLayout(KhataStore store) {
    final list = store.transactions.where((tx) {
      if (_ledgerFilter == 'Cash In') return tx.type == 'in';
      if (_ledgerFilter == 'Cash Out') {
        return tx.type == 'out' && tx.category != 'Payout';
      }
      if (_ledgerFilter == 'Payouts') return tx.category == 'Payout';
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _heroBalanceCard(store),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['All', 'Cash In', 'Cash Out', 'Payouts']
                .map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: _ledgerFilter == f,
                      onSelected: (_) => setState(() => _ledgerFilter = f),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        _actionRow(store),
        const SizedBox(height: 12),
        _txList(store, list),
      ],
    );
  }

  Widget _buildCalcLayout(KhataStore store) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KhataCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(store.t('netBalance')),
                Text(
                  fmtTaka(store.netBalance),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          QuickCalculatorWidget(store: store),
          const Divider(height: 24),
          _txList(store, store.transactions),
        ],
      );

  Widget _buildMultiKhataLayout(KhataStore store) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: store.khatas
                  .map(
                    (k) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(k),
                        selected: store.settings.activeKhata == k,
                        onSelected: (_) => store.setActiveKhata(k),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          _heroBalanceCard(store),
          const SizedBox(height: 12),
          _actionRow(store),
          const SizedBox(height: 16),
          Text(
            store.t('recentTx'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          _txList(store, store.transactions),
        ],
      );
}
