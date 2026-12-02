import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/aspilos_colors.dart';
import 'theme/aspilos_theme.dart';

void main() {
  runApp(const ProviderScope(child: AspilosApp()));
}

class AspilosApp extends StatelessWidget {
  const AspilosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ÁSPILOS',
      debugShowCheckedModeBanner: false,
      theme: buildAspilosTheme(brightness: Brightness.light),
      darkTheme: buildAspilosTheme(brightness: Brightness.dark),
      themeMode: ThemeMode.light,
      home: const AspilosBootstrapScreen(),
    );
  }
}

class AspilosBootstrapScreen extends StatelessWidget {
  const AspilosBootstrapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    return Scaffold(
      backgroundColor: colors.canvasBg,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ÁSPILOS',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 5,
                  color: colors.inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'FLOOR 1 • WARRIOR LV. 1',
                style: TextStyle(fontSize: 13, color: colors.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
