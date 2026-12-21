import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

void showQuickCalculatorSheet(BuildContext context, KhataStore store) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
      ),
      child: QuickCalculatorWidget(
        store: store,
        onSaved: () => Navigator.of(ctx).pop(),
      ),
    ),
  );
}

class QuickCalculatorWidget extends StatefulWidget {
  final KhataStore store;
  final VoidCallback? onSaved;

  const QuickCalculatorWidget({
    super.key,
    required this.store,
    this.onSaved,
  });

  @override
  State<QuickCalculatorWidget> createState() => _QuickCalculatorWidgetState();
}

class _QuickCalculatorWidgetState extends State<QuickCalculatorWidget> {
  String _expr = '0';
  String _mode = 'expense'; // 'expense' | 'income' | 'give'
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _tapKey(String k) {
    const ops = ['÷', '×', '-', '+'];
    setState(() {
      if (k == 'C') {
        _expr = '0';
      } else if (k == 'BS') {
        _expr = _expr.length > 1 ? _expr.substring(0, _expr.length - 1) : '0';
      } else if (k == '=') {
        final v = KhataStore.evaluateExpression(_expr);
        _expr = v == v.roundToDouble() ? v.toInt().toString() : v.toString();
      } else if (ops.contains(k)) {
        final last = _expr.substring(_expr.length - 1);
        _expr = ops.contains(last)
            ? _expr.substring(0, _expr.length - 1) + k
            : _expr + k;
      } else if (k == '.') {
        final parts = _expr.split(RegExp(r'[÷×\-+]'));
        if (!parts.last.contains('.')) _expr += '.';
      } else {
        _expr = _expr == '0' ? k : _expr + k;
      }
    });
  }

  void _save() {
    final amount = KhataStore.evaluateExpression(_expr);
    if (amount <= 0) return;
    final note = _noteCtrl.text.trim();
    if (_mode == 'give') {
      widget.store.addPayout(
        recipientName: note.isEmpty ? 'Direct Payout' : note,
        amount: amount,
        method: 'Cash',
        note: 'Quick payout',
        date: todayIso(),
        deductFromCash: true,
      );
    } else {
      widget.store.addTransaction(
        title: note.isEmpty
            ? (_mode == 'income' ? 'Quick Cash In' : 'Quick Expense')
            : note,
        category: _mode == 'income' ? 'Income' : 'Expense',
        method: 'Cash',
        type: _mode == 'income' ? 'in' : 'out',
        amount: amount,
        date: todayIso(),
      );
    }
    setState(() {
      _expr = '0';
      _noteCtrl.clear();
    });
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    const keys = [
      '7', '8', '9', '÷',
      '4', '5', '6', '×',
      '1', '2', '3', '-',
      'C', '0', '.', '+',
    ];

    final activeColor = _mode == 'income'
        ? AppTheme.incomeGreen
        : (_mode == 'give' ? AppTheme.payoutAmber : AppTheme.expenseRed);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'expense', label: Text(store.t('cashOut'))),
            ButtonSegment(value: 'income', label: Text(store.t('cashIn'))),
            ButtonSegment(value: 'give', label: Text(store.t('navPayouts'))),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _noteCtrl,
          decoration: InputDecoration(
            labelText: _mode == 'give' ? store.t('recipient') : store.t('title'),
          ),
        ),
        const SizedBox(height: 10),
        KhataCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Text(
                '৳',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: activeColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _expr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _tapKey('BS'),
                icon: const Icon(Icons.backspace_outlined, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 1.75,
          children: keys
              .map(
                (k) => FilledButton.tonal(
                  onPressed: () => _tapKey(k),
                  child: Text(
                    k,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _tapKey('='),
                child: const Text('=', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: activeColor),
                onPressed: _save,
                child: Text(store.t('saveEntry')),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
