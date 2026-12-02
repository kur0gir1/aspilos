# COLOUR & VISUAL TOKEN SPECIFICATION: ÁSPILOS

> **WCAG 2.1 Contrast Targets (Mandatory)**
> - **Normal body text (`< 18 pt` or `< 14 pt bold`):** Minimum **4.5:1**
> - **Large text (`>= 18 pt` or `>= 14 pt bold`), icons, interactive control borders, and essential line work:** Minimum **3.0:1**
> - **Strict Allowlist Policy:** Any foreground/background pairing **not listed in Section 3** is disallowed in production UI. Never guess contrast ratios; re-verify programmatically before adding any token.

---

## 1. The Colours

ÁSPILOS is a **monochromatic sumi-e ink & parchment** interface. Colour accents are restricted to optional high-contrast status seals (e.g., boss timeout failure, clock-tamper warning) and never appear in normal combat rendering.

### 1.1 Brand Colours (Core Ink & Paper)

| Name | Hex | Purpose |
| :--- | :--- | :--- |
| **Sumi Black** | `#000000` | Primary stickman/enemy brush ink, primary CTAs, highest-emphasis numbers, inverted crit surface. |
| **Charcoal Ink** | `#1A1A1A` | Body telemetry text, docket headings, secondary buttons, wet-ink stroke accents. |
| **Parchment** | `#F5F4F0` | Primary light-theme paper canvas and screen background. |
| **Stark White** | `#FFFFFF` | High-contrast text on Sumi Black / Charcoal Ink, and inverted critical-hit flash foreground. |

### 1.2 Supporting Tones

| Name | Hex | Purpose |
| :--- | :--- | :--- |
| **Parchment Recessed** | `#E9E7E0` | Recessed cards, telemetry combat log container, disabled/locked socket wells (light theme). |
| **Graphite Muted** | `#595853` | Secondary labels, timestamps, inactive tab labels (light theme). |
| **Stone Border** | `#76746D` | Interactive control borders, socket outlines, progress bar tracks (light theme; $\ge 3.0:1$). |
| **Hairline Stone** | `#C8C5BC` | Non-essential decorative rules and paper grain dividers only (light theme; **never** for text or controls). |
| **Dark Surface** | `#111111` | Primary dark-theme canvas and screen background (optional Dark Ink polarity). |
| **Dark Elevated** | `#1E1E1E` | Elevated cards, docket panels, telemetry log container (dark theme). |
| **Dark Muted** | `#A8A69E` | Secondary labels, timestamps, inactive tab labels (dark theme). |
| **Dark Border** | `#6B6963` | Interactive control borders, socket outlines, progress bar tracks (dark theme; $\ge 3.0:1$). |
| **Dark Hairline** | `#3A3A38` | Non-essential decorative dividers only (dark theme; **never** for text or controls). |

### 1.3 Status Colours (Light + Dark)

Used strictly for semantic system alerts (boss timeout, clock-rollback warning, mastery/import confirmation). Never used for decorative flair.

| Name | Light Hex | Dark Hex | Purpose |
| :--- | :--- | :--- | :--- |
| **Vermilion Seal** | `#A61C1C` | `#F26D6D` | Destructive actions (overwrite save), boss timer critical (`< 5.0s`), import validation errors. |
| **Pine Ink** | `#1F5C3A` | `#6FD199` | Path Lv. 100 Mastery confirmation, valid JSON save checksum, Boss victory banner. |
| **Ochre Ink** | `#7A4F00` | `#E8B84B` | Clock-tamper notice, Farm Floor active indicator, offline cap reached (`12h`). |

### 1.4 10-Tier Equipment Rarity Palette (WCAG 2.1 Measured)

All 10 tiers pair colour with an explicit `[R1 RED]`..`[R10 RAINBOW]` badge and dry-brush frame treatment so rarity never relies on colour alone. Every ink colour meets **$\ge 4.5:1$** contrast on its theme's surfaces.

