import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import '../widgets/mindbloom_app_bar.dart';
import '../widgets/responsive_page.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final body = ResponsiveListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.local_florist_rounded,
                  color: scheme.primary,
                  size: 40,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('MindBloom', style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'MindBloom is a mental wellness companion designed especially for students. It brings tasks, mood check-ins, calendar context, and support resources into one calm space.',
                  style: textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const _InfoTile(
          icon: Icons.check_circle_outline,
          title: 'Plan gently',
          text: 'Keep daily goals visible without making the screen feel busy.',
        ),
        const SizedBox(height: AppSpacing.xs),
        const _InfoTile(
          icon: Icons.mood_outlined,
          title: 'Track patterns',
          text: 'Use simple mood check-ins to notice changes over time.',
        ),
        const SizedBox(height: AppSpacing.xs),
        const _InfoTile(
          icon: Icons.menu_book_outlined,
          title: 'Find support',
          text: 'Open trusted mental health resources when you need more help.',
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'MindBloom supports self-care and is not therapy or emergency care.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall,
        ),
      ],
    );

    if (embedded) {
      return body;
    }

    return Scaffold(
      appBar: const MindBloomAppBar(title: 'About'),
      body: body,
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: Icon(icon, color: scheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(text),
        ),
      ),
    );
  }
}
