import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/currencies.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import 'brush_frame.dart';
import 'brush_icons.dart';

/// Interactive 4-step onboarding tutorial with one-tap Skip (`specs.md §5.7`).
class TutorialOverlay extends ConsumerStatefulWidget {
  const TutorialOverlay({super.key, required this.onNavigateWindow});

  final ValueChanged<int> onNavigateWindow;

  @override
  ConsumerState<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends ConsumerState<TutorialOverlay> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        final canAffordStrike =
            c.gold >=
            BaseStatType.strike.costForLevel(
              c.baseStatLevels[BaseStatType.strike] ?? 0,
            );
        return (
          c.tutorialCompleted,
          c.tickCount > 0,
          c.baseStatLevels,
          c.equippedArtifacts,
          c.artifactBag,
          canAffordStrike,
        );
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);

    final (title, body, ctaLabel, ctaIcon, action) = switch (_step) {
      0 => (
        'STEP 1/4: FIRST BRUSH STROKE',
        'Combat runs automatically at 20 Hz. Floating damage numbers appear '
            'directly on enemies, and defeated foes flash red and fade.',
        'NEXT: BASE STATS',
        BrushIconType.sword,
        () => setState(() => _step = 1),
      ),
      1 => (
        'STEP 2/4: GOLD & CLASS SPECIALTY',
        'Gold upgrades universal Base Stats (and Path level-ups permanently '
            'grow Base Stats too). Your active Path material upgrades its specialty.',
        combat.gold >=
                BaseStatType.strike.costForLevel(
                  combat.baseStatLevels[BaseStatType.strike] ?? 0,
                )
            ? 'UPGRADE BASE STRIKE'
            : 'NEXT: EQUIPMENT',
        BrushIconType.gold,
        () {
          final currentLvl = combat.baseStatLevels[BaseStatType.strike] ?? 0;
          final cost = BaseStatType.strike.costForLevel(currentLvl);
          if (combat.gold >= cost) {
            controller.upgradeBaseStat(BaseStatType.strike);
          }
          widget.onNavigateWindow(0);
          setState(() => _step = 2);
        },
      ),
      2 => (
        'STEP 3/4: 5-PIECE CLASS ARTIFACTS',
        'Defeated enemies drop 5-piece artifact sets across 10 rarities '
            '(ROYGBIV → White → Black → Rainbow). Claim & equip your starter blade!',
        'CLAIM & EQUIP BLADE',
        BrushIconType.artifact,
        () {
          controller.grantTutorialStarterArtifact();
          controller.equipArtifact('tutorial_starter_weapon');
          widget.onNavigateWindow(1);
          setState(() => _step = 3);
        },
      ),
      _ => (
        'STEP 4/4: SEGREGATED WINDOWS',
        'Switch between Upgrades, Equipment, Sockets (F100–F500), Paths, '
            'Wardrobe, and Player Stats below. Settings lives on the top right.',
        'BEGIN JOURNEY',
        BrushIconType.play,
        () => controller.completeTutorial(),
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: DryBrushFrame(
        borderColor: colors.inkPrimary,
        backgroundColor: colors.canvasBg,
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.inkPrimary,
                    ),
                  ),
                ),
                BrushButton(
                  label: 'SKIP',
                  icon: BrushIconType.skip,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  onPressed: () => controller.completeTutorial(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(body, style: TextStyle(fontSize: 12, color: colors.inkBody)),
            const SizedBox(height: 8),
            BrushButton(
              label: ctaLabel,
              icon: ctaIcon,
              isPrimary: true,
              onPressed: action,
            ),
          ],
        ),
      ),
    );
  }
}