| Tier | Rarity | Light Hex | Light Ratio (`#F5F4F0` / `#E9E7E0`) | Dark Hex | Dark Ratio (`#111111` / `#1E1E1E`) | Frame / Card Rule |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| R1 | **Red** | `#B01E1E` | `6.26:1` / `5.56:1` | `#F47171` | `6.70:1` / `5.91:1` | Standard dry-brush frame |
| R2 | **Orange** | `#A34200` | `5.72:1` / `5.09:1` | `#F59E4C` | `8.88:1` / `7.84:1` | Standard dry-brush frame |
| R3 | **Yellow** | `#785400` | `6.22:1` / `5.53:1` | `#E8C547` | `11.25:1` / `9.93:1` | Standard dry-brush frame |
| R4 | **Green** | `#1D6138` | `6.77:1` / `6.02:1` | `#6AD497` | `10.32:1` / `9.11:1` | Standard dry-brush frame |
| R5 | **Blue** | `#144FA6` | `7.07:1` / `6.29:1` | `#6BA8FF` | `7.80:1` / `6.88:1` | Standard dry-brush frame |
| R6 | **Indigo** | `#3C30A6` | `8.81:1` / `7.84:1` | `#9A90FF` | `7.02:1` / `6.20:1` | Standard dry-brush frame |
| R7 | **Violet** | `#6F269E` | `7.80:1` / `6.94:1` | `#C98BFF` | `7.75:1` / `6.84:1` | Standard dry-brush frame |
| R8 | **White** | `#1A1A1A` on `#FFFFFF` | `17.40:1` | `#111111` on `#FFFFFF` | `18.88:1` | Stark White card + double dry-brush border |
| R9 | **Black** | `#FFFFFF` on `#000000` | `21.00:1` | `#F5F4F0` on `#000000` | `19.08:1` | Sumi Black card + stark border (Unique Mythic) |
| R10 | **Rainbow** | `#4B2A99` | `9.13:1` / `8.12:1` | `#D4B3FF` | `10.51:1` / `9.28:1` | Prismatic dry-brush gradient border (respects `disableAnimations`) |

---

## 2. Proportions ("How Much of Each")

Per-screen visual weight budget (Light Parchment default; inverted in Dark Surface mode):

- **60% Neutral Background:** `Parchment` (`#F5F4F0`) across the 40% canvas and docket gutters.
- **15% Recessed Surface:** `Parchment Recessed` (`#E9E7E0`) for the 20% Telemetry Log and socket wells.
- **20% Primary Ink:** `Sumi Black` (`#000000`) and `Charcoal Ink` (`#1A1A1A`) for the stickman, enemy silhouette, monospaced numbers, and primary upgrade buttons.
- **4% Structural Support:** `Graphite Muted` (`#595853`) and `Stone Border` (`#76746D`) for secondary labels and control outlines.
- **<= 1% Status Seal:** `Vermilion Seal`, `Pine Ink`, or `Ochre Ink` — trace usage only when an alert or milestone state is active.

---

## 3. Allowed Text & Background Pairings

All ratios below are programmatically measured using the WCAG 2.1 relative luminance formula.

### 3.1 Light Theme (`Parchment` & `Parchment Recessed`)

| Foreground | Background | Measured Ratio | Permitted Usage |
| :--- | :--- | :--- | :--- |
| `Sumi Black` (`#000000`) | `Parchment` (`#F5F4F0`) | **19.08:1** | All text sizes, canvas ink, icons, borders |
| `Charcoal Ink` (`#1A1A1A`) | `Parchment` (`#F5F4F0`) | **15.81:1** | All text sizes, telemetry log, icons |
| `Graphite Muted` (`#595853`) | `Parchment` (`#F5F4F0`) | **6.48:1** | Body text, captions, timestamps, icons |
| `Stone Border` (`#76746D`) | `Parchment` (`#F5F4F0`) | **4.25:1** | **Non-text & large text only** (borders, tracks, icons; fails 4.5:1 body) |
| `Sumi Black` (`#000000`) | `Parchment Recessed` (`#E9E7E0`) | **16.97:1** | All text sizes, telemetry values, icons |
| `Charcoal Ink` (`#1A1A1A`) | `Parchment Recessed` (`#E9E7E0`) | **14.07:1** | All text sizes, telemetry log lines |
| `Graphite Muted` (`#595853`) | `Parchment Recessed` (`#E9E7E0`) | **5.76:1** | Secondary telemetry metadata, locked labels |
| `Stone Border` (`#76746D`) | `Parchment Recessed` (`#E9E7E0`) | **3.78:1** | **Non-text & large text only** (control borders, icons) |
| `Vermilion Seal` (`#A61C1C`) | `Parchment` (`#F5F4F0`) | **6.80:1** | Error text, critical boss timer (`< 5.0s`), icons |
| `Pine Ink` (`#1F5C3A`) | `Parchment` (`#F5F4F0`) | **7.20:1** | Mastery badges, success text, icons |
| `Ochre Ink` (`#7A4F00`) | `Parchment` (`#F5F4F0`) | **6.48:1** | Warning text, Farm Lock badge, icons |

