import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../home_screen.dart';
import '../widgets/brush_frame.dart';

/// Sumi-e startup loading screen hydrating Drift + offline progression before
/// revealing [AspilosHomeScreen] (`specs.md §5.7`).
class AspilosLoadingScreen extends ConsumerStatefulWidget {
  const AspilosLoadingScreen({super.key});

  @override
  ConsumerState<AspilosLoadingScreen> createState() =>
      _AspilosLoadingScreenState();
}

class _AspilosLoadingScreenState extends ConsumerState<AspilosLoadingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(gameControllerProvider);
      if (!state.isLoaded) {
        unawaited(ref.read(gameControllerProvider.notifier).initialize());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final isLoaded = ref.watch(
      gameControllerProvider.select((s) => s.isLoaded),
    );
    if (isLoaded) {
      return const AspilosHomeScreen();
    }

    return Scaffold(
      backgroundColor: colors.canvasBg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/branding/splash_mark.png',
                    width: 140,
                    height: 140,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'ÁSPILOS',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 6,
                      color: colors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PREPARING PARCHMENT & INK...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: colors.inkMuted),
                  ),
                  const SizedBox(height: 16),
                  DryBrushFrame(
                    padding: const EdgeInsets.all(6),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      backgroundColor: colors.surfaceRecessed,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colors.inkPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
