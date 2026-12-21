import 'package:material_ui/material_ui.dart';

class KhataTransaction {
  final String id;
  final String title;
  final String category;
  final String khata;
  final String method;
  final String type; // 'in' | 'out'
  final double amount;
  final String date;

  const KhataTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.khata,
    required this.method,
    required this.type,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'khata': khata,
        'method': method,
        'type': type,
        'amount': amount,
        'date': date,
      };

  factory KhataTransaction.fromJson(Map<String, dynamic> json) =>
      KhataTransaction(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? 'Expense',
        khata: json['khata'] as String? ?? 'Personal',
        method: json['method'] as String? ?? 'Cash',
        type: json['type'] as String? ?? 'out',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        date: json['date'] as String? ?? '',
      );
}

class PayoutEntry {
  final String id;
  final String date;
  final double amount;
  final String purpose;
  final String method;
  final String khata;

  const PayoutEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.purpose,
    required this.method,
    required this.khata,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'amount': amount,
        'purpose': purpose,
        'method': method,
        'khata': khata,
      };

  factory PayoutEntry.fromJson(Map<String, dynamic> json) => PayoutEntry(
        id: json['id'] as String? ?? '',
        date: json['date'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        purpose: json['purpose'] as String? ?? '',
        method: json['method'] as String? ?? 'Cash',
        khata: json['khata'] as String? ?? 'Personal',
      );
}

class PayoutRecipient {
  final String id;
  final String name;
  final String category;
  final int colorHex;
  final List<PayoutEntry> entries;

  const PayoutRecipient({
    required this.id,
    required this.name,
    required this.category,
    required this.colorHex,
    required this.entries,
  });

  double get total => entries.fold(0, (s, e) => s + e.amount);

  PayoutEntry? get lastEntry {
    if (entries.isEmpty) return null;
    final copy = [...entries]..sort((a, b) => b.date.compareTo(a.date));
    return copy.first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'.toUpperCase();
  }

  PayoutRecipient copyWith({
    String? name,
    String? category,
    List<PayoutEntry>? entries,
  }) =>
      PayoutRecipient(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        colorHex: colorHex,
        entries: entries ?? this.entries,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'colorHex': colorHex,
        'entries': entries.map((e) => e.toJson()).toList(),
      };

