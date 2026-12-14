import 'package:material_ui/material_ui.dart';

import '../../domain/combat_state.dart';
import '../../domain/journal.dart';
import '../../theme/aspilos_colors.dart';
import '../canvas/chapter_landscape.dart';
import 'hanko_stamp.dart';

class LivingScroll extends StatelessWidget {
  const LivingScroll({super.key, required this.combat});
  final CombatState combat;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final unlocked = ((combat.highestFloor - 1) ~/ 100 + 1).clamp(
      1,
      landscapes.length,
    );
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(
        'THE LIVING SCROLL · $unlocked / ${landscapes.length}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: colors.inkPrimary,
        ),
      ),
      children: [
        for (final i in List.generate(unlocked, (n) => n))
          Semantics(
            label: landscapes[i],
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _Landscape(i, colors),
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'F${1 + i * 100}   ${landscapes[i]}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.inkPrimary,
                          ),
                        ),
                        const Spacer(),
                        if (combat.highestFloor > (i + 1) * 100)
                          Align(
                            alignment: Alignment.centerRight,
                            child: HankoStamp(
                              radical: combat.scribeProfile.hankoRadical,
                              size: 32,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          children: [
            for (final e in combat.paths.entries)
              if (e.value.isMastered)
                Text(
                  e.key.displayName,
                  style: TextStyle(
                    color: colors.pathColorFor(e.key),
                    fontWeight: FontWeight.bold,
                  ),
                ),
          ],
        ),
        Text(
          '${combat.scribeProfile.username} · F${combat.highestFloor}',
          style: TextStyle(color: colors.inkBody),
        ),
      ],
    );
  }
}

class _Landscape extends CustomPainter {
  const _Landscape(this.index, this.colors);
  final int index;
  final AspilosColors colors;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    paintChapter(
      canvas,
      size,
      index * 100 + 1,
      colors.inkPrimary,
      colors.statusDanger,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Landscape old) =>
      index != old.index || colors != old.colors;
}
