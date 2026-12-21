import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  final KhataStore store;

  const SettingsScreen({super.key, required this.store});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showSetPinDialog(BuildContext context) {
    final pinCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('setPin')),
        content: TextField(
          controller: pinCtrl,
          maxLength: 4,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: '4 digits'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final pin = pinCtrl.text.trim();
              if (pin.length != 4 || int.tryParse(pin) == null) return;
              store.enablePin(pin);
              Navigator.of(ctx).pop();
              _toast(context, '4-Digit PIN enabled.');
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  void _showAddKhataDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('addKhata')),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: store.t('title')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              store.addKhata(ctrl.text);
              Navigator.of(ctx).pop();
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  void _showImportJsonDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('jsonImport')),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(hintText: '{ ... }'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              try {
                store.applyBackupJson(ctrl.text.trim(), markSynced: false);
                Navigator.of(ctx).pop();
                _toast(context, 'Backup restored cleanly.');
              } catch (_) {
                _toast(context, 'Invalid JSON backup payload.');
              }
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('resetConfirmTitle')),
        content: Text(store.t('resetConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(store.t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.expenseRed,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await store.resetAppData();
              if (!context.mounted) return;
              _toast(context, store.t('resetDone'));
            },
            child: Text(store.t('resetConfirmAction')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.settings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          store.t('settingsTitle'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),

        // 1. APPEARANCE & THEME
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.t('appearance'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Row(
                children: ['dark', 'light', 'amoled'].map((mode) {
                  final active = s.theme == mode && !s.followSystem;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChip(
                        label: Text(mode.toUpperCase()),
                        selected: active,
                        onSelected: (_) => store.updateSettings(
                          s.copyWith(theme: mode, followSystem: false),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(store.t('followSystem')),
                value: s.followSystem,
                onChanged: (v) =>
                    store.updateSettings(s.copyWith(followSystem: v)),
              ),
              const SizedBox(height: 4),
              Text(
                store.t('accentColor'),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: AppTheme.accents.entries.map((entry) {
                  final selected = s.accent == entry.key;
                  return InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => store.updateSettings(
                      s.copyWith(accent: entry.key),
                    ),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: entry.value,
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(store.t('language')),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('EN')),
                      ButtonSegment(value: 'bn', label: Text('বাংলা')),
                    ],
                    selected: {s.lang},
                    onSelectionChanged: (v) =>
                        store.updateSettings(s.copyWith(lang: v.first)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: s.layout,
                decoration: InputDecoration(labelText: store.t('homeLayout')),
                items: const [
                  DropdownMenuItem(value: 'bento', child: Text('Fintech Bento')),
                  DropdownMenuItem(value: 'ledger', child: Text('Khata Ledger')),
                  DropdownMenuItem(
                    value: 'calc',
                    child: Text('Calculator First'),
                  ),
                  DropdownMenuItem(
                    value: 'multi',
                    child: Text('Multi-Khata Deck'),
                  ),
                ],
                onChanged: (v) => store.updateSettings(
                  s.copyWith(layout: v ?? 'bento'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. SECURITY
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.t('security'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(store.t('pinLock')),
                value: s.pinEnabled,
                onChanged: (v) {
                  if (v) {
                    _showSetPinDialog(context);
                  } else {
                    store.disablePin();
                  }
                },
              ),
              if (s.pinEnabled)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => _showSetPinDialog(context),
                    child: Text(store.t('changePin')),
                  ),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(store.t('biometric')),
                value: s.biometricEnabled,
                onChanged: s.pinEnabled
                    ? (v) => store.updateSettings(
                          s.copyWith(biometricEnabled: v),
                        )
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. GOOGLE DRIVE CLOUD BACKUP
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                store.t('cloudBackup'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (store.googleAccount == null)
                FilledButton.icon(
                  onPressed: () async {
                    try {
                      await store.signInGoogle();
                    } catch (e) {
                      if (!context.mounted) return;
                      _toast(
                        context,
                        'Google Sign-In requires OAuth SHA-1 setup in Google Cloud Console.',
                      );
                    }
                  },
                  icon: const Icon(Icons.account_circle_rounded),
                  label: Text(store.t('signInGoogle')),
                )
              else ...[
                Text(
                  store.googleAccount!.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${store.googleAccount!.email} • ${store.t('lastBackup')}: ${store.lastBackupLabel}',
                  style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          try {
                            await store.backupNow();
                            if (!context.mounted) return;
                            _toast(context, 'Backup uploaded to Drive.');
                          } catch (e) {
                            if (!context.mounted) return;
                            _toast(context, 'Backup failed: $e');
                          }
                        },
                        child: Text(store.t('backupNow')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          try {
                            await store.restoreFromDrive();
                            if (!context.mounted) return;
                            _toast(context, 'Restored from Drive.');
                          } catch (e) {
                            if (!context.mounted) return;
                            _toast(context, 'Restore failed: $e');
                          }
                        },
                        child: Text(store.t('restoreDrive')),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(store.t('autoBackup')),
                  value: s.autoBackup,
                  onChanged: (v) =>
                      store.updateSettings(s.copyWith(autoBackup: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(store.t('wifiOnly')),
                  value: s.wifiOnly,
                  onChanged: (v) =>
                      store.updateSettings(s.copyWith(wifiOnly: v)),
                ),
                TextButton.icon(
                  onPressed: () => store.signOutGoogle(),
                  icon: const Icon(Icons.logout_rounded, size: 16),
                  label: Text(store.t('signOut')),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4. MULTI-KHATA MANAGER
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    store.t('khataBooks'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () => _showAddKhataDialog(context),
                    child: Text(store.t('addKhata')),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                children: store.khatas
                    .map(
                      (k) => ChoiceChip(
                        label: Text(k),
                        selected: s.activeKhata == k,
                        onSelected: (_) => store.setActiveKhata(k),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 5. LOCAL DATA & CLEAN RESET
        KhataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                store.t('localData'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.picture_as_pdf_rounded),
                title: Text(store.t('pdfStatement')),
                onTap: () => PdfService.exportMonthlyStatement(store),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.download_rounded),
                title: Text(store.t('jsonExport')),
                onTap: () => store.backupService
                    .shareJsonBackup(store.exportBackupJson()),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restore_rounded),
                title: Text(store.t('jsonImport')),
                onTap: () => _showImportJsonDialog(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.restart_alt_rounded,
                  color: AppTheme.expenseRed,
                ),
                title: Text(
                  store.t('resetData'),
                  style: const TextStyle(color: AppTheme.expenseRed),
                ),
                subtitle: Text(
                  store.t('resetSubtitle'),
                  style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
                onTap: () => _showResetConfirmDialog(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
