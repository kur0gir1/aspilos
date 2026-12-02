import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/app_database.dart';
import 'state/game_controller.dart';
import 'theme/aspilos_theme.dart';
import 'ui/home_screen.dart';
import 'ui/screens/loading_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.openLocal();
  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: const AspilosApp(),
    ),
  );
}

class AspilosApp extends ConsumerWidget {
  const AspilosApp({super.key});

  ThemeMode _resolveThemeMode(String raw) {
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeRaw = ref.watch(
      gameControllerProvider.select((s) => s.combat.themeMode),
    );
    final skipLoading = ref.watch(skipLoadingScreenProvider);

    return MaterialApp(
      title: 'ÁSPILOS',
      debugShowCheckedModeBanner: false,
      theme: buildAspilosTheme(brightness: Brightness.light),
      darkTheme: buildAspilosTheme(brightness: Brightness.dark),
      themeMode: _resolveThemeMode(themeModeRaw),
      home: skipLoading
          ? const AspilosHomeScreen()
          : const AspilosLoadingScreen(),
    );
  }
}
