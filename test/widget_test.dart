import 'package:aspilos/main.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('boots ÁSPILOS parchment scaffold with measured theme tokens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: AspilosApp()));

    expect(find.text('ÁSPILOS'), findsOneWidget);
    final context = tester.element(find.text('ÁSPILOS'));
    final colors = Theme.of(context).extension<AspilosColors>();
    expect(colors, isNotNull);
    expect(colors!.canvasBg, const Color(0xFFF5F4F0));
    expect(colors.inkPrimary, const Color(0xFF000000));
  });
}
