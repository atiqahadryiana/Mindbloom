import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';

class ResourcesPage extends StatelessWidget {
  const ResourcesPage({super.key});

  Future<void> _openLink(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open that link right now. Please try again.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open that link right now. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    const resources = [
      _ResourceItem(
        title: 'Mental Health Foundation',
        subtitle: 'Guides, articles, and practical mental health advice.',
        url: 'https://www.mentalhealth.org.uk',
        icon: Icons.article_outlined,
      ),
      _ResourceItem(
        title: 'WHO Mental Health',
        subtitle: 'Global health information and mental wellbeing topics.',
        url: 'https://www.who.int/health-topics/mental-health',
        icon: Icons.public,
      ),
      _ResourceItem(
        title: 'Mind UK',
        subtitle: 'Support information for different feelings and situations.',
        url: 'https://www.mind.org.uk',
        icon: Icons.volunteer_activism_outlined,
      ),
    ];

    return ResponsiveListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Support resources', style: textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Trusted places to learn more or find extra support.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ...resources.map(
          (resource) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: AppRadii.input,
                  ),
                  child: Icon(
                    resource.icon,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                title: Text(
                  resource.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(resource.subtitle),
                ),
                trailing: Icon(
                  Icons.open_in_new,
                  color: scheme.primary,
                  size: 20,
                ),
                onTap: () => _openLink(context, resource.url),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResourceItem {
  const _ResourceItem({
    required this.title,
    required this.subtitle,
    required this.url,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String url;
  final IconData icon;
}
