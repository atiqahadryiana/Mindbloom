import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../screens/safety_plan_page.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import 'mindbloom_app_bar.dart';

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
    final useShortLabel = compact || screenWidth < 380 || textScale >= 1.3;

    return Semantics(
      button: true,
      label: 'Get help now. Opens Malaysia crisis support and safety plan.',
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
              minimumSize: const Size(AppSizes.minTouchTarget, 38),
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

  Future<void> _launchContact(
    BuildContext context,
    String uriString,
    String fallbackMessage,
  ) async {
    final uri = Uri.parse(uriString);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMessage)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final safetyPlan = context.watch<WellnessStore>().safetyPlan;
    final hasTrusted = (safetyPlan.trustedContactPhone?.trim().isNotEmpty ?? false);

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
            Text('You deserve support 🫂', style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'If you feel unsafe or in immediate danger in Malaysia, please reach out to emergency services or someone you trust right away.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Malaysia helplines · Verified Dec 2026',
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _HelpActionTile(
              icon: Icons.emergency_outlined,
              title: 'Emergency Services (999)',
              subtitle: '24/7 · Immediate danger or medical emergency',
              onTap: () => _launchContact(
                context,
                'tel:999',
                'Dial 999 directly from your phone.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.support_agent_outlined,
              title: 'Talian HEAL (15555)',
              subtitle: 'KKM mental health line · Daily 8:00 AM – 12:00 AM',
              onTap: () => _launchContact(
                context,
                'tel:15555',
                'Dial 15555 directly from your phone.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.call_outlined,
              title: 'Befrienders KL (03-7627 2929)',
              subtitle: '24/7 · Free & confidential emotional support',
              onTap: () => _launchContact(
                context,
                'tel:0376272929',
                'Dial 03-7627 2929 directly from your phone.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.chat_outlined,
              title: 'Talian Kasih (15999)',
              subtitle: '24/7 · WhatsApp +6019-261 5999',
              onTap: () => _launchContact(
                context,
                'tel:15999',
                'Dial 15999 or WhatsApp +6019-261 5999.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.volunteer_activism_outlined,
              title: 'MIASA Crisis Line (1-800-180-066)',
              subtitle: '24/7 · WhatsApp +603-9765 6088',
              onTap: () => _launchContact(
                context,
                'tel:1800180066',
                'Dial 1-800-180-066 or WhatsApp +603-9765 6088.',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.people_outline,
              title: hasTrusted
                  ? 'Call ${safetyPlan.trustedContactName ?? 'Trusted Contact'}'
                  : 'Add a trusted contact',
              subtitle: hasTrusted
                  ? safetyPlan.trustedContactPhone!
                  : 'Save someone you trust in your safety plan',
              onTap: () {
                if (hasTrusted) {
                  final digits = safetyPlan.trustedContactPhone!
                      .replaceAll(RegExp(r'[^0-9+]'), '');
                  _launchContact(
                    context,
                    'tel:$digits',
                    'Could not open dialer for ${safetyPlan.trustedContactPhone}.',
                  );
                } else {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const Scaffold(
                        appBar: MindBloomAppBar(title: 'Safety plan'),
                        body: SafetyPlanPage(),
                      ),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            _HelpActionTile(
              icon: Icons.shield_outlined,
              title: 'Open my safety plan',
              subtitle: 'Warning signs, coping steps & safe places',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Scaffold(
                      appBar: MindBloomAppBar(title: 'Safety plan'),
                      body: SafetyPlanPage(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.air_outlined),
              label: const Text('Back to MindBloom'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'MindBloom supports self-care and is not therapy or an emergency service. Contact your university counselling unit for campus-specific hours.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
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