  factory PayoutRecipient.fromJson(Map<String, dynamic> json) =>
      PayoutRecipient(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        category: json['category'] as String? ?? 'Other',
        colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFFF59E0B,
        entries: ((json['entries'] as List<dynamic>?) ?? [])
            .map((e) => PayoutEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class BakiRecord {
  final String id;
  final String name;
  final String type; // 'pabo' | 'debo'
  final double amount;
  final String note;
  final String date;

  const BakiRecord({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'amount': amount,
        'note': note,
        'date': date,
      };

  factory BakiRecord.fromJson(Map<String, dynamic> json) => BakiRecord(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        type: json['type'] as String? ?? 'pabo',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        note: json['note'] as String? ?? '',
        date: json['date'] as String? ?? '',
      );
}

class BudgetItem {
  final String id;
  final String category;
  final double limit;

  const BudgetItem({
    required this.id,
    required this.category,
    required this.limit,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'limit': limit,
      };

  factory BudgetItem.fromJson(Map<String, dynamic> json) => BudgetItem(
        id: json['id'] as String? ?? '',
        category: json['category'] as String? ?? 'Expense',
        limit: (json['limit'] as num?)?.toDouble() ?? 0,
      );
}

class SavingsGoal {
  final String id;
  final String title;
  final double target;
  final double saved;

  const SavingsGoal({
    required this.id,
    required this.title,
    required this.target,
    required this.saved,
  });

  SavingsGoal copyWith({double? saved}) => SavingsGoal(
        id: id,
        title: title,
        target: target,
        saved: saved ?? this.saved,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'target': target,
        'saved': saved,
      };

  factory SavingsGoal.fromJson(Map<String, dynamic> json) => SavingsGoal(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        target: (json['target'] as num?)?.toDouble() ?? 0,
        saved: (json['saved'] as num?)?.toDouble() ?? 0,
      );
}

class RecurringBill {
  final String id;
  final String title;
  final double amount;
  final int dueDay;
  final bool paidThisMonth;

  const RecurringBill({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDay,
    required this.paidThisMonth,
  });

  RecurringBill copyWith({bool? paidThisMonth}) => RecurringBill(
        id: id,
        title: title,
        amount: amount,
        dueDay: dueDay,
        paidThisMonth: paidThisMonth ?? this.paidThisMonth,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'dueDay': dueDay,
        'paidThisMonth': paidThisMonth,
      };

  factory RecurringBill.fromJson(Map<String, dynamic> json) => RecurringBill(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        dueDay: (json['dueDay'] as num?)?.toInt() ?? 1,
        paidThisMonth: json['paidThisMonth'] as bool? ?? false,
      );
}

class CloudSnapshot {
  final String id;
  final String label;
  final int sizeKb;
  final int cashCount;
  final int bakiCount;
  final int payoutCount;
  final String provider;
  final String checksum;

  const CloudSnapshot({
    required this.id,
    required this.label,
    required this.sizeKb,
    required this.cashCount,
    required this.bakiCount,
    required this.payoutCount,
    required this.provider,
    required this.checksum,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'sizeKb': sizeKb,
        'cashCount': cashCount,
        'bakiCount': bakiCount,
        'payoutCount': payoutCount,
        'provider': provider,
        'checksum': checksum,
      };

  factory CloudSnapshot.fromJson(Map<String, dynamic> json) => CloudSnapshot(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        sizeKb: (json['sizeKb'] as num?)?.toInt() ?? 0,
        cashCount: (json['cashCount'] as num?)?.toInt() ?? 0,
        bakiCount: (json['bakiCount'] as num?)?.toInt() ?? 0,
        payoutCount: (json['payoutCount'] as num?)?.toInt() ?? 0,
        provider: json['provider'] as String? ?? 'drive',
        checksum: json['checksum'] as String? ?? '',
      );
}

class GoogleAccountInfo {
  final String name;
  final String email;
  final String? photoUrl;

  const GoogleAccountInfo({
    required this.name,
    required this.email,
    this.photoUrl,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
      };

  factory GoogleAccountInfo.fromJson(Map<String, dynamic> json) =>
      GoogleAccountInfo(
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        photoUrl: json['photoUrl'] as String?,
      );
}

class AppSettings {
  final String theme; // 'dark' | 'light' | 'amoled'
  final bool followSystem;
  final String accent; // 'emerald' | 'blue' | 'violet' | 'amber'
  final String lang; // 'en' | 'bn'
  final String layout; // 'bento' | 'ledger' | 'calc' | 'multi'
  final String activeKhata;
  final bool pinEnabled;
  final bool biometricEnabled;
  final String pinHash;
  final bool autoBackup;
  final bool wifiOnly;

  const AppSettings({
    this.theme = 'dark',
    this.followSystem = false,
    this.accent = 'emerald',
    this.lang = 'en',
    this.layout = 'bento',
    this.activeKhata = 'Personal',
    this.pinEnabled = false,
    this.biometricEnabled = false,
    this.pinHash = '',
    this.autoBackup = false,
    this.wifiOnly = true,
  });

  AppSettings copyWith({
    String? theme,
    bool? followSystem,
    String? accent,
    String? lang,
    String? layout,
    String? activeKhata,
    bool? pinEnabled,
    bool? biometricEnabled,
    String? pinHash,
    bool? autoBackup,
    bool? wifiOnly,
  }) =>
      AppSettings(
        theme: theme ?? this.theme,
        followSystem: followSystem ?? this.followSystem,
        accent: accent ?? this.accent,
        lang: lang ?? this.lang,
        layout: layout ?? this.layout,
        activeKhata: activeKhata ?? this.activeKhata,
        pinEnabled: pinEnabled ?? this.pinEnabled,
        biometricEnabled: biometricEnabled ?? this.biometricEnabled,
        pinHash: pinHash ?? this.pinHash,
        autoBackup: autoBackup ?? this.autoBackup,
        wifiOnly: wifiOnly ?? this.wifiOnly,
      );

  Map<String, dynamic> toJson() => {
        'theme': theme,
        'followSystem': followSystem,
        'accent': accent,
        'lang': lang,
        'layout': layout,
        'activeKhata': activeKhata,
        'pinEnabled': pinEnabled,
        'biometricEnabled': biometricEnabled,
        'pinHash': pinHash,
        'autoBackup': autoBackup,
        'wifiOnly': wifiOnly,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        theme: json['theme'] as String? ?? 'dark',
        followSystem: json['followSystem'] as bool? ?? false,
        accent: json['accent'] as String? ?? 'emerald',
        lang: json['lang'] as String? ?? 'en',
        layout: json['layout'] as String? ?? 'bento',
        activeKhata: json['activeKhata'] as String? ?? 'Personal',
        pinEnabled: json['pinEnabled'] as bool? ?? false,
        biometricEnabled: json['biometricEnabled'] as bool? ?? false,
        pinHash: json['pinHash'] as String? ?? '',
        autoBackup: json['autoBackup'] as bool? ?? false,
        wifiOnly: json['wifiOnly'] as bool? ?? true,
      );
}
