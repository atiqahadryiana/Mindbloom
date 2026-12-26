import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wellness_models.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import '../theme/mood_visuals.dart';
import '../widgets/mindbloom_app_bar.dart';
import '../widgets/responsive_page.dart';
import '../widgets/section_header.dart';
import 'breathing_page.dart';
import 'calendar_page.dart';
import 'companion_page.dart';
import 'info_page.dart';
import 'journal_page.dart';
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
    final store = context.watch<WellnessStore>();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final todayTasks = store.todayTasks;
    final suggestion = store.selfCareSuggestion;
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;

    final tasksSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Today\'s tasks',
          trailing: TextButton(
            onPressed: () => onNavigate(2),
            child: const Text('See all'),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        _TodayTasksCard(
          tasks: todayTasks,
          onToggle: store.toggleTask,
          onOpenPlan: () => onNavigate(2),
        ),
      ],
    );

    final suggestionSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'One self-care suggestion'),
        const SizedBox(height: AppSpacing.xs),
        _SuggestionCard(
          suggestion: suggestion,
          onAction: () => onNavigate(suggestion.targetTabIndex),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _QuickToolCard(
                emoji: '🌬️',
                title: 'Breathe',
                subtitle: 'Calm pacing',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Scaffold(
                      appBar: MindBloomAppBar(title: 'Guided breathing'),
                      body: BreathingPage(),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _QuickToolCard(
                emoji: '📔',
                title: 'Journal',
                subtitle: 'Private notes',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Scaffold(
                      appBar: MindBloomAppBar(title: 'Journal'),
                      body: JournalPage(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return ResponsiveListView(
      maxWidth: isWide ? 960 : AppBreakpoints.contentMaxWidth,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                store.greeting(),
                style:
                    textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            const ExcludeSemantics(
              child: Text('🌸', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Your calm daily hub',
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        _QuickMoodCard(
          todayMood: store.todayMood,
          onSelectMood: (level) {
            store.addMood(level: level);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Checked in as ${level.label.toLowerCase()} ${MoodVisuals.emoji(level)} Saved privately on this device.',
                ),
              ),
            );
          },
          onOpenMoodTab: () => onNavigate(1),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tasksSection),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: suggestionSection),
            ],
          )
        else ...[
          tasksSection,
          const SizedBox(height: AppSpacing.xl),
          suggestionSection,
        ],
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

class _QuickMoodCard extends StatelessWidget {
  const _QuickMoodCard({
    required this.todayMood,
    required this.onSelectMood,
    required this.onOpenMoodTab,
  });

  final MoodEntry? todayMood;
  final ValueChanged<MoodLevel> onSelectMood;
  final VoidCallback onOpenMoodTab;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final useWrap = MediaQuery.sizeOf(context).width < 390 || textScale >= 1.3;

    final buttons = [
      for (final level in MoodLevel.values)
        Semantics(
          button: true,
          selected: todayMood?.level == level,
          label: 'Quick mood check-in: ${level.label}',
          child: InkWell(
            borderRadius: AppRadii.input,
            onTap: () => onSelectMood(level),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              constraints: const BoxConstraints(
                minWidth: 56,
                minHeight: AppSizes.minTouchTarget,
              ),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                color: todayMood?.level == level
                    ? scheme.surface
                    : Colors.transparent,
                borderRadius: AppRadii.input,
                border: todayMood?.level == level
                    ? Border.all(color: scheme.primary, width: 1.5)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      MoodVisuals.emoji(level),
                      style: const TextStyle(fontSize: 26),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    level.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadii.hero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            todayMood == null
                ? 'Quick mood check-in'
                : 'Today feels ${todayMood!.level.label.toLowerCase()}',
            style: textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            todayMood == null
                ? 'Tap how you feel right now. No fixing needed.'
                : 'You can update this anytime or add a private note.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (useWrap)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: buttons,
            )
          else
            Row(
              children: [
                for (final button in buttons) Expanded(child: button),
              ],
            ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onOpenMoodTab,
              icon: Icon(
                Icons.edit_note_outlined,
                color: scheme.onPrimaryContainer,
              ),
              label: Text(
                'Add note or see trends',
                style: TextStyle(color: scheme.onPrimaryContainer),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayTasksCard extends StatelessWidget {
  const _TodayTasksCard({
    required this.tasks,
    required this.onToggle,
    required this.onOpenPlan,
  });

  final List<StudyTask> tasks;
  final ValueChanged<String> onToggle;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = tasks.take(4).toList();

    if (visible.isEmpty) {
      return Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            children: [
              Icon(Icons.check_circle_outline, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'No tasks waiting for today',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Add one small step when you feel ready.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onOpenPlan,
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            CheckboxListTile(
              value: visible[i].isCompleted,
              onChanged: (_) => onToggle(visible[i].id),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                visible[i].title,
                style: TextStyle(
                  decoration: visible[i].isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(visible[i].priority.label),
            ),
            if (i < visible.length - 1) const Divider(height: 1),
          ],
          if (tasks.length > visible.length)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TextButton(
                onPressed: onOpenPlan,
                child: Text('View ${tasks.length - visible.length} more'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.suggestion,
    required this.onAction,
  });

  final SelfCareSuggestion suggestion;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: AppRadii.input,
              ),
              child: Icon(
                suggestion.icon,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(suggestion.title, style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    suggestion.message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: onAction,
                    child: Text(suggestion.actionLabel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickToolCard extends StatelessWidget {
  const _QuickToolCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        borderRadius: AppRadii.card,
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: AppRadii.input,
                ),
                alignment: Alignment.center,
                child: ExcludeSemantics(
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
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
          icon: Icons.air_outlined,
          title: 'Guided breathing',
          subtitle: 'Box breathing, 4-7-8 rest and gentle pacing',
          page: BreathingPage(),
        ),
        const SizedBox(height: AppSpacing.xs),
        const _MoreTile(
          icon: Icons.auto_stories_outlined,
          title: 'Journal',
          subtitle: 'Optional prompts and private free-writing',
          page: JournalPage(),
        ),
        const SizedBox(height: AppSpacing.xs),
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
