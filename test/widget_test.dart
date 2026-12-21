import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khata_pro/main.dart';
import 'package:khata_pro/models/khata_models.dart';
import 'package:khata_pro/services/khata_store.dart';

void main() {
  test('Calculator expression evaluator handles precedence safely', () {
    expect(KhataStore.evaluateExpression('1500+250×2'), 2000);
    expect(KhataStore.evaluateExpression('1000÷4'), 250);
    expect(KhataStore.evaluateExpression('10÷0'), 0);
  });

  testWidgets('Fresh app install starts at a clean ৳0 state with zero demo data',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = KhataStore();
    await store.load();

    await tester.pumpWidget(KhataApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Khata Pro'), findsOneWidget);
    expect(store.netBalance, 0);
    expect(store.totalPayouts, 0);
    expect(store.transactions, isEmpty);
    expect(store.recipients, isEmpty);
    expect(store.bakiList, isEmpty);
    expect(store.budgets, isEmpty);
    expect(store.savingsGoals, isEmpty);
    expect(store.recurringBills, isEmpty);
    expect(store.snapshots, isEmpty);
    expect(store.googleAccount, isNull);
    expect(store.settings.pinEnabled, isFalse);
  });

  test('resetAppData wipes all records, account, PIN & snapshots to ৳0',
      () async {
    SharedPreferences.setMockInitialValues({});
    final store = KhataStore();
    await store.load();

    store.addTransaction(
      title: 'Entry',
      category: 'Income',
      method: 'Cash',
      type: 'in',
      amount: 5000,
      date: '2026-12-21',
    );
    store.addPayout(
      recipientName: 'Recipient',
      amount: 1200,
      method: 'Cash',
      note: 'Payout',
      date: '2026-12-21',
    );
    store.addBaki(
      name: 'Party',
      type: 'pabo',
      amount: 800,
      note: 'Due',
      date: '2026-12-21',
    );
    store.addBudget(category: 'Expense', limit: 10000);
    store.addSavingsGoal(title: 'Reserve', target: 20000);
    store.addRecurringBill(title: 'Utility', amount: 1000, dueDay: 10);
    store.enablePin('9876');
    store.snapshots.add(
      const CloudSnapshot(
        id: 'sn1',
        label: '2026-12-21 10:00',
        sizeKb: 4,
        cashCount: 2,
        bakiCount: 1,
        payoutCount: 1,
        provider: 'drive',
        checksum: 'abc123',
      ),
    );
    expect(store.netBalance, 3800);
    expect(store.settings.pinEnabled, isTrue);

    await store.resetAppData();

    expect(store.transactions, isEmpty);
    expect(store.recipients, isEmpty);
    expect(store.bakiList, isEmpty);
    expect(store.budgets, isEmpty);
    expect(store.savingsGoals, isEmpty);
    expect(store.recurringBills, isEmpty);
    expect(store.snapshots, isEmpty);
    expect(store.googleAccount, isNull);
    expect(store.settings.pinEnabled, isFalse);
    expect(store.settings.pinHash, isEmpty);
    expect(store.netBalance, 0);
    expect(store.totalPayouts, 0);
    expect(store.lastBackupLabel, 'Never');

    final reloaded = KhataStore();
    await reloaded.load();
    expect(reloaded.transactions, isEmpty);
    expect(reloaded.recipients, isEmpty);
    expect(reloaded.bakiList, isEmpty);
    expect(reloaded.budgets, isEmpty);
    expect(reloaded.savingsGoals, isEmpty);
    expect(reloaded.recurringBills, isEmpty);
    expect(reloaded.snapshots, isEmpty);
    expect(reloaded.netBalance, 0);
  });
}
