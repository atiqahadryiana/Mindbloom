# MindBloom product architecture

## Screen list

- Onboarding: three welcome pages, optional nickname, goals, check-in time, guest or optional sign-in.
- Home: daily check-in shortcut, gentle plan, habits, encouragement, and visible care disclaimer.
- Mood: five-level check-in, context tags, private note, weekly/monthly calendar and gentle insights.
- Journal: daily prompt, free writing, gratitude history, and flexible participation language.
- Planner: tasks, priority, deadline, Pomodoro focus/break timer, and task decomposition.
- Habits: sleep, water, movement, screen breaks, flexible progress, and a growing flower.
- Calm: breathing, grounding, meditation, and offline sounds.
- Support: articles, regional campus/local services, searchable directory, and trusted contacts.
- Help now: regional emergency guidance, helplines, trusted-contact actions, and personal safety plan.
- Weekly reflection: mood and habit summary, one suggestion, and an encouraging close.
- Settings: appearance, accessibility, reminders, quiet hours, privacy lock, hide mode, export/delete, and backup.

## Navigation flow

`Launch → Onboarding / guest entry → Home`

The five primary destinations are Home, Mood, Plan, Support, and More. Calendar, companion, profile/privacy, habits, journal, and calm tools sit under More or contextual Home shortcuts. “I need help now” remains in the top app bar on every primary destination.

## Storage and privacy

The model layer lives in `lib/models/wellness_models.dart`. Production persistence should use an encrypted on-device database behind repositories; cloud backup is opt-in and encrypted. Mood notes and journal content are never sent for analysis without separate, explicit consent. Region is stored independently from precise location. Export and deletion operate across all repositories in one action.

## Safety behavior

Low-mood suggestions use deterministic, transparent thresholds and supportive language. They never diagnose or claim certainty. Emergency and hotline data must come from a maintained regional directory, be available offline after region selection, and show its last-verified date.