### 3.2 On a Solid Colour (Buttons, Badges & Inverted Crit Flash)

| Foreground | Background | Measured Ratio | Permitted Usage |
| :--- | :--- | :--- | :--- |
| `Stark White` (`#FFFFFF`) | `Sumi Black` (`#000000`) | **21.00:1** | Primary buttons, inverted crit callout, active Path pill |
| `Parchment` (`#F5F4F0`) | `Sumi Black` (`#000000`) | **19.08:1** | High-contrast labels on black surfaces |
| `Sumi Black` (`#000000`) | `Stark White` (`#FFFFFF`) | **21.00:1** | Inverted crit impact frame (Dark theme) |
| `Stark White` (`#FFFFFF`) | `Charcoal Ink` (`#1A1A1A`) | **17.40:1** | Secondary dark buttons, selected socket chip |
| `Parchment` (`#F5F4F0`) | `Charcoal Ink` (`#1A1A1A`) | **15.81:1** | Secondary dark pill labels |
| `Stark White` (`#FFFFFF`) | `Vermilion Seal` (`#A61C1C`) | **7.49:1** | Destructive confirmation CTA ("Overwrite Save") |

### 3.3 Dark Theme (`Dark Surface` & `Dark Elevated`)

| Foreground | Background | Measured Ratio | Permitted Usage |
| :--- | :--- | :--- | :--- |
| `Stark White` (`#FFFFFF`) | `Dark Surface` (`#111111`) | **18.88:1** | Canvas ink, crit highlights, primary numbers |
| `Parchment` (`#F5F4F0`) | `Dark Surface` (`#111111`) | **17.16:1** | Primary body text, headings, icons |
| `Dark Muted` (`#A8A69E`) | `Dark Surface` (`#111111`) | **7.74:1** | Secondary text, timestamps, captions |
| `Dark Border` (`#6B6963`) | `Dark Surface` (`#111111`) | **3.44:1** | **Non-text & large text only** (control borders, icons) |
| `Parchment` (`#F5F4F0`) | `Dark Elevated` (`#1E1E1E`) | **15.15:1** | Telemetry log, docket cards, modal text |
| `Dark Muted` (`#A8A69E`) | `Dark Elevated` (`#1E1E1E`) | **6.84:1** | Secondary metadata on elevated cards |
| `Dark Border` (`#6B6963`) | `Dark Elevated` (`#1E1E1E`) | **3.04:1** | **Non-text & large text only** (control borders, tracks) |
| `Vermilion Seal Dark` (`#F26D6D`) | `Dark Surface` (`#111111`) | **6.46:1** | Error text, critical boss timer (`< 5.0s`), icons |
| `Pine Ink Dark` (`#6FD199`) | `Dark Surface` (`#111111`) | **10.12:1** | Mastery badges, success text, icons |
| `Ochre Ink Dark` (`#E8B84B`) | `Dark Surface` (`#111111`) | **10.24:1** | Warning text, Farm Lock badge, icons |

---

## 4. Pairings That Fail (Forbidden)

| Foreground | Background | Measured Ratio | Why It Fails |
| :--- | :--- | :--- | :--- |
| `Stone Border` (`#76746D`) | `Parchment` (`#F5F4F0`) | `4.25:1` | Fails 4.5:1 for normal body text (borders/icons only). |
| `Ash Gray` (`#8A8880`) | `Parchment` (`#F5F4F0`) | `3.23:1` | Fails 4.5:1 for body text; retired from palette. |
| `Hairline Stone` (`#C8C5BC`) | `Parchment` (`#F5F4F0`) | `1.57:1` | Fails 3.0:1; strictly decorative dividers only. |
| `Dark Hairline` (`#3A3A38`) | `Dark Surface` (`#111111`) | `1.66:1` | Fails 3.0:1; strictly decorative dividers only. |
| `Graphite Muted` (`#595853`) | `Dark Surface` (`#111111`) | `2.65:1` | Fails both 4.5:1 and 3.0:1; never reuse light muted text on dark surfaces. |
| `Vermilion Seal` (`#A61C1C`) | `Dark Surface` (`#111111`) | `< 3.0:1` | Light-theme seal fails on dark surfaces; use `#F26D6D`. |

---

## 5. Logo & Marks

