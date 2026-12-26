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
            content:
                Text('Could not open that link right now. Please try again.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Could not open that link right now. Please try again.'),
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
        title: 'Befrienders Malaysia',
        subtitle: 'Free, confidential 24/7 emotional support across Malaysia (KL: 03-7627 2929).',
        url: 'https://www.befrienders.org.my',
        icon: Icons.volunteer_activism_outlined,
      ),
      _ResourceItem(
        title: 'MIASA Malaysia',
        subtitle: 'Crisis intervention, peer support, and mental health advocacy (1-800-180-066).',
        url: 'https://www.miasa.org.my',
        icon: Icons.groups_outlined,
      ),
      _ResourceItem(
        title: 'Talian Kasih (KPWKM / JKM)',
        subtitle: '24/7 government social support & counselling hotline (15999).',
        url: 'https://www.kpwkm.gov.my',
        icon: Icons.support_agent_outlined,
      ),
      _ResourceItem(
        title: 'WHO Mental Health',
        subtitle: 'Global mental wellbeing guides and evidence-based resources.',
        url: 'https://www.who.int/health-topics/mental-health',
        icon: Icons.public,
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
                Text('Support resources (Malaysia)', style: textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Trusted Malaysian and global places to learn more or reach out for support.',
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
