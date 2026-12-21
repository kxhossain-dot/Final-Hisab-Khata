import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/khata_models.dart';
import 'backup_service.dart';

class KhataStore extends ChangeNotifier {
  static const String _storageKey = 'khata_pro_state_v1';

  final BackupService backupService = BackupService();

  AppSettings settings = const AppSettings();
  List<String> khatas = ['Personal', 'Business', 'Home', 'Event'];
  List<KhataTransaction> transactions = [];
  List<PayoutRecipient> recipients = [];
  List<BakiRecord> bakiList = [];
  List<BudgetItem> budgets = [];
  List<SavingsGoal> savingsGoals = [];
  List<RecurringBill> recurringBills = [];
  List<CloudSnapshot> snapshots = [];

  GoogleAccountInfo? googleAccount;
  String syncState = 'local'; // 'local' | 'pending' | 'syncing' | 'synced'
  String lastBackupLabel = 'Never';
  bool isLocked = false;

  String t(String key) => AppStrings.get(key, settings.lang);

  double get totalCashIn => transactions
      .where((e) => e.type == 'in')
      .fold(0, (sum, e) => sum + e.amount);

  double get totalCashOut => transactions
      .where((e) => e.type == 'out')
      .fold(0, (sum, e) => sum + e.amount);

  double get netBalance => totalCashIn - totalCashOut;

  double get totalPayouts =>
      recipients.fold(0, (sum, r) => sum + r.total);

  int get totalPayoutEntries =>
      recipients.fold(0, (sum, r) => sum + r.entries.length);

  int get peoplePaidCount =>
      recipients.where((r) => r.entries.isNotEmpty).length;

  double get totalPabo => bakiList
      .where((b) => b.type == 'pabo')
      .fold(0, (sum, b) => sum + b.amount);

  double get totalDebo => bakiList
      .where((b) => b.type == 'debo')
      .fold(0, (sum, b) => sum + b.amount);

  double get totalBillsPaid => recurringBills
      .where((b) => b.paidThisMonth)
      .fold(0, (sum, b) => sum + b.amount);

  double get totalSavings =>
      savingsGoals.fold(0, (sum, g) => sum + g.saved);