- **Wordmark:** `ÁSPILOS` rendered in `JetBrains Mono` Bold, tracked `+0.18em`, `Sumi Black` on `Parchment` (or `Stark White` on `Dark Surface`).
- **App Icon:** Unblemished sumi-e circle stroke enclosing a minimal stickman silhouette on `#F5F4F0` parchment with `#000000` ink (`19.08:1`). No gradients, drop shadows, or glow effects.
- **Clear Space:** Minimum padding equal to the cap-height of `Á` on all sides.

---

## 6. Line Work & Procedural Canvas Rules

- **Core Stickman Stroke Weight:** Scales linearly with active Path level $L \in [1..100]$:
  $$\text{strokeWidth}(L) = 1.5 + 2.5 \times \frac{L - 1}{99} \quad (\text{range } 1.5\text{ dp} \to 4.0\text{ dp})$$
- **Stroke Caps & Joins:** `StrokeCap.round`, `StrokeJoin.round` to emulate wet sumi-e bristles.
- **Procedural Jitter Bound:** Max `±1.2 dp` per control point at 20 Hz; disabled (`0.0 dp`) when `MediaQuery.disableAnimations == true`.
- **UI Control Borders:** `1.5 dp` solid (`Stone Border` light / `Dark Border` dark); `2.0 dp` `Sumi Black` / `Stark White` for active focus or selected socket state.
- **Critical-Hit Flash Rule:** Polarity inversion is scoped to the canvas impact frame/crit badge and throttled to **max 1 pulse per 500 ms ($\le 2\text{ Hz}$)**. Disabled entirely when `reduceFlash == true` or `MediaQuery.disableAnimations == true`.

---

## 7. Theme Token Mapping (`lib/theme/aspilos_colors.dart`)

Implement as a Flutter `ThemeExtension<AspilosColors>`:

| Palette Name | Code Token (`AspilosColors`) | Light Value | Dark Value |
| :--- | :--- | :--- | :--- |
| `Parchment` / `Dark Surface` | `canvasBg` | `Color(0xFFF5F4F0)` | `Color(0xFF111111)` |
| `Parchment Recessed` / `Dark Elevated` | `surfaceRecessed` | `Color(0xFFE9E7E0)` | `Color(0xFF1E1E1E)` |
| `Sumi Black` / `Stark White` | `inkPrimary` | `Color(0xFF000000)` | `Color(0xFFFFFFFF)` |
| `Charcoal Ink` / `Parchment` | `inkBody` | `Color(0xFF1A1A1A)` | `Color(0xFFF5F4F0)` |
| `Graphite Muted` / `Dark Muted` | `inkMuted` | `Color(0xFF595853)` | `Color(0xFFA8A69E)` |
| `Stone Border` / `Dark Border` | `borderControl` | `Color(0xFF76746D)` | `Color(0xFF6B6963)` |
| `Hairline Stone` / `Dark Hairline` | `dividerSubtle` | `Color(0xFFC8C5BC)` | `Color(0xFF3A3A38)` |
| `Stark White` / `Sumi Black` | `onInkPrimary` | `Color(0xFFFFFFFF)` | `Color(0xFF000000)` |
| `Vermilion Seal` | `statusDanger` | `Color(0xFFA61C1C)` | `Color(0xFFF26D6D)` |
| `Pine Ink` | `statusSuccess` | `Color(0xFF1F5C3A)` | `Color(0xFF6FD199)` |
| `Ochre Ink` | `statusWarning` | `Color(0xFF7A4F00)` | `Color(0xFFE8B84B)` |

---

## 8. Never Rely on Colour Alone

Every semantic state pairs colour with an explicit non-colour cue:
- **Critical Hit:** `[CRIT]` prefix in telemetry log + bold inverted badge (even when flash is disabled).
- **Boss Timer Critical (`< 5.0s`):** `[!]` warning prefix + `00:04.2` monospace countdown + semantic announcement.
- **Locked vs. Empty vs. Equipped Socket:** Padlock icon + `"F100"` floor label (locked), dashed border + `"EMPTY"` (unlocked), solid `2.0 dp` border + Ultimate glyph & name (equipped).
- **Affordable vs. Unaffordable Stat Upgrade:** Solid `inkPrimary` button with `"UPGRADE"` label (affordable) vs. outlined `borderControl` button with `"NEED <X>"` label (unaffordable).
- **Farm Floor Mode:** Explicit `"FARMING"` pill with anchor/lock icon alongside `statusWarning`.
