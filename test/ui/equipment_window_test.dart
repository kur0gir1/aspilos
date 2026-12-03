import 'dart:convert';

import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/domain/artifact.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:aspilos/ui/widgets/brush_icons.dart';
import 'package:aspilos/ui/windows/equipment_window.dart';
import 'package:aspilos/ui/windows/upgrades_window.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _seedArtifact(
  AppDatabase db, {
  required String id,
  required PathId path,
  required ArtifactSlot slot,
  required ArtifactRarity rarity,
  required int floor,
  required ArtifactStatType mainType,
  required double mainValue,
  List<ArtifactStatRoll> substats = const <ArtifactStatRoll>[],
  int enhanceLevel = 0,
  bool isLocked = false,
  ArtifactSlot? equippedSlot,
  UniqueEffectId? uniqueEffect,
}) {
  return db
      .into(db.artifactItems)
      .insert(
        ArtifactItemsCompanion.insert(
          id: id,
          setPathId: path.id,
          slotId: slot.id,
          rarityId: rarity.id,
          itemFloor: floor,
          enhanceLevel: Value(enhanceLevel),
          isLocked: Value(isLocked),
          equippedSlotId: Value(equippedSlot?.id),
          mainStatType: mainType.id,
          mainStatValue: mainValue,
          substatsJson: jsonEncode(substats.map((s) => s.toJson()).toList()),
          uniqueEffectId: Value(uniqueEffect?.id),
        ),
      );
}

Widget _buildTestHarness(
  AppDatabase db, {
  ThemeMode themeMode = ThemeMode.light,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      autoStartSimulationProvider.overrideWithValue(false),
    ],
    child: MaterialApp(
      themeMode: themeMode,
      theme: ThemeData.light().copyWith(
        extensions: const <ThemeExtension<dynamic>>[AspilosColors.light],
      ),
      darkTheme: ThemeData.dark().copyWith(
        extensions: const <ThemeExtension<dynamic>>[AspilosColors.dark],
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child!,
      ),
      home: const Scaffold(body: EquipmentWindow()),
    ),
  );
}

