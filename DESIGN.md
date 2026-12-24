---
name: "TETRA — Tactile Arcade System"
description: "A dual-mode (Light & Dark) tactile Swiss-arcade design system for mobile Tetris with crisp hairline cell grids, pixel-bitmap display typography, and monospace tabular telemetry."
---

## Overview

TETRA pairs classic arcade geometry with crisp Swiss-grid discipline. Designed for mobile puzzle players in any lighting condition, the system supports both a matte paper Light Mode and a deep charcoal Dark Mode with seamless polarity switching. Visual hierarchy relies on 1px hairline cell partitions, flat geometric corner notches, and high-contrast tabular numerals rather than heavy shadows or neon glows.

## Colors

The palette anchors on a deep Cobalt Blue primary for primary actions and active states, paired with a high-visibility Signal Yellow accent for new records and focal highlights. Neutral surfaces step cleanly from warm matte paper in Light Mode to deep charcoal in Dark Mode (never pure `#000000`). The seven classic tetromino block hues remain constant across both modes.

- **Primary (`primary`)**: Drives primary CTAs, active toggles, and key interactive controls.
- **Accent (`accent`)**: Reserved for high-score badges, level-up callouts, and focal geometric markers.
- **Tetromino Tokens (`tetro-*`)**: Dedicated hues for the seven classic falling blocks (I, O, T, S, Z, J, L).
- **Status (`success`, `warning`, `error`)**: Functional feedback only.

```yaml
colors:
  accent: "#F5C900"
  on-accent: "#18181B"
  success: "#15803D"
  on-success: "#FFFFFF"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  tetro-i: "#06B6D4"
  tetro-o: "#EAB308"
  tetro-t: "#9333EA"
  tetro-s: "#22C55E"
  tetro-z: "#EF4444"
  tetro-j: "#2563EB"
  tetro-l: "#F97316"
  light:
    primary: "#004AC6"
    on-primary: "#FFFFFF"
    primary-container: "#2563EB"
    on-primary-container: "#EEEFFF"
    secondary: "#495C95"
    on-secondary: "#FFFFFF"
    secondary-container: "#ACBFFF"
    on-secondary-container: "#394C84"
    tertiary: "#943700"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#BC4800"
    on-tertiary-container: "#FFEDE6"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FBF8FC"
    on-background: "#1B1B1E"
    surface: "#FBF8FC"
    surface-dim: "#DCD9DD"
    surface-bright: "#FBF8FC"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F6F2F7"
    surface-container: "#F0EDF1"
    surface-container-high: "#EAE7EB"
    surface-container-highest: "#E4E1E6"
    on-surface: "#1B1B1E"
    surface-variant: "#DFE1F4"
    on-surface-variant: "#434655"
    outline: "#737686"
    outline-variant: "#C3C6D7"
    inverse-surface: "#303033"
    inverse-on-surface: "#F3F0F4"
    inverse-primary: "#B4C5FF"
  dark:
    primary: "#B4C5FF"
    on-primary: "#002A78"
    primary-container: "#2563EB"
    on-primary-container: "#EEEFFF"
    secondary: "#B4C5FF"
    on-secondary: "#182D63"
    secondary-container: "#33467E"
    on-secondary-container: "#A4B6F5"
    tertiary: "#FFB596"
    on-tertiary: "#581E00"
    tertiary-container: "#BC4800"
    on-tertiary-container: "#FFEDE6"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#131316"
    on-background: "#E4E1E6"
    surface: "#131316"
    surface-dim: "#131316"
    surface-bright: "#39393C"
    surface-container-lowest: "#0E0E11"
    surface-container-low: "#1B1B1E"
    surface-container: "#1F1F22"
    surface-container-high: "#2A2A2D"
    surface-container-highest: "#353438"
    on-surface: "#E4E1E6"
    surface-variant: "#434655"
    on-surface-variant: "#C3C6D7"
    outline: "#8D90A0"
    outline-variant: "#434655"
    inverse-surface: "#E4E1E6"
    inverse-on-surface: "#303033"
    inverse-primary: "#0053DB"
```

