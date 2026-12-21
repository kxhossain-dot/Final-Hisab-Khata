import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  final KhataStore store;

  const AnalyticsScreen({super.key, required this.store});

  void _showAddBudgetDialog(BuildContext context) {
    String category = 'Expense';
    final limitCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(store.t('monthlyBudgets')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: InputDecoration(labelText: store.t('category')),
                items: ['Expense', 'Payout', 'Bills']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDlg(() => category = v ?? 'Expense'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: limitCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: store.t('amount')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(store.t('cancel')),
            ),
            FilledButton(
              onPressed: () {
                final limit = double.tryParse(limitCtrl.text.trim()) ?? 0;
                if (limit <= 0) return;
                store.addBudget(category: category, limit: limit);
                Navigator.of(ctx).pop();
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('savingsGoals')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: store.t('title')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: targetCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: store.t('amount')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final target = double.tryParse(targetCtrl.text.trim()) ?? 0;
              if (title.isEmpty || target <= 0) return;
              store.addSavingsGoal(title: title, target: target);
              Navigator.of(ctx).pop();
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  void _showAddBillDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final dayCtrl = TextEditingController(text: '1');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('recurringBills')),
        content: Column(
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
            TextField(
              controller: dayCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Due Day (1–31)'),
            ),
          ],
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
              final day = int.tryParse(dayCtrl.text.trim()) ?? 1;
              if (title.isEmpty || amt <= 0) return;
              store.addRecurringBill(title: title, amount: amt, dueDay: day);
              Navigator.of(ctx).pop();
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exp = store.transactions
        .where((t) => t.type == 'out' && t.category != 'Payout' && t.category != 'Bills')
        .fold<double>(0, (s, t) => s + t.amount);
    final payouts = store.totalPayouts;
    final bills = store.totalBillsPaid;
    final savings = store.totalSavings;

    final values = [exp, payouts, bills, savings];
    final colors = [
      AppTheme.expenseRed,
      AppTheme.payoutAmber,
      AppTheme.billsCyan,
      AppTheme.incomeGreen,
    ];
    final labels = [
      store.t('catExpense'),
      store.t('catPayouts'),
      store.t('catBills'),
      store.t('catSavings'),
    ];
    final total = values.fold<double>(0, (s, v) => s + v);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          store.t('analyticsTitle'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        KhataCard(
          child: Row(
            children: [
              SizedBox(
                width: 110,
                height: 110,
                child: CustomPaint(
                  painter: _DonutPainter(values: values, colors: colors),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: List.generate(4, (i) {
                    final pct = total > 0
                        ? ((values[i] / total) * 100).round()
                        : 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: colors[i],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              labels[i],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          Text(
                            '${fmtTakaShort(values[i])} ($pct%)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              store.t('monthlyBudgets'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            TextButton(
              onPressed: () => _showAddBudgetDialog(context),
              child: Text(store.t('addShort')),
            ),
          ],
        ),
        if (store.budgets.isEmpty)
          EmptyStateCard(
            icon: Icons.account_balance_wallet_outlined,
            message: store.t('emptyBudgets'),
          )
        else
          ...store.budgets.map((b) {
            final used = b.category == 'Payout'
                ? payouts
                : (b.category == 'Bills' ? bills : exp);
            final ratio = (used / math.max(1.0, b.limit)).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: KhataCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          b.category,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Row(
                          children: [
                            Text('${fmtTakaShort(used)} / ${fmtTakaShort(b.limit)}'),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => store.deleteBudget(b.id),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppTheme.expenseRed,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: ratio, minHeight: 8),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              store.t('savingsGoals'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            TextButton(
              onPressed: () => _showAddGoalDialog(context),
              child: Text(store.t('addShort')),
            ),
          ],
        ),
        if (store.savingsGoals.isEmpty)
          EmptyStateCard(
            icon: Icons.savings_outlined,
            message: store.t('emptyGoals'),
          )
        else
          ...store.savingsGoals.map((g) {
            final ratio = (g.saved / math.max(1.0, g.target)).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: KhataCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            g.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        TextButton(
                          onPressed: () => store.depositSavings(g.id, 1000),
                          child: const Text('+৳1,000'),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => store.deleteSavingsGoal(g.id),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppTheme.expenseRed,
                          ),
                        ),
                      ],
                    ),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 7,
                      color: AppTheme.incomeGreen,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${fmtTakaShort(g.saved)} / ${fmtTakaShort(g.target)}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              store.t('recurringBills'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            TextButton(
              onPressed: () => _showAddBillDialog(context),
              child: Text(store.t('addShort')),
            ),
          ],
        ),
        if (store.recurringBills.isEmpty)
          EmptyStateCard(
            icon: Icons.event_repeat_rounded,
            message: store.t('emptyBills'),
          )
        else
          ...store.recurringBills.map(
            (rb) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: KhataCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: rb.paidThisMonth,
                  onChanged: (_) => store.toggleBillPaid(rb.id),
                  title: Text(
                    rb.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('Due day: ${rb.dueDay}'),
                  secondary: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        fmtTakaShort(rb.amount),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => store.deleteRecurringBill(rb.id),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppTheme.expenseRed,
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

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..color = Colors.grey.withValues(alpha: 0.2);
    canvas.drawCircle(center, radius, bgPaint);

    final total = values.fold<double>(0, (s, v) => s + v);
    if (total <= 0) return;

    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = (values[i] / total) * math.pi * 2;
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.butt
        ..color = colors[i];
      canvas.drawArc(rect, start, sweep, false, p);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
