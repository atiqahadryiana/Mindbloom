# Calm Lavender — Color Palette for a Mental Health App

A palette built around **white (clarity, space, safety)** and **purple (calm, introspection, balance)**, with quiet supporting tones for mood states, feedback, and content hierarchy. Purple is associated with reflection without the high arousal of red/orange or the clinical coldness of pure blue — useful for a product where people may arrive anxious or low-energy.

---

## Core Palette

| Role | Name | Hex | RGB | Use |
|---|---|---|---|---|
| Primary | **Twilight Lavender** | `#6E5A9C` | 110, 90, 156 | Primary buttons, active nav, key icons, links |
| Primary Dark | **Deep Plum** | `#473866` | 71, 56, 102 | Headlines on light backgrounds, pressed/active states |
| Primary Light | **Soft Wisteria** | `#A892D1` | 168, 146, 209 | Secondary buttons, highlights, illustrations |
| Primary Tint | **Lilac Mist** | `#E4DBF5` | 228, 219, 245 | Card backgrounds, chips, selected states |
| Base White | **Pure White** | `#FFFFFF` | 255, 255, 255 | Primary background, modals, cards |
| Base Off-White | **Cloud** | `#FAF8FD` | 250, 248, 253 | App background (slight warmth, less glare than pure white) |
| Neutral Dark | **Ink Plum** | `#2E2640` | 46, 38, 64 | Body text (softer than black, stays on-brand) |
| Neutral Mid | **Dusk Gray** | `#7A7488` | 122, 116, 136 | Secondary text, placeholders, captions |
| Neutral Light | **Mist Gray** | `#E8E5F0` | 232, 229, 240 | Borders, dividers, input outlines |

---

## Supporting / Semantic Colors

Kept muted and desaturated so feedback states don't feel alarming or clinical — important for a mental-health context where red "error" tones can feel punitive.

| Role | Name | Hex | Use |
|---|---|---|---|
| Calm / Success | **Sage Green** | `#8FB39A` | Completed check-ins, positive streaks, breathing exercise success |
| Gentle Warning | **Dusty Amber** | `#D9A86C` | Reminders, soft nudges (never red) |
| Caution (rare) | **Muted Terracotta** | `#C97B6E` | Reserved for genuinely important alerts (e.g., crisis resources) — used sparingly, never for routine errors |
| Calm / Info | **Powder Blue** | `#A9C4DE` | Informational tips, journaling prompts |
| Joy / Energy accent | **Soft Blush** | `#E8B7C6` | Mood tracker "positive" tag, celebratory micro-moments |

---

## Suggested Mood-Tracker Mapping

| Mood | Color |
|---|---|
| Calm | Powder Blue `#A9C4DE` |
| Happy / Joyful | Soft Blush `#E8B7C6` |
| Content | Sage Green `#8FB39A` |
| Anxious | Dusty Amber `#D9A86C` |
| Low / Sad | Soft Wisteria `#A892D1` |
| Difficult day | Muted Terracotta `#C97B6E` |

---

## Accessibility Notes (WCAG)

- **Body text:** Ink Plum `#2E2640` on White `#FFFFFF` → contrast ratio ≈ 13.6:1 ✅ (AAA)
- **Primary button text:** White `#FFFFFF` on Twilight Lavender `#6E5A9C` → contrast ratio ≈ 4.6:1 ✅ (AA for normal text)
- **Secondary text:** Dusk Gray `#7A7488` on White → contrast ratio ≈ 4.7:1 ✅ (AA, use 16px+ for body)
- Avoid placing Soft Wisteria or Lilac Mist text directly on White — too low contrast for body copy; reserve light tints for backgrounds/fills, not text.
- For users with anxiety or visual sensitivity, avoid high-saturation combinations and pure black (`#000000`) — Ink Plum is a softer alternative that still meets contrast needs.

---

## Usage Principles

1. **White/Cloud dominates** — keep 60–70% of any screen white or off-white to preserve a sense of space and avoid sensory overwhelm.
2. **Purple signals action and identity**, not decoration — reserve Twilight Lavender for things the user can *do* (buttons, active states), so it stays meaningful.
3. **No red for routine states.** Reserve any red-adjacent tone (Muted Terracotta) for genuinely critical moments like crisis-line prompts, and even then keep it desaturated rather than alarm-red.
4. **Gradients, if used**, should stay within the purple family (e.g., Lilac Mist → Soft Wisteria) for a soft, non-jarring feel — avoid high-contrast or multi-hue gradients.

---

## Quick Reference (CSS Variables)

```css
:root {
  --color-primary: #6E5A9C;
  --color-primary-dark: #473866;
  --color-primary-light: #A892D1;
  --color-primary-tint: #E4DBF5;

  --color-bg: #FAF8FD;
  --color-surface: #FFFFFF;

  --color-text-primary: #2E2640;
  --color-text-secondary: #7A7488;
  --color-border: #E8E5F0;

  --color-success: #8FB39A;
  --color-warning: #D9A86C;
  --color-caution: #C97B6E;
  --color-info: #A9C4DE;
  --color-accent: #E8B7C6;
}
```
