---
name: app-audit
description: Review a mobile app, website or web app that the user has developed and recommend what to improve across scope, security, theme, layout, colour and features. Use this whenever the user shares code, a repository, screenshots, a URL or a description of their own project and asks for a review, audit, feedback, polish, a pre-launch check or "what can I improve", even if they mention only one of these areas.
---

# App / Website / Web App Audit

Find the improvements that matter most for this particular project, explain why they matter, and say how to make them. A short ranked list the developer will act on beats a long generic one.

## 1. Gather context

Use whatever is already available (code, screenshots, URL, description). Ask only for what is missing and would change the advice:

- What the product does and who uses it
- Platform and tech stack
- Stage: idea, prototype, pre-launch or live
- What the user is most worried about

If the user wants to proceed without answering, state your assumptions.

Note what you could actually inspect. Code alone does not show how the interface looks, and screenshots do not show security. Mark anything you could not check as **Not checked** instead of guessing.

## 2. Review the six areas

For a narrow request, review only the areas asked for, but still mention any serious security problem you notice.

### Scope
- Is the main problem and target user clear?
- Which features serve that core, and which distract from it?
- What is missing for a first usable release, and what can wait?
- Can a new user complete the main task without help?

### Security
Review only projects the user owns or is authorised to test.

- **Secrets:** API keys, passwords or tokens in client code, the repository or its history. Exposed ones must be rotated, not only deleted.
- **Sign-in:** proven authentication library, hashed passwords, session expiry, rate limits on login and reset.
- **Access control:** the server checks on every request that this user may see or change this record. Hiding a button is not protection.
- **Input:** server-side validation, parameterised queries, escaped output, restricted file uploads.
- **Transport and storage:** HTTPS everywhere, secure cookie flags, no sensitive data in logs or unprotected device storage.
- **Database rules:** for Firebase, Supabase and similar, check that access rules are not left open.
- **Dependencies:** outdated or vulnerable packages.
- **Privacy:** collect only what is needed, explain it, and let users delete their data. Check the laws where users live (for Malaysia, the PDPA).
- **Recovery:** backups exist and a restore has been tried.

### Theme
- Does the visual style suit the audience and purpose?
- Are fonts, icons, corner radius, shadows and tone of writing consistent?
- Do light and dark modes both work, if offered?
- Are shared values defined once (design tokens) rather than repeated?

### Layout
- Is the most important action on each screen obvious?
- Are spacing and alignment consistent (for example a 4 or 8 px scale)?
- Does it work at about 360 px, tablet and desktop widths?
- Is navigation predictable, with a clear way back?
- Are touch targets at least about 44 × 44 px?
- Are there loading, empty, error and success states?
- Are forms short, labelled, and clear about how to fix errors?

### Colour
- One primary colour, one accent, neutrals and status colours, each with a consistent job.
- Text contrast at least 4.5:1 (3:1 for large text); controls and focus outlines at least 3:1.
- Meaning never relies on colour alone.
- When suggesting a change, give hex values and calculate the contrast ratio. Never estimate a ratio by eye and present it as measured.

### Features
- Do existing features work, including edge cases such as no network, double taps and very long text?
- Which basics are missing: onboarding, search, filters, undo, account recovery, feedback channel?
- Accessibility: keyboard use, screen reader labels, text scaling.
- Performance: slow loading, large images, unnecessary requests.
- Suggest at most five new features, each tied to a user need, with effort marked Small, Medium or Large.

## 3. Prioritise

- **P1 Fix now:** security holes, data loss, broken core tasks
- **P2 Fix soon:** things that confuse or block many users
- **P3 Nice to have:** polish and new ideas

## 4. Report format

**Summary:** two or three sentences on overall state and the biggest opportunity.

**What works well:** up to three points, so these are kept.

**Scores:**

| Area | Score (1–5) | Main issue |
|---|---|---|
| Scope | | |
| Security | | |
| Theme | | |
| Layout | | |
| Colour | | |
| Features | | |

Score 1 means serious problems, 3 means usable with clear gaps, 5 means no meaningful issues found. Write "Not checked" where there is no evidence.

**Improvements**, ordered P1 to P3. For each:

- **Problem:** what and where (file, line or screen)
- **Why it matters:** effect on users or the business
- **Fix:** specific steps or a short code example
- **Effort:** Small, Medium or Large

**Next three actions:** what to do first.

## Ground rules

- Base findings on evidence. Label guesses as possible issues and say how to confirm them.
- Never repeat a full secret in the report; show only the first few characters.
- Do not change the code unless the user asks.
- A review like this does not replace professional security testing. Say so when the app handles payments, health or other sensitive data.