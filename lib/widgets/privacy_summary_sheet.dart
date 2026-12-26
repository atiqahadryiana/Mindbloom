import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

void showPrivacySummarySheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _PrivacySummarySheet(),
  );
}

class _PrivacySummarySheet extends StatelessWidget {
  const _PrivacySummarySheet();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy & Data Notice', style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Aligned with plain-language transparency principles under Malaysia’s Personal Data Protection Act (PDPA 2010).',
              style: textTheme.bodySmall?.copyWith(color: scheme.primary),
            ),
            const SizedBox(height: AppSpacing.md),
            const _Bullet(
              title: 'What stays on your device',
              body:
                  'Mood check-ins, private notes, journal reflections, tasks, calendar reminders, and your safety plan are stored locally on your device.',
            ),
            const _Bullet(
              title: 'No selling or ad tracking',
              body:
                  'MindBloom does not sell your data or send your mood notes and journal text for advertising or automated profiling.',
            ),
            const _Bullet(
              title: 'Your rights',
              body:
                  'You can export a JSON copy of your entries or permanently delete all local data anytime inside Profile & appearance.',
            ),
            const _Bullet(
              title: 'Important note',
              body:
                  'MindBloom is a self-care companion, not a substitute for licensed therapy, diagnosis, or emergency services in Malaysia.',
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            body,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