  static String hashPin(String pin) =>
      sha256.convert(utf8.encode('khata_pro_pin_salt_$pin')).toString();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _resetRecordsToEmpty(clearAccount: true);
      isLocked = settings.pinEnabled && settings.pinHash.isNotEmpty;
      await _persist();
      notifyListeners();
      return;
    }
    try {
      applyBackupJson(raw, markSynced: false);
      isLocked = settings.pinEnabled && settings.pinHash.isNotEmpty;
    } catch (_) {
      _resetRecordsToEmpty(clearAccount: true);
      await _persist();
    }
    notifyListeners();
  }

  /// Initializes all financial records and local snapshots to a clean ৳0 state.
  void _resetRecordsToEmpty({bool clearAccount = false}) {
    khatas = ['Personal', 'Business', 'Home', 'Event'];
    settings = settings.copyWith(
      activeKhata: 'Personal',
      pinEnabled: clearAccount ? false : settings.pinEnabled,
      pinHash: clearAccount ? '' : settings.pinHash,
      biometricEnabled: clearAccount ? false : settings.biometricEnabled,
    );
    transactions = [];
    recipients = [];
    bakiList = [];
    budgets = [];
    savingsGoals = [];
    recurringBills = [];
    snapshots = [];
    lastBackupLabel = 'Never';
    if (clearAccount) {
      googleAccount = null;
      syncState = 'local';
      isLocked = false;
    } else {
      syncState = googleAccount != null ? 'pending' : 'local';
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, exportBackupJson());
  }

  void _markChanged() {
    if (googleAccount != null) {
      syncState = 'pending';
    }
    _persist();
    notifyListeners();
  }

  String exportBackupJson() => jsonEncode({
        'version': 1,
        'app': 'khata_pro',
        'settings': settings.toJson(),
        'khatas': khatas,
        'transactions': transactions.map((e) => e.toJson()).toList(),
        'recipients': recipients.map((e) => e.toJson()).toList(),
        'bakiList': bakiList.map((e) => e.toJson()).toList(),
        'budgets': budgets.map((e) => e.toJson()).toList(),
        'savingsGoals': savingsGoals.map((e) => e.toJson()).toList(),
        'recurringBills': recurringBills.map((e) => e.toJson()).toList(),
        'snapshots': snapshots.map((e) => e.toJson()).toList(),
        'googleAccount': googleAccount?.toJson(),
        'lastBackupLabel': lastBackupLabel,
      });

  void applyBackupJson(String raw, {bool markSynced = true}) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    if (data['settings'] is Map<String, dynamic>) {
      settings = AppSettings.fromJson(data['settings'] as Map<String, dynamic>);
    }
    final loadedKhatas = ((data['khatas'] as List<dynamic>?) ?? [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    khatas = loadedKhatas.isEmpty
        ? ['Personal', 'Business', 'Home', 'Event']
        : loadedKhatas;
    transactions = ((data['transactions'] as List<dynamic>?) ?? [])
        .map((e) => KhataTransaction.fromJson(e as Map<String, dynamic>))
        .toList();
    recipients = ((data['recipients'] as List<dynamic>?) ?? [])
        .map((e) => PayoutRecipient.fromJson(e as Map<String, dynamic>))
        .toList();
    bakiList = ((data['bakiList'] as List<dynamic>?) ?? [])
        .map((e) => BakiRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    budgets = ((data['budgets'] as List<dynamic>?) ?? [])
        .map((e) => BudgetItem.fromJson(e as Map<String, dynamic>))
        .toList();
    savingsGoals = ((data['savingsGoals'] as List<dynamic>?) ?? [])
        .map((e) => SavingsGoal.fromJson(e as Map<String, dynamic>))
        .toList();
    recurringBills = ((data['recurringBills'] as List<dynamic>?) ?? [])
        .map((e) => RecurringBill.fromJson(e as Map<String, dynamic>))
        .toList();
    snapshots = ((data['snapshots'] as List<dynamic>?) ?? [])
        .map((e) => CloudSnapshot.fromJson(e as Map<String, dynamic>))
        .toList();
    if (data['googleAccount'] is Map<String, dynamic>) {
      googleAccount =
          GoogleAccountInfo.fromJson(data['googleAccount'] as Map<String, dynamic>);
    } else {
      googleAccount = null;
    }
    lastBackupLabel = data['lastBackupLabel'] as String? ?? 'Never';
    syncState = markSynced ? 'synced' : (googleAccount != null ? 'synced' : 'local');
    _persist();
    notifyListeners();
  }

  // --- Cash Transactions ---
  void addTransaction({
    required String title,
    required String category,
    required String method,
    required String type,
    required double amount,
    required String date,
    String? khata,
  }) {
    transactions.insert(
      0,
      KhataTransaction(
        id: 'tx${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        category: category,
        khata: khata ?? settings.activeKhata,
        method: method,
        type: type,
        amount: amount,
        date: date,
      ),
    );
    _markChanged();
  }

  void deleteTransaction(String id) {
    transactions.removeWhere((t) => t.id == id);
    _markChanged();
  }

  // --- People Payouts (Not Baki) ---
  void addPayout({
    String? recipientId,
    String? recipientName,
    String category = 'Other',
    required double amount,
    required String method,
    required String note,
    required String date,
    bool deductFromCash = true,
  }) {
    int idx = recipientId != null
        ? recipients.indexWhere((r) => r.id == recipientId)
        : -1;
    if (idx == -1 && recipientName != null && recipientName.trim().isNotEmpty) {
      final clean = recipientName.trim();
      idx = recipients
          .indexWhere((r) => r.name.toLowerCase() == clean.toLowerCase());
      if (idx == -1) {
        const palette = [
          0xFFF59E0B,
          0xFF10B981,
          0xFF06B6D4,
          0xFF6366F1,
          0xFFEC4899,
        ];
        recipients.insert(
          0,
          PayoutRecipient(
            id: 'p${DateTime.now().microsecondsSinceEpoch}',
            name: clean,
            category: category,
            colorHex: palette[recipients.length % palette.length],
            entries: [],
          ),
        );
        idx = 0;
      }
    }
    if (idx == -1) return;

    final target = recipients[idx];
    final entry = PayoutEntry(
      id: 'pe${DateTime.now().microsecondsSinceEpoch}',
      date: date,
      amount: amount,
      purpose: note.trim().isEmpty ? category : note.trim(),
      method: method,
      khata: settings.activeKhata,
    );
    recipients[idx] = target.copyWith(entries: [entry, ...target.entries]);

    if (deductFromCash) {
      addTransaction(
        title: '${target.name} (${entry.purpose})',
        category: 'Payout',
        method: method,
        type: 'out',
        amount: amount,
        date: date,
      );
      return;
    }
    _markChanged();
  }

  void bulkAddPayouts({
    required Map<String, double> selectedAmounts,
    required String method,
    required String note,
    required String date,
    bool deductFromCash = true,
  }) {
    selectedAmounts.forEach((id, amt) {
      if (amt > 0) {
        addPayout(
          recipientId: id,
          amount: amt,
          method: method,
          note: note,
          date: date,
          deductFromCash: deductFromCash,
        );
      }
    });
  }

  void deletePayoutEntry(String recipientId, String entryId) {
    final idx = recipients.indexWhere((r) => r.id == recipientId);
    if (idx == -1) return;
    final updated =
        recipients[idx].entries.where((e) => e.id != entryId).toList();
    recipients[idx] = recipients[idx].copyWith(entries: updated);
    _markChanged();
  }

  void deleteRecipient(String recipientId) {
    recipients.removeWhere((r) => r.id == recipientId);
    _markChanged();
  }

  // --- Baki / Udhar ---
  void addBaki({
    required String name,
    required String type,
    required double amount,
    required String note,
    required String date,
  }) {
    bakiList.insert(
      0,
      BakiRecord(
        id: 'bk${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        type: type,
        amount: amount,
        note: note.trim(),
        date: date,
      ),
    );
    _markChanged();
  }

  void deleteBaki(String id) {
    bakiList.removeWhere((b) => b.id == id);
    _markChanged();
  }

  // --- Budgets, Savings & Recurring Bills ---
  void addBudget({required String category, required double limit}) {
    budgets.removeWhere((b) => b.category == category);
    budgets.add(
      BudgetItem(
        id: 'bg${DateTime.now().microsecondsSinceEpoch}',
        category: category,
        limit: limit,
      ),
    );
    _markChanged();
  }

  void deleteBudget(String id) {
    budgets.removeWhere((b) => b.id == id);
    _markChanged();
  }

  void addSavingsGoal({required String title, required double target}) {
    savingsGoals.add(
      SavingsGoal(
        id: 'sg${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        target: target,
        saved: 0,
      ),
    );
    _markChanged();
  }

  void depositSavings(String id, double amount) {
    final idx = savingsGoals.indexWhere((g) => g.id == id);
    if (idx == -1) return;
    final g = savingsGoals[idx];
    savingsGoals[idx] = g.copyWith(saved: g.saved + amount);
    _markChanged();
  }

  void deleteSavingsGoal(String id) {
    savingsGoals.removeWhere((g) => g.id == id);
    _markChanged();
  }

  void addRecurringBill({
    required String title,
    required double amount,
    required int dueDay,
  }) {
    recurringBills.add(
      RecurringBill(
        id: 'rb${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        amount: amount,
        dueDay: dueDay.clamp(1, 31),
        paidThisMonth: false,
      ),
    );
    _markChanged();
  }

  void toggleBillPaid(String id) {
    final idx = recurringBills.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final b = recurringBills[idx];
    recurringBills[idx] = b.copyWith(paidThisMonth: !b.paidThisMonth);
    _markChanged();
  }

  void deleteRecurringBill(String id) {
    recurringBills.removeWhere((b) => b.id == id);
    _markChanged();
  }

  // --- Khatas & Settings ---
  void addKhata(String name) {
    final clean = name.trim();
    if (clean.isEmpty || khatas.contains(clean)) return;
    khatas.add(clean);
    settings = settings.copyWith(activeKhata: clean);
    _markChanged();
  }

  void setActiveKhata(String name) {
    if (!khatas.contains(name)) return;
    settings = settings.copyWith(activeKhata: name);
    _persist();
    notifyListeners();
  }

  void updateSettings(AppSettings updated) {
    settings = updated;
    _persist();
    notifyListeners();
  }

  void enablePin(String pin) {
    if (pin.length != 4) return;
    settings = settings.copyWith(pinEnabled: true, pinHash: hashPin(pin));
    _persist();
    notifyListeners();
  }

  void disablePin() {
    settings = settings.copyWith(
      pinEnabled: false,
      pinHash: '',
      biometricEnabled: false,
    );
    isLocked = false;
    _persist();
    notifyListeners();
  }

  bool verifyPin(String pin) =>
      settings.pinHash.isNotEmpty && hashPin(pin) == settings.pinHash;

  void unlock() {
    isLocked = false;
    notifyListeners();
  }

  // --- Google Drive Cloud Backup ---
  Future<void> signInGoogle() async {
    final acc = await backupService.signInWithGoogle();
    if (acc != null) {
      googleAccount = acc;
      syncState = 'pending';
      await _persist();
      notifyListeners();
    }
  }

  Future<void> signOutGoogle() async {
    await backupService.signOutGoogle();
    googleAccount = null;
    syncState = 'local';
    await _persist();
    notifyListeners();
  }

  Future<CloudSnapshot> backupNow() async {
    syncState = 'syncing';
    notifyListeners();
    try {
      final json = exportBackupJson();
      await backupService.saveLocalBackupFile(json);
      final snap = await backupService.uploadToDriveAppData(
        jsonPayload: json,
        cashCount: transactions.length,
        bakiCount: bakiList.length,
        payoutCount: totalPayoutEntries,
      );
      snapshots.insert(0, snap);
      if (snapshots.length > 10) snapshots = snapshots.sublist(0, 10);
      lastBackupLabel = snap.label;
      syncState = 'synced';
      await _persist();
      notifyListeners();
      return snap;
    } catch (e) {
      syncState = googleAccount != null ? 'pending' : 'local';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> restoreFromDrive() async {
    final json = await backupService.downloadFromDriveAppData();
    applyBackupJson(json, markSynced: true);
  }

  /// Wipes ALL in-app financial records, snapshots, cached files, sign-in state & PIN to ৳0.
  Future<void> resetAppData() async {
    _resetRecordsToEmpty(clearAccount: true);
    await backupService.signOutGoogle();
    await backupService.deleteAllLocalCachedFiles();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _persist();
    notifyListeners();
  }

  /// Safe Shunting-Yard expression evaluator (+, -, ×, ÷, decimals).
  static double evaluateExpression(String raw) {
    final normalized = raw
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll(RegExp(r'\s+'), '');
    final matches = RegExp(r'(\d+(?:\.\d+)?|\.\d+|[+\-*/])')
        .allMatches(normalized)
        .map((m) => m.group(0)!)
        .toList();
    if (matches.isEmpty) return 0;

    final values = <double>[];
    final ops = <String>[];

    int prec(String op) => (op == '*' || op == '/') ? 2 : 1;

    void applyOp() {
      if (ops.isEmpty || values.isEmpty) return;
      final op = ops.removeLast();
      final b = values.removeLast();
      if (values.isEmpty) {
        values.add(b);
        return;
      }
      final a = values.removeLast();
      switch (op) {
        case '+':
          values.add(a + b);
        case '-':
          values.add(a - b);
        case '*':
          values.add(a * b);
        case '/':
          values.add(b == 0 ? 0 : a / b);
      }
    }

    var expectNum = true;
    for (final tok in matches) {
      if (RegExp(r'^[+\-*/]$').hasMatch(tok)) {
        if (expectNum) {
          if (tok == '-') values.add(0);
          continue;
        }
        while (ops.isNotEmpty && prec(ops.last) >= prec(tok)) {
          applyOp();
        }
        ops.add(tok);
        expectNum = true;
      } else {
        values.add(double.tryParse(tok) ?? 0);
        expectNum = false;
      }
    }
    while (ops.isNotEmpty) {
      applyOp();
    }
    if (values.isEmpty || !values.last.isFinite) return 0;
    return (values.last * 100).roundToDouble() / 100;
  }
}