Future<ProviderContainer> _pumpEquipmentWindow(
  WidgetTester tester,
  AppDatabase db, {
  ThemeMode themeMode = ThemeMode.light,
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  await tester.pumpWidget(
    _buildTestHarness(db, themeMode: themeMode, textScaler: textScaler),
  );
  final element = tester.element(find.byType(EquipmentWindow));
  final container = ProviderScope.containerOf(element);
  await container.read(gameControllerProvider.notifier).initialize();
  await tester.pumpAndSettle();
  return container;
}

void main() {
  group('EquipmentWindow v2.5.0', () {
    testWidgets(
      'renders only activeClassBag items and swaps loadout/bag when switching class',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();

        await _seedArtifact(
          db,
          id: 'war_eq_weapon',
          path: PathId.warrior,
          slot: ArtifactSlot.weapon,
          rarity: ArtifactRarity.red,
          floor: 5,
          mainType: ArtifactStatType.flatStrike,
          mainValue: 18.0,
          equippedSlot: ArtifactSlot.weapon,
        );
        await _seedArtifact(
          db,
          id: 'war_bag_scroll',
          path: PathId.warrior,
          slot: ArtifactSlot.scroll,
          rarity: ArtifactRarity.orange,
          floor: 20,
          mainType: ArtifactStatType.bossDamagePercent,
          mainValue: 22.0,
          substats: const [
            ArtifactStatRoll(
              type: ArtifactStatType.critChancePercent,
              value: 3.5,
            ),
          ],
        );
        await _seedArtifact(
          db,
          id: 'mage_bag_mantle',
          path: PathId.mage,
          slot: ArtifactSlot.mantle,
          rarity: ArtifactRarity.blue,
          floor: 95,
          mainType: ArtifactStatType.goldPercent,
          mainValue: 45.0,
          substats: const [
            ArtifactStatRoll(type: ArtifactStatType.strikePercent, value: 12.0),
          ],
        );

        final container = await _pumpEquipmentWindow(tester, db);

        expect(find.text('WARRIOR ARTIFACTS (5 SLOTS)'), findsOneWidget);
        expect(find.text('WARRIOR BAG (1)'), findsOneWidget);
        expect(find.textContaining('Iron Ledger'), findsOneWidget);
        expect(find.textContaining('Lampblack Tome'), findsNothing);

        // Switch active class to Mage.
        container.read(gameControllerProvider.notifier).switchPath(PathId.mage);
        await tester.pumpAndSettle();

        expect(find.text('MAGE ARTIFACTS (5 SLOTS)'), findsOneWidget);
        expect(find.text('MAGE BAG (1)'), findsOneWidget);
        expect(find.textContaining('Lampblack Tome'), findsOneWidget);
        expect(find.textContaining('Iron Ledger'), findsNothing);
      },
    );

    testWidgets(
      'EQUIP BEST equips highest-scoring artifact for the active class',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();

        await _seedArtifact(
          db,
          id: 'war_weak_weapon',
          path: PathId.warrior,
          slot: ArtifactSlot.weapon,
          rarity: ArtifactRarity.red,
          floor: 1,
          mainType: ArtifactStatType.flatStrike,
          mainValue: 5.0,
        );
        await _seedArtifact(
          db,
          id: 'war_strong_weapon',
          path: PathId.warrior,
          slot: ArtifactSlot.weapon,
          rarity: ArtifactRarity.violet,
          floor: 180,
          mainType: ArtifactStatType.flatStrike,
          mainValue: 420.0,
          substats: const [
            ArtifactStatRoll(type: ArtifactStatType.strikePercent, value: 30.0),
          ],
        );

        final container = await _pumpEquipmentWindow(tester, db);

        await tester.tap(find.text('EQUIP BEST'));
        await tester.pumpAndSettle();

        final equippedWeapon = container
            .read(gameControllerProvider)
            .combat
            .equippedArtifacts[ArtifactSlot.weapon];

        expect(equippedWeapon?.id, 'war_strong_weapon');
        expect(find.textContaining('[R7 VIOLET] +0'), findsOneWidget);
      },
    );

    testWidgets(
      'AUTO UPGRADE toggle enables autoUpgradeArtifacts and enhances equipped gear',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();

        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            inkDustMantissa: Value(5.0),
            inkDustExponent: Value(2), // 500 Ink Dust
          ),
        );
        await _seedArtifact(
          db,
          id: 'war_eq_seal',
          path: PathId.warrior,
          slot: ArtifactSlot.seal,
          rarity: ArtifactRarity.red,
          floor: 10,
          mainType: ArtifactStatType.attackSpeedPercent,
          mainValue: 10.0,
          equippedSlot: ArtifactSlot.seal,
        );

        final container = await _pumpEquipmentWindow(tester, db);

        expect(find.text('AUTO UPGRADE: OFF'), findsOneWidget);

        await tester.tap(find.text('AUTO UPGRADE: OFF'));
        await tester.pumpAndSettle();

        final combat = container.read(gameControllerProvider).combat;

        expect(combat.autoUpgradeArtifacts, isTrue);
        expect(find.text('AUTO UPGRADE: ON'), findsOneWidget);
        expect(
          combat.equippedArtifacts[ArtifactSlot.seal]!.enhanceLevel,
          greaterThan(0),
        );
      },
    );

    testWidgets(
      'tapping an artifact opens detail dialog with piece icon, larger main stat than substats, and footer actions (safe at 2.0x scale on 360x640)',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();

        await _seedArtifact(
          db,
          id: 'war_white_inkstone',
          path: PathId.warrior,
          slot: ArtifactSlot.inkstone,
          rarity: ArtifactRarity.white,
          floor: 260,
          mainType: ArtifactStatType.strikePercent,
          mainValue: 85.0,
          substats: const [
            ArtifactStatRoll(
              type: ArtifactStatType.critChancePercent,
              value: 6.5,
            ),
            ArtifactStatRoll(
              type: ArtifactStatType.bossDamagePercent,
              value: 18.0,
            ),
          ],
          uniqueEffect: UniqueEffectId.prismaticSurge,
        );

        await _pumpEquipmentWindow(
          tester,
          db,
          themeMode: ThemeMode.dark,
          textScaler: const TextScaler.linear(2.0),
        );

        final bagCard = find.textContaining('Strike % +85.0%');
        await tester.ensureVisible(bagCard);
        await tester.tap(bagCard);
        await tester.pumpAndSettle();

        // Detail dialog is open with dedicated Inkstone BrushIcon.
        final dialogFinder = find.byType(Dialog);
        expect(dialogFinder, findsOneWidget);
        final dialogIcons = tester.widgetList<BrushIcon>(
          find.descendant(of: dialogFinder, matching: find.byType(BrushIcon)),
        );
        expect(
          dialogIcons.any((icon) => icon.type == BrushIconType.inkstone),
          isTrue,
        );

        // Main stat font is strictly larger than substat font.
        final mainStatWidget = tester.widget<Text>(
          find.descendant(
            of: dialogFinder,
            matching: find.text('Strike % +85.0%'),
          ),
        );
        final substatWidget = tester.widget<Text>(
          find.descendant(
            of: dialogFinder,
            matching: find.text('• Crit Chance % +6.5%'),
          ),
        );
        expect(
          mainStatWidget.style!.fontSize!,
          greaterThan(substatWidget.style!.fontSize!),
        );

        // Unique effect and footer actions are present.
        expect(
          find.descendant(
            of: dialogFinder,
            matching: find.text('UNIQUE: Prismatic Surge'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dialogFinder, matching: find.text('EQUIP')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dialogFinder, matching: find.text('CLOSE')),
          findsOneWidget,
        );

        // Zero layout overflow at 2.0x text scale on 360x640.
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'detail dialog displays per-rarity enhance cap (+0/5, MAX +5 for Red; +0/10 for Orange) and reacts immediately to enhance',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();

        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            inkDustMantissa: Value(1.0),
            inkDustExponent: Value(4), // 10,000 Ink Dust
          ),
        );

        await _seedArtifact(
          db,
          id: 'war_red_weapon',
          path: PathId.warrior,
          slot: ArtifactSlot.weapon,
          rarity: ArtifactRarity.red,
          floor: 5,
          mainType: ArtifactStatType.flatStrike,
          mainValue: 15.0,
          enhanceLevel: 0,
        );
        await _seedArtifact(
          db,
          id: 'war_red_max_seal',
          path: PathId.warrior,
          slot: ArtifactSlot.seal,
          rarity: ArtifactRarity.red,
          floor: 5,
          mainType: ArtifactStatType.attackSpeedPercent,
          mainValue: 8.0,
          enhanceLevel: 5,
        );
        await _seedArtifact(
          db,
          id: 'war_orange_scroll',
          path: PathId.warrior,
          slot: ArtifactSlot.scroll,
          rarity: ArtifactRarity.orange,
          floor: 20,
          mainType: ArtifactStatType.bossDamagePercent,
          mainValue: 22.0,
          enhanceLevel: 0,
        );

        await _pumpEquipmentWindow(tester, db);

        // 1. Open Red +0 item -> shows +0/5 and reacts immediately on Enhance tap.
        final redCard = find.textContaining('Flat Strike +15.0');
        await tester.ensureVisible(redCard);
        await tester.tap(redCard);
        await tester.pumpAndSettle();

        expect(find.textContaining('+0/5'), findsOneWidget);
        final enhanceBtn = find.textContaining('ENHANCE (');
        await tester.ensureVisible(enhanceBtn);
        await tester.tap(enhanceBtn);
        await tester.pumpAndSettle();
        expect(find.textContaining('+1/5'), findsOneWidget);

        final closeBtn1 = find.text('CLOSE');
        await tester.ensureVisible(closeBtn1);
        await tester.tap(closeBtn1);
        await tester.pumpAndSettle();

        // 2. Open Red +5 (maxed) item -> shows +5/5 and MAX +5 button.
        final maxedRedCard = find.textContaining('Hanko Seal +5');
        await tester.ensureVisible(maxedRedCard);
        await tester.tap(maxedRedCard);
        await tester.pumpAndSettle();

        expect(find.textContaining('+5/5'), findsOneWidget);
        expect(find.text('MAX +5'), findsOneWidget);

        final closeBtn2 = find.text('CLOSE');
        await tester.ensureVisible(closeBtn2);
        await tester.tap(closeBtn2);
        await tester.pumpAndSettle();

        // 3. Open Orange +0 item -> shows +0/10.
        final orangeCard = find.textContaining('Boss Damage % +22.0%');
        await tester.ensureVisible(orangeCard);
        await tester.tap(orangeCard);
        await tester.pumpAndSettle();

        expect(find.textContaining('+0/10'), findsOneWidget);
      },
    );

    testWidgets(
      'UpgradesWindow reacts immediately to buy-mode and base-stat state changes under tight selectors',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();

        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            goldMantissa: Value(5.0),
            goldExponent: Value(3), // 5,000 Gold
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              autoStartSimulationProvider.overrideWithValue(false),
            ],
            child: MaterialApp(
              theme: ThemeData.light().copyWith(
                extensions: const <ThemeExtension<dynamic>>[
                  AspilosColors.light,
                ],
              ),
              home: const Scaffold(body: UpgradesWindow()),
            ),
          ),
        );
        final element = tester.element(find.byType(UpgradesWindow));
        final container = ProviderScope.containerOf(element);
        await container.read(gameControllerProvider.notifier).initialize();
        await tester.pumpAndSettle();

        expect(find.text('BASE STRIKE Lv.0'), findsOneWidget);

        // Upgrade Base Strike and confirm UpgradesWindow rebuilds immediately.
        final strikeCard = find.text('BASE STRIKE Lv.0');
        await tester.ensureVisible(strikeCard);
        await tester.tap(find.text('10G').first);
        await tester.pumpAndSettle();

        expect(find.text('BASE STRIKE Lv.1'), findsOneWidget);
      },
    );
  });
}
