import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/training.dart';
import '../../state/game_controller.dart';
import 'brush_frame.dart';

final _reports = NotifierProvider<_Reports, List<TrainingReport>>(_Reports.new);

class _Reports extends Notifier<List<TrainingReport>> {
  @override
  List<TrainingReport> build() => const [];
  void add(TrainingReport report) => state = [report, ...state.take(1)];
}

class TrainingPanel extends ConsumerStatefulWidget {
  const TrainingPanel({super.key});
  @override
  ConsumerState<TrainingPanel> createState() => _TrainingPanelState();
}

class _TrainingPanelState extends ConsumerState<TrainingPanel> {
  bool busy = false;
  Future<void> run(int seconds) async {
    setState(() => busy = true);
    try {
      final result = await compute(train, (
        ref.read(gameControllerProvider).combat,
        seconds,
      ));
      if (mounted) {
        ref.read(_reports.notifier).add(result);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(_reports);
    final result = history.firstOrNull;
    final previous = history.skip(1).firstOrNull;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: const Text(
        'TRAINING DUMMY',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
      children: [
        const Text(
          'Simulate an unarmored target with fresh cooldowns. No rewards.',
          style: TextStyle(fontSize: 12),
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final t in [10, 30, 60])
              BrushButton(
                label: '${t}s',
                onPressed: busy ? null : () => run(t),
              ),
          ],
        ),
        if (busy) const LinearProgressIndicator(),
        if (result != null) ...[
          Text(
            '${result.path} · ${result.seconds}s · ${result.dps.formatCompact()} DPS',
          ),
          for (final entry in result.damage.entries)
            ListTile(
              dense: true,
              title: Text(entry.key),
              subtitle: LinearProgressIndicator(
                value: entry.value.ratioTo(result.total).clamp(0.0, 1.0),
              ),
              trailing: Text(entry.value.formatCompact()),
            ),
          if (previous != null)
            Text(
              'Previous · ${previous.path} · ${previous.seconds}s · ${previous.dps.formatCompact()} DPS',
            ),
        ],
      ],
    );
  }
}
