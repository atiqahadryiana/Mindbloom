import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

void showHelpNowSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const HelpNowSheet(),
  );
}

class HelpNowButton extends StatelessWidget {
  const HelpNowButton({
    super.key,
    this.compact = false,
    this.onPressed,
  });

  final bool compact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final useShortLabel =
        compact || screenWidth < 380 || textScale >= 1.3;

    return Semantics(
      button: true,
      label: 'Get help now. Opens crisis support and safety options.',
      child: Tooltip(
        message: 'Get help now',
        child: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: TextButton.icon(
            onPressed: onPressed ?? () => showHelpNowSheet(context),
            icon: Icon(
              Icons.health_and_safety_outlined,
              size: 18,
              color: scheme.onErrorContainer,
            ),
            label: Text(
              useShortLabel ? 'Help' : 'Get help now',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            style: TextButton.styleFrom(
              backgroundColor: scheme.errorContainer,
              foregroundColor: scheme.onErrorContainer,
              side: BorderSide(color: scheme.error.withValues(alpha: 0.65)),
              minimumSize: const Size(
                AppSizes.minTouchTarget,
                38,
              ),
              tapTargetSize: MaterialTapTargetSize.padded,
              padding: EdgeInsets.symmetric(
                horizontal: useShortLabel ? 10 : 12,
                vertical: 8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HelpNowSheet extends StatelessWidget {
  const HelpNowSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('You deserve support', style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'If you feel unsafe or may be in immediate danger, please reach '
              'out to your local emergency service or someone you trust right away.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.errorContainer.withValues(alpha: 0.55),
                borderRadius: AppRadii.input,
                border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: scheme.onErrorContainer),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Placeholder contacts shown below. Replace with verified '
                      'campus and regional numbers for your area.',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _HelpActionTile(
              icon: Icons.call_outlined,
              title: 'Local Emergency Services',
              subtitle: 'Placeholder: [Your local emergency number]',
              onTap: () => _showPlaceholderNotice(
                context,
                'Add your local emergency number in your region settings.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.support_agent_outlined,
              title: 'Crisis Support Helpline',
              subtitle: 'Placeholder: [Verified 24/7 crisis line]',
              onTap: () => _showPlaceholderNotice(
                context,
                'Replace with a verified regional helpline before publishing.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.school_outlined,
              title: 'Campus Counselling Service',
              subtitle: 'Placeholder: [Student support line / hours]',
              onTap: () => _showPlaceholderNotice(
                context,
                'Add your university counselling contact details here.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.people_outline,
              title: 'Contact someone I trust',
              subtitle: 'Placeholder: [Add a trusted friend or family member]',
              onTap: () => _showPlaceholderNotice(
                context,
                'Trusted contacts and safety plans are coming in the privacy update.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.air_outlined),
              label: const Text('Back to MindBloom'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'MindBloom supports self-care and is not therapy or an emergency service.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  void _showPlaceholderNotice(BuildContext context, String message) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _HelpActionTile extends StatelessWidget {
  const _HelpActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        minTileHeight: 60,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: scheme.onPrimaryContainer, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
