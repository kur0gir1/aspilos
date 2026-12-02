# ACCESSIBILITY GUIDE: ÁSPILOS

## 1. Standards & Commitments

ÁSPILOS targets **WCAG 2.1 Level AA** across iOS (VoiceOver) and Android (TalkBack), with explicit photosensitivity protection for rapid incremental combat.

## 2. Per-Screen Accessibility Checklist

| Screen / Surface | Requirements |
| :--- | :--- |
| **Top 40% — Combat Canvas** | Wrapped in `Semantics(label: ..., liveRegion: false)` summarizing active Path, Floor, Enemy/Boss HP%, and Boss countdown; excludes per-tick 20 Hz spam from screen readers. |
| **Middle 20% — Telemetry Log** | Uses `JetBrains Mono` with tabular figures; supports dynamic text scaling up to `2.0x` via scrollable `ListView` without clipping. `[CRIT]` and `[!]` text prefixes ensure zero colour-only status. |
| **Bottom 40% — The Docket** | Every upgrade button, socket slot, Farm Lock toggle, and Path switcher meets `>= 48 × 48 dp` minimum tap target. Stat upgrade buttons announce `"Upgrade <Stat> to level <N+1>, costs <Cost> <Material>, <Affordable/Insufficient>"`. |
| **Path Drawer & Mastery Ledger** | Each Path card uses `MergeSemantics` so TalkBack/VoiceOver reads Path name, Level `X/100`, Status (`Mastered`/`Active`), and Material count as one focus stop. |
| **Discipline Socket Tray** | Locked sockets announce `"Socket <K>, locked until Floor <F>"`; empty sockets announce `"Socket <K>, empty, double tap to equip"`; equipped sockets announce Ultimate name and effect. |
| **Layer Wardrobe Modal** | Each brush toggle uses `SwitchListTile` (native semantic checked state) plus explicit move-up/move-down buttons (no drag-only reordering). |
| **Offline Earnings & Settings Modals** | `barrierDismissible: true`, explicit close button (`>= 48 × 48 dp`), focus moves to modal heading on open. |

## 3. Mandatory Code Patterns

### Photosensitivity & Reduced Motion Guard
```dart
final reduceMotion = MediaQuery.disableAnimationsOf(context);
final allowCritFlash = !reduceMotion && !profile.reduceFlash;
final jitterIntensity = reduceMotion ? 0.0 : 1.2;
```
- Critical-hit polarity inversion MUST enforce a **500 ms minimum cooldown ($\le 2\text{ Hz}$)** in the controller to stay strictly below WCAG 2.3.1's 3-flashes-per-second threshold.
- Never flash the entire screen; scope inversion strictly to the canvas impact frame / `[CRIT]` badge.

### Minimum Tap Targets & Merged Semantics
```dart
Semantics(
  button: true,
  enabled: canAfford,
  label: 'Upgrade $statName to level ${statLevel + 1}. Cost: $formattedCost $materialName.',
  child: ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    child: InkWell(onTap: canAfford ? onUpgrade : null, child: ...),
  ),
)
```

### Text Scaling Safety
- Never lock `textScaler: TextScaler.noScaling`.
- Use `Flexible` / `Expanded` and `SingleChildScrollView` in the Docket so `200%` OS font scaling never triggers `RenderFlex overflowed`.

## 4. What Automated Tests Enforce

Implemented in `test/accessibility/a11y_guideline_test.dart`:
- `androidTapTargetGuideline` (48×48 dp) and `iOSTapTargetGuideline` (44×44 pt).
- `labeledTapTargetGuideline` (every interactive widget has a semantic label).
- `textContrastGuideline` across both Light Parchment and Dark Sumi themes (`docs/PALETTE.md`).
- Overflow test rendering the main screen and modals at `TextScaler.linear(2.0)` on a compact `360 × 640` viewport.
- Unit test verifying `CritFlashController` never emits $> 1$ flash within `500 ms` and emits `0` when `reduceFlash` or `disableAnimations` is true.

## 5. Known Gaps & Manual Checks

- `CustomPainter` canvas strokes are opaque to Flutter's automated `textContrastGuideline`; contrast is enforced structurally by restricting painter strokes to `AspilosColors.inkPrimary` on `AspilosColors.canvasBg` (`19.08:1` light / `18.88:1` dark).
- Real-device TalkBack (Android) and VoiceOver (iOS) traversal order must be verified manually before each store release (`docs/RELEASE.md`).

## 6. Conventions for New Widgets

1. Consume colours exclusively from `AspilosColors` (`docs/PALETTE.md §7`).
2. Pair every icon-only button with a `tooltip` and `Semantics(label: ...)`.
3. Never use `liveRegion: true` on 20 Hz combat counters (causes continuous screen-reader interruption); restrict announcements to milestone events (Boss spawned, Boss defeated, Path mastered).
4. Provide non-gesture alternatives for any drag/swipe interaction (e.g., Wardrobe draw order).
