# Khata Pro (খাতা) — Clean Flutter Build

All-in-one daily Cash & Expense (খাতা) mobile application built with Flutter 3.50 / Dart 3.14 and standalone `package:material_ui/material_ui.dart`.

## Clean In-App Data Guarantee
- Starts strictly at **৳0** with **zero demo transactions, zero fake recipients, zero fake baki items, and zero cached snapshots**.
- **Reset App Data (৳0)** in Settings permanently clears all financial lists, local snapshots, Google Sign-In state, cached local backup JSON files, temporary PDFs, and `SharedPreferences`.
- No hardcoded PIN — choose your own 4-digit PIN when enabling App Lock.

## Features
- **4 Switchable Home Layouts:** Fintech Bento Hub, Digital Khata Ledger, Quick-Log Calculator First, Multi-Khata Command Deck.
- **People Payouts / প্রদান খাতা (Not Baki):** Direct payments directory, Bulk Pay, history sheet, deduct-from-cash toggle, and individual PDF slip export.
- **Baki / Udhar Ledger:** Receivable (পাবো) & Payable (দেবো) credit tracking kept strictly separate from payouts.
- **Analytics & Finance:** Custom donut chart, Monthly Budgets, Savings Goals, and Recurring Bills with full Add/Delete support from ৳0.
- **In-App Settings:** Dark / Light / AMOLED themes, Follow System Theme, 4 accent colors, live EN / বাংলা switcher, 4-digit PIN + Biometrics.
- **Google Drive AppData Backup:** Real `google_sign_in` v7 + Drive v3 `appDataFolder` REST backup/restore (zero mock accounts).
- **Automated Android APK CI:** Push to `main` to run tests and download `app-release.apk` from GitHub Actions Artifacts.
