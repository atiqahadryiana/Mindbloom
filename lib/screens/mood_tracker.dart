import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/mood/mood_analytics.dart';
import '../models/wellness_models.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import '../theme/mood_visuals.dart';
import '../widgets/responsive_page.dart';
import '../widgets/section_header.dart';

class MoodTracker extends StatefulWidget {
  const MoodTracker({super.key});

  @override
  State<MoodTracker> createState() => _MoodTrackerState();
}

class _MoodTrackerState extends State<MoodTracker> {
  MoodLevel? _selected;
  final Set<String> _tags = {};
  final _note = TextEditingController();
  bool _showMonthly = false;

  static const _moodIcons = {
    MoodLevel.veryLow: Icons.sentiment_very_dissatisfied_rounded,
    MoodLevel.low: Icons.sentiment_dissatisfied_rounded,
    MoodLevel.okay: Icons.sentiment_neutral_rounded,
    MoodLevel.good: Icons.sentiment_satisfied_rounded,
    MoodLevel.great: Icons.sentiment_very_satisfied_rounded,
  };

  static const _availableTags = [
    'Exam stress',
    'Sleep',
    'Friends',
    'Family',
    'Classes',
    'Rest',
    'Movement',
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (_selected == null) return;
    context.read<WellnessStore>().addMood(
          level: _selected!,
          tags: _tags.toList(),
          privateNote: _note.text,
        );
    setState(() {
      _selected = null;
      _tags.clear();
      _note.clear();
    });
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check-in saved privately on this device.')),
    );
  }

  void _editEntry(MoodEntry entry) {
    MoodLevel editedLevel = entry.level;
    final editedTags = Set<String>.from(entry.tags);
    final noteController = TextEditingController(text: entry.privateNote ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final scheme = Theme.of(ctx).colorScheme;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Edit check-in',
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final level in MoodLevel.values)
                          ChoiceChip(
                            label: Text(level.label),
                            avatar: Icon(_moodIcons[level], size: 18),
                            selected: editedLevel == level,
                            selectedColor: scheme.primaryContainer,
                            onSelected: (_) =>
                                setSheetState(() => editedLevel = level),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in _availableTags)
                          FilterChip(
                            label: Text(tag),
                            selected: editedTags.contains(tag),
                            onSelected: (selected) => setSheetState(() {
                              if (selected) {
                                editedTags.add(tag);
                              } else {
                                editedTags.remove(tag);
                              }
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: noteController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Private note',
                        hintText: 'Anything you want to remember?',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<WellnessStore>().updateMood(
                              id: entry.id,
                              level: editedLevel,
                              tags: editedTags.toList(),
                              privateNote: noteController.text,
                            );
                        Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save changes'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(noteController.dispose);
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final datePart = isToday
        ? 'Today'
        : '${MoodAnalytics.weekdayName(dt).substring(0, 3)}, ${dt.day}/${dt.month}';
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$datePart · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<WellnessStore>();
    final entries = store.moods;
    final now = DateTime.now();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final useWrap = MediaQuery.sizeOf(context).width < 390 || textScale >= 1.3;

    final periodDays = _showMonthly ? 30 : 7;
    final periodEntries = MoodAnalytics.entriesInDays(entries, now, periodDays);
    final topTags = MoodAnalytics.topTags(periodEntries);
    final summary = MoodAnalytics.gentleSummary(
      periodEntries,
      isMonthly: _showMonthly,
    );

    final moodButtons = [
      for (final level in MoodLevel.values)
        Semantics(
          button: true,
          selected: _selected == level,
          label: 'Mood: ${level.label}',
          child: InkWell(
            borderRadius: AppRadii.card,
            onTap: () => setState(() => _selected = level),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              constraints: const BoxConstraints(
                minWidth: 62,
                minHeight: AppSizes.minTouchTarget,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              decoration: BoxDecoration(
                color: _selected == level
                    ? scheme.primaryContainer
                    : Colors.transparent,
                borderRadius: AppRadii.card,
                border: _selected == level
                    ? Border.all(color: scheme.primary)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      MoodVisuals.emoji(level),
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    level.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];

    return ResponsiveListView(
      children: [
        Text('How are you, really?', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Pick the closest feeling. There is no wrong answer.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            child: useWrap
                ? Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: moodButtons,
                  )
                : Row(
                    children: [
                      for (final btn in moodButtons) Expanded(child: btn),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('What is shaping today?  Optional', style: textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tag in _availableTags)
              FilterChip(
                avatar: ExcludeSemantics(
                  child: Text(
                    MoodVisuals.tagEmoji(tag),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                label: Text(tag),
                selected: _tags.contains(tag),
                onSelected: (selected) => setState(
                  () => selected ? _tags.add(tag) : _tags.remove(tag),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'A private note  Optional',
            hintText: 'Anything you want to remember?',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: _selected == null ? null : _save,
          icon: const Icon(Icons.lock_outline),
          label: const Text('Save check-in'),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: 'Your trends',
          trailing: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Week')),
              ButtonSegment(value: true, label: Text('Month')),
            ],
            selected: {_showMonthly},
            onSelectionChanged: (selection) =>
                setState(() => _showMonthly = selection.first),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_showMonthly)
                  _MonthlyTrendGrid(
                    points: MoodAnalytics.monthlySeries(entries, now),
                  )
                else
                  _WeeklyTrendChart(
                    points: MoodAnalytics.weeklySeries(entries, now),
                  ),
                const Divider(height: 28),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.insights_outlined, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(summary, style: textTheme.bodyMedium),
                    ),
                  ],
                ),
                if (topTags.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in topTags)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text('${tag.key} · ${tag.value}'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: 'Recent check-ins',
          trailing: Text(
            '${entries.length} saved',
            style: textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (entries.isEmpty)
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text(
                'Your check-ins will appear here privately on this device.',
                style: textTheme.bodySmall,
              ),
            ),
          )
        else
          for (final entry in entries.take(15))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: ExcludeSemantics(
                              child: Text(
                                MoodVisuals.emoji(entry.level),
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.level.label,
                                  style: textTheme.titleMedium,
                                ),
                                Text(
                                  _formatDateTime(entry.createdAt),
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit check-in',
                            onPressed: () => _editEntry(entry),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                          ),
                          IconButton(
                            tooltip: 'Delete check-in',
                            onPressed: () {
                              final deleted = entry;
                              store.deleteMood(deleted.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: const Text('Check-in removed.'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () =>
                                          store.restoreMood(deleted),
                                    ),
                                  ),
                                );
                            },
                            icon: const Icon(Icons.delete_outline, size: 20),
                          ),
                        ],
                      ),
                      if (entry.tags.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final tag in entry.tags)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(tag),
                              ),
                          ],
                        ),
                      ],
                      if (entry.privateNote != null &&
                          entry.privateNote!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          entry.privateNote!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _WeeklyTrendChart extends StatelessWidget {
  const _WeeklyTrendChart({required this.points});

  final List<MoodDayPoint> points;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 112,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final point in points)
            Expanded(
              child: Semantics(
                label: point.hasEntries
                    ? '${MoodAnalytics.weekdayName(point.date)}: '
                        '${point.latestMood!.label}, ${point.count} check-in'
                    : '${MoodAnalytics.weekdayName(point.date)}: no check-in',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: point.hasEntries
                            ? 16.0 * point.averageScore!
                            : 6,
                        decoration: BoxDecoration(
                          color: point.hasEntries
                              ? scheme.primary.withValues(
                                  alpha: 0.35 + point.averageScore! * 0.13,
                                )
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        MoodAnalytics.weekdayInitial(point.date),
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: point.hasEntries
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthlyTrendGrid extends StatelessWidget {
  const _MonthlyTrendGrid({required this.points});

  final List<MoodDayPoint> points;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last 30 days',
          style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.xs),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: points.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 10,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemBuilder: (context, index) {
            final point = points[index];
            final color = point.hasEntries
                ? scheme.primary.withValues(
                    alpha: 0.25 + point.averageScore! * 0.15,
                  )
                : scheme.surfaceContainerHighest;

            return Semantics(
              label: point.hasEntries
                  ? '${point.date.day}/${point.date.month}: ${point.latestMood!.label}'
                  : '${point.date.day}/${point.date.month}: no check-in',
              child: Tooltip(
                message: point.hasEntries
                    ? '${point.date.day}/${point.date.month} · ${point.latestMood!.label}'
                    : '${point.date.day}/${point.date.month} · No check-in',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('30 days ago', style: textTheme.bodySmall),
            Text('Today', style: textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}
