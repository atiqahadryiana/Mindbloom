import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import '../widgets/mindbloom_app_bar.dart';
import '../widgets/responsive_page.dart';
import '../widgets/section_header.dart';
import 'calendar_page.dart';
import 'companion_page.dart';
import 'info_page.dart';
import 'mood_tracker.dart';
import 'profile_page.dart';
import 'resources_page.dart';
import 'tasks_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  late final List<Widget> _pages = [
    _TodayPage(onNavigate: (value) => setState(() => _index = value)),
    const MoodTracker(),
    const TasksPage(),
    const ResourcesPage(),
    const _MorePage(),
  ];

  static const _items = [
    ('Home', Icons.home_outlined, Icons.home_rounded),
    ('Mood', Icons.favorite_border, Icons.favorite),
    ('Plan', Icons.checklist_outlined, Icons.checklist),
    ('Support', Icons.menu_book_outlined, Icons.menu_book),
    ('More', Icons.grid_view_outlined, Icons.grid_view_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppBreakpoints.tablet;
        return Scaffold(
          appBar: const MindBloomAppBar(
            title: 'MindBloom',
            showLogo: true,
          ),
          body: Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (v) => setState(() => _index = v),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final item in _items)
                      NavigationRailDestination(
                        icon: Icon(item.$2),
                        selectedIcon: Icon(item.$3),
                        label: Text(item.$1),
                      ),
                  ],
                ),
              Expanded(child: IndexedStack(index: _index, children: _pages)),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (v) => setState(() => _index = v),
                  destinations: [
                    for (final item in _items)
                      NavigationDestination(
                        icon: Icon(item.$2),
                        selectedIcon: Icon(item.$3),
                        label: item.$1,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _TodayPage extends StatelessWidget {
  const _TodayPage({required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ResponsiveListView(
      children: [
        Text(
          'Good to see you',
          style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'What would feel supportive today?',
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        _BloomCard(onCheckIn: () => onNavigate(1)),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(title: 'A gentle plan'),
        const SizedBox(height: AppSpacing.sm),
        _ActionRow(
          icon: Icons.favorite_border,
          title: 'Check in with yourself',
          subtitle: 'About 10 seconds',
          action: 'Check in',
          onTap: () => onNavigate(1),
        ),
        const SizedBox(height: AppSpacing.xs),
        _ActionRow(
          icon: Icons.checklist_outlined,
          title: 'Review today\'s tasks',
          subtitle: 'Pick one small step to start',
          action: 'Open',
          onTap: () => onNavigate(2),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: const [
            Expanded(
              child: _SmallCard(
                icon: Icons.water_drop_outlined,
                value: 'Pause',
                label: 'Take a sip of water',
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _SmallCard(
                icon: Icons.self_improvement_outlined,
                value: 'Breathe',
                label: 'Drop your shoulders',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_outlined, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'A small note for today',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'You do not have to finish everything to have made progress.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'MindBloom supports self-care and is not therapy or emergency care.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _BloomCard extends StatelessWidget {
  const _BloomCard({required this.onCheckIn});

  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final narrow = MediaQuery.sizeOf(context).width < AppBreakpoints.compactPhone;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadii.hero,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your space to exhale',
                  style: textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Name how you feel. No fixing or explaining needed.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: onCheckIn,
                  child: const Text('How are you feeling?'),
                ),
              ],
            ),
          ),
          if (!narrow) ...[
            const SizedBox(width: AppSpacing.sm),
            Semantics(
              excludeSemantics: true,
              child: Icon(
                Icons.local_florist_rounded,
                size: 64,
                color: scheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        borderRadius: AppRadii.card,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: AppRadii.input,
                ),
                child: Icon(icon, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                action,
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _MorePage extends StatelessWidget {
  const _MorePage();

  @override
  Widget build(BuildContext context) {
    return ResponsiveListView(
      children: [
        Text(
          'More for you',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        const _MoreTile(
          icon: Icons.calendar_month_outlined,
          title: 'Calendar',
          subtitle: 'Plan gentle reminders by date',
          page: CalendarPage(),
        ),
        const SizedBox(height: AppSpacing.xs),
        const _MoreTile(
          icon: Icons.chat_bubble_outline,
          title: 'Bloom companion',
          subtitle: 'Talk through a feeling or small next step',
          page: CompanionPage(),
        ),
        const SizedBox(height: AppSpacing.xs),
        const _MoreTile(
          icon: Icons.person_outline,
          title: 'Profile & appearance',
          subtitle: 'Theme, dark mode, reminders and privacy',
          page: ProfilePage(),
        ),
        const SizedBox(height: AppSpacing.xs),
        const _MoreTile(
          icon: Icons.info_outline,
          title: 'About MindBloom',
          subtitle: 'Our purpose and student wellness team',
          page: InfoPage(embedded: true),
        ),
      ],
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        minTileHeight: 68,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: AppRadii.input,
          ),
          child: Icon(icon, color: scheme.onPrimaryContainer),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: MindBloomAppBar(title: title),
              body: page,
            ),
          ),
        ),
      ),
    );
  }
}
