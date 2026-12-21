import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../widgets/calculator_sheet.dart';
import '../widgets/common_widgets.dart';
import 'analytics_screen.dart';
import 'baki_screen.dart';
import 'home_dashboard_screen.dart';
import 'payouts_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  final KhataStore store;

  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final screens = [
      HomeDashboardScreen(
        store: store,
        onNavigateTab: (idx) => setState(() => _index = idx),
      ),
      PayoutsScreen(store: store),
      BakiScreen(store: store),
      AnalyticsScreen(store: store),
      SettingsScreen(store: store),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          store.t('appName'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          CloudStatusBadge(
            store: store,
            onTap: () => setState(() => _index = 4),
          ),
          IconButton(
            tooltip: store.t('quickCalc'),
            onPressed: () => showQuickCalculatorSheet(context, store),
            icon: const Icon(Icons.calculate_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: store.t('navHome'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.groups_outlined),
            selectedIcon: const Icon(Icons.groups_rounded),
            label: store.t('navPayouts'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: store.t('navBaki'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: const Icon(Icons.pie_chart_rounded),
            label: store.t('navAnalytics'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: store.t('navSettings'),
          ),
        ],
      ),
    );
  }
}
