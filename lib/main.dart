import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'screens/pin_lock_screen.dart';
import 'services/khata_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = KhataStore();
  await store.load();
  runApp(KhataApp(store: store));
}

class KhataApp extends StatelessWidget {
  final KhataStore store;

  const KhataApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = store.settings;
        final themeMode = s.followSystem
            ? ThemeMode.system
            : (s.theme == 'light' ? ThemeMode.light : ThemeMode.dark);
        final darkModeKey = s.theme == 'amoled' ? 'amoled' : 'dark';

        return MaterialApp(
          title: 'Khata Pro',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: AppTheme.build(
            mode: 'light',
            accentKey: s.accent,
            brightness: Brightness.light,
          ),
          darkTheme: AppTheme.build(
            mode: darkModeKey,
            accentKey: s.accent,
            brightness: Brightness.dark,
          ),
          home: store.isLocked
              ? PinLockScreen(store: store)
              : HomeShell(store: store),
        );
      },
    );
  }
}