## Typography

A three-voice typographic hierarchy built for instant scan speed:
- **Silkscreen** (`display-*`, `headline-*`): Chunky pixel-bitmap display lettering for the game title, game-over banner, and major section headers. Never set below 20px for multi-word copy.
- **Space Grotesk** (`title-*`, `body-*`): Clean geometric sans-serif for Indonesian UI copy, gesture instructions, and button labels.
- **IBM Plex Mono** (`score-*`, `label-*`): Monospace tabular numerals for live scores, levels, line counts, and uppercase micro-labels.

```yaml
typography:
  display-lg:
    fontFamily: "Silkscreen"
    fontSize: 44px
    fontWeight: 700
    lineHeight: 48px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Silkscreen"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Silkscreen"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.25px
  headline-lg-mobile:
    fontFamily: "Silkscreen"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Silkscreen"
    fontSize: 20px
    fontWeight: 400
    lineHeight: 26px
    letterSpacing: 0px
  score-xl:
    fontFamily: "IBM Plex Mono"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.5px
  score-xl-mobile:
    fontFamily: "IBM Plex Mono"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.5px
  title-lg:
    fontFamily: "Space Grotesk"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "Space Grotesk"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Space Grotesk"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Space Grotesk"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "IBM Plex Mono"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.5px
  label-md:
    fontFamily: "IBM Plex Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.5px
  label-sm:
    fontFamily: "IBM Plex Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.6px
```

## Layout & Spacing

Mobile-first single-column layout (`390px` viewport) built on a strict `4px` / `8px` modular grid. Content blocks are partitioned into flush hairline-ruled cells (`1px solid` using `outline-variant`) with `16px` outer horizontal padding. On the Gameplay screen, the 10x20 playfield dominates the center viewport while the top HUD bar and bottom gesture hint strip lock cleanly to the grid without overlapping the board.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy is expressed through **flat tonal layering** and **1px hairline borders** (`outline-variant`), never drop shadows or backdrop blurs.
- Adjacent cells share single 1px hairline seams (avoid double 2px borders).
- Key containers feature crisp 45-degree right-triangle corner notches snapped to the 4px grid.
- In Dark Mode, use `surface-container` steps (`#1B1B1E` -> `#1F1F22` -> `#2A2A2D`) rather than glowing borders.

## Shapes

Sharp, architectural geometry inspired by falling tetrominoes: `0px` to `4px` corners on structural cells, `2px` on individual tetromino blocks, and `9999px` pills reserved exclusively for theme-switch tracks and status badges.

```yaml
rounded:
  none: 0px
  sm: 2px
  DEFAULT: 4px
  md: 6px
  lg: 8px
  full: 9999px
```

## Motion & Micro-interaction

Mechanical and immediate. Interactive presses and theme toggles respond within `100ms–180ms` using `transform` and `color` only. Nothing loops purely for decoration; on-screen tetromino previews animate only when interacted with.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  theme-switch:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Language & Tone**: Friendly, encouraging, and direct Bahasa Indonesia ("Mulai Bermain", "Skor Tertinggi", "Rekor Baru!", "Permainan Berakhir").
- **Capitalisation**: Uppercase monospace for telemetry labels (`SKOR`, `LEVEL`, `BARIS`, `BERIKUTNYA`); sentence case for body copy and action buttons (`Mulai Bermain`, `Coba Lagi`, `Kembali ke Beranda`).
- **Numbers**: Use Indonesian thousands separator (e.g., `14.850`) with `tabular-nums` on all scores and counters.
- **Gesture Hints**: Short verb phrases (`Ketuk: Putar`, `Geser: Pindah`, `Geser Bawah: Jatuhkan`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Toggle** → `@components/toggle.html` — `toggle-standard`, `toggle-label`, `toggle-description`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
