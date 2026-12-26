# MindBloom Pink — Color Palette & Contrast Guide

MindBloom’s active palette (`lib/theme/app_palette.dart` & `lib/theme/app_theme.dart`) is built around **warm blush neutrals**, **gentle rose-pink identity**, and **soft semantic tones** designed for calm student wellness in both light and dark modes.

---

## Core Palette (Light Mode)

| Role | Token | Hex | Contrast Note |
| :--- | :--- | :--- | :--- |
| Primary | `primary` | `#B64F72` | `4.76:1` on `#FFFDFC` (AA), `4.83:1` with `#FFFFFF` text (AA) |
| Primary Dark | `primaryDark` | `#6F2942` | `8.36:1` on `#F9E4EA` (AAA) |
| Primary Light | `primaryLight` | `#E8AFC0` | Dark-mode primary accent & highlights |
| Primary Tint | `primaryTint` | `#F9E4EA` | Hero cards, active nav indicators, selected chips |
| Background | `background` | `#FFF8F6` | Warm soft off-white app canvas |
| Surface | `surface` | `#FFFDFC` | Cards, app bar, bottom sheets |
| Text Primary | `textPrimary` | `#35282C` | `13.89:1` on `#FFFDFC` (AAA) |
| Text Secondary | `textSecondary` | `#6D5B61` | `6.24:1` on `#FFFDFC` (AA+) |
| Border | `border` | `#EADDE0` | Subtle card & input outlines |

## Dark Mode Palette

| Role | Token | Hex | Contrast Note |
| :--- | :--- | :--- | :--- |
| Background | `darkBackground` | `#1D1719` | Warm plum-charcoal (never harsh `#000000`) |
| Surface | `darkSurface` | `#2A2124` | Cards & navigation chrome |
| Surface High | `darkSurfaceHigh` | `#35292D` | Elevated panels & chips |
| Primary (Dark) | `primaryLight` | `#E8AFC0` | `8.44:1` on `#2A2124` (AAA) |
| On Primary (Dark) | `primaryDark` | `#6F2942` | `5.47:1` on `#E8AFC0` (AA) |
| Primary Container | `darkPrimaryContainer` | `#4E2635` | `10.48:1` with `#F9E4EA` text (AAA) |
| Text Primary | `darkText` | `#FFF7F4` | `14.81:1` on `#2A2124` (AAA) |
| Text Muted | `darkMuted` | `#D3C2C7` | `9.18:1` on `#2A2124` (AAA) |
| Border | `darkBorder` | `#4A393F` | Quiet dark outlines |

## Supporting Semantic Colors

| Role | Hex | Usage |
| :--- | :--- | :--- |
| Calm / Success | `#6F9275` / `#E8F1E9` | Gentle task priority, calm completion cues |
| Gentle Warning | `#C18447` / `#F8EFE4` | Important task priority (never harsh alarm red) |
| Caution / Help Now | `#B94352` / `#FBE9EC` (dark `#4A232B` / `#FFE7EA`) | Reserved for **Get help now** (`7.46:1` light / `11.41:1` dark) |
| Info / Focus | `#5F849C` / `#E7F0F6` | Focus tasks & reflection tips |

## Typography

- **Font family:** **Poppins** (`google_fonts`), applied consistently across light and dark `ThemeData`.
