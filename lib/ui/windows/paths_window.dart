import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/bignum.dart';
import '../../domain/combat_engine.dart';
import '../../domain/formulas.dart';
import '../../domain/path_catalog.dart';
import '../../domain/path_id.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Window 4: All 6 Launch Paths, Mastery Ledger, and free Path switching.
class PathsWindow extends ConsumerWidget {
  const PathsWindow({super.key});

  BrushIconType _iconForPath(PathId path) {
    return switch (path) {
      PathId.warrior => BrushIconType.sword,
      PathId.mage => BrushIconType.orbs,
      PathId.rogue => BrushIconType.dagger,
      PathId.scribe => BrushIconType.quill,
      PathId.cook => BrushIconType.cleaver,
      PathId.blacksmith => BrushIconType.anvil,
      PathId.archer => BrushIconType.dagger,
      PathId.monk => BrushIconType.flame,
      PathId.alchemist => BrushIconType.dust,
      PathId.puppeteer => BrushIconType.scroll,
      PathId.merchant => BrushIconType.gold,
      PathId.astronomer => BrushIconType.socket,
      PathId.musashi => BrushIconType.sword,
      PathId.arthur => BrushIconType.boss,
      PathId.sunWukong => BrushIconType.flame,
      PathId.joan => BrushIconType.scroll,
      PathId.nezha => BrushIconType.flame,
      PathId.gilgamesh => BrushIconType.gold,
      PathId.susanoo => BrushIconType.sword,
      PathId.anubis => BrushIconType.boss,
      PathId.athena => BrushIconType.scroll,
      PathId.cuChulainn => BrushIconType.dagger,
      PathId.tesla => BrushIconType.flame,
      PathId.daVinci => BrushIconType.quill,
      PathId.simoHayha => BrushIconType.dagger,
      PathId.bruceLee => BrushIconType.flame,
      PathId.huaMulan => BrushIconType.sword,
      PathId.genghisKhan => BrushIconType.dagger,
      PathId.mahoraga => BrushIconType.socket,
      PathId.sukuna => BrushIconType.cleaver,
      PathId.gojo => BrushIconType.orbs,
      PathId.nanami => BrushIconType.cleaver,
      PathId.frieren => BrushIconType.orbs,
      PathId.stark => BrushIconType.sword,
      PathId.himmel => BrushIconType.sword,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (
          c.activePath,
          c.paths,
          c.materials,
          c.hapticsEnabled,
          c.skillCooldownRemaining,
        );
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final activeBurstInfo = CombatEngine.activeBurstSkillInfo(combat);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PATHS & MASTERY LEDGER (${combat.masteredCount}/${PathId.values.length} MASTERED)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          for (final pathId in PathId.values) ...[
            _PathCard(
              pathId: pathId,
              iconType: _iconForPath(pathId),
              spec: kPathCatalog[pathId]!,
              progress: combat.paths[pathId]!,
              materialStock: combat.materials[pathId.materialId] ?? BigNum.zero,
              isActive: combat.activePath == pathId,
              activeBurstInfo: combat.activePath == pathId
                  ? activeBurstInfo
                  : null,
              onSelect: () {
                if (combat.hapticsEnabled) {
                  HapticFeedback.selectionClick();
                }
                controller.switchPath(pathId);
              },
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({
    required this.pathId,
    required this.iconType,
    required this.spec,
    required this.progress,
    required this.materialStock,
    required this.isActive,
    required this.onSelect,
    this.activeBurstInfo,
  });

  final PathId pathId;
  final BrushIconType iconType;
  final PathSpec spec;
  final dynamic progress;
  final BigNum materialStock;
  final bool isActive;
  final ({String name, double totalCooldownSeconds, double remainingSeconds})?
  activeBurstInfo;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final pathColor = colors.pathColorFor(pathId);
    final bool isUnlocked = progress.isUnlocked as bool;
    final int cLevel = progress.constellationLevel as int;
    final statusText = !isUnlocked
        ? 'MYTH · SUMMON TO UNLOCK'
        : (isActive
              ? 'ACTIVE'
              : (progress.isMastered
                    ? 'MASTERED'
                    : (progress.level > 1 || progress.statLevel > 0
                          ? 'IN PROGRESS'
                          : 'UNTOUCHED')));

    return MergeSemantics(
      child: InkWell(
        onTap: isUnlocked ? onSelect : null,
        child: DryBrushFrame(
          isSelected: isActive,
          borderColor: isActive ? pathColor : null,
          backgroundColor: isActive ? colors.surfaceRecessed : colors.canvasBg,
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrushIcon(
                type: isUnlocked ? iconType : BrushIconType.lock,
                size: 22,
                color: isUnlocked ? pathColor : colors.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          pathId.displayName.toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isUnlocked ? pathColor : colors.inkMuted,
                          ),
                        ),
                        if (isUnlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            color: colors.surfaceRecessed,
                            child: Text(
                              'I$cLevel',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: pathColor,
                              ),
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          color: isActive
                              ? colors.inkPrimary
                              : colors.surfaceRecessed,
                          child: Text(
                            '[$statusText]',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? colors.onInkPrimary
                                  : (progress.isMastered
                                        ? colors.statusSuccess
                                        : colors.inkBody),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lv. ${progress.level}/$kMaxPathLevel • '
                      '${spec.statName} +${progress.statLevel}'
                      '${progress.isMastered ? ' [GLOBAL 100%]' : ''}',
                      style: TextStyle(fontSize: 11, color: colors.inkBody),
                    ),
                    Text(
                      '${pathId.materialName}: ${materialStock.formatCompact()} • '
                      'Skills: ${spec.unlockedSkillCount(progress.level)}/5 • '
                      'Ult: ${spec.ultimateName}',
                      style: TextStyle(fontSize: 11, color: colors.inkMuted),
                    ),
                    if (isActive) ...[
                      const SizedBox(height: 6),
                      for (final skill in spec.skills)
                        _SkillCooldownLine(
                          skill: skill,
                          unlocked: progress.level >= skill.unlockLevel,
                          burstInfo:
                              activeBurstInfo != null &&
                                  activeBurstInfo!.name == skill.name
                              ? activeBurstInfo
                              : null,
                          pathColor: pathColor,
                          colors: colors,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillCooldownLine extends StatelessWidget {
  const _SkillCooldownLine({
    required this.skill,
    required this.unlocked,
    required this.burstInfo,
    required this.pathColor,
    required this.colors,
  });

  final PathSkillSpec skill;
  final bool unlocked;
  final ({String name, double totalCooldownSeconds, double remainingSeconds})?
  burstInfo;
  final Color pathColor;
  final AspilosColors colors;

  @override
  Widget build(BuildContext context) {
    final cd = burstInfo;
    if (cd != null && unlocked) {
      final isReady = cd.remainingSeconds <= 0.05;
      final remainingFraction = cd.totalCooldownSeconds <= 0.0 || isReady
          ? 0.0
          : (cd.remainingSeconds / cd.totalCooldownSeconds).clamp(0.0, 1.0);
      return Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Stack(
          children: [
            if (remainingFraction > 0.0)
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: remainingFraction,
                  child: ColoredBox(color: pathColor.withValues(alpha: 0.22)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                '${isReady ? "[READY]" : "[${cd.remainingSeconds.toStringAsFixed(1)}s]"} '
                '${skill.name}: ${skill.description}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: colors.inkPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final statusTag = unlocked ? '[ON]' : '[Lv.${skill.unlockLevel}]';
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        '$statusTag ${skill.name}: ${skill.description}',
        style: TextStyle(
          fontSize: 10,
          color: unlocked ? colors.inkBody : colors.inkMuted,
        ),
      ),
    );
  }
}
