import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wellness_models.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';

class MoodTracker extends StatefulWidget {
  const MoodTracker({super.key});
  @override
  State<MoodTracker> createState() => _MoodTrackerState();
}

class _MoodTrackerState extends State<MoodTracker> {
  int? _selected;
  final Set<String> _tags = {};
  final _note = TextEditingController();
  static const _moods = [
    (MoodLevel.veryLow, Icons.sentiment_very_dissatisfied_rounded),
    (MoodLevel.low, Icons.sentiment_dissatisfied_rounded),
    (MoodLevel.okay, Icons.sentiment_neutral_rounded),
    (MoodLevel.good, Icons.sentiment_satisfied_rounded),
    (MoodLevel.great, Icons.sentiment_very_satisfied_rounded),
  ];
  static const _availableTags = ['Exam stress', 'Friends', 'Sleep', 'Family'];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (_selected == null) return;
    context.read<WellnessStore>().addMood(
          level: _moods[_selected!].$1,
          tags: _tags.toList(),
          privateNote: _note.text,
        );
    setState(() {
      _selected = null;
      _tags.clear();
      _note.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Check-in saved privately on this device.')));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<WellnessStore>();
    final history = store.moods;
    final scheme = Theme.of(context).colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final useWrap = MediaQuery.sizeOf(context).width < 390 || textScale >= 1.3;

    final moodButtons = [
      for (var i = 0; i < _moods.length; i++)
        Semantics(
          button: true,
          selected: _selected == i,
          label: 'Mood: ${_moods[i].$1.label}',
          child: InkWell(
            borderRadius: AppRadii.card,
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              constraints: const BoxConstraints(
                minWidth: 62,
                minHeight: AppSizes.minTouchTarget,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              decoration: BoxDecoration(
                color: _selected == i
                    ? scheme.primaryContainer
                    : Colors.transparent,
                borderRadius: AppRadii.card,
                border: _selected == i
                    ? Border.all(color: scheme.primary)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _moods[i].$2,
                    size: 32,
                    color: _selected == i
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _moods[i].$1.label,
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
          Text('How are you, really?',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text('Pick the closest feeling. There is no wrong answer.',
              style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 20),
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
          const SizedBox(height: 20),
          Text('What is shaping today?  Optional',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final tag in _availableTags)
              FilterChip(
                  label: Text(tag),
                  selected: _tags.contains(tag),
                  onSelected: (selected) => setState(
                      () => selected ? _tags.add(tag) : _tags.remove(tag)))
          ]),
          const SizedBox(height: 18),
          TextField(
              controller: _note,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                  labelText: 'A private note  Optional',
                  hintText: 'Anything you want to remember?')),
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: _selected == null ? null : _save,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Save check-in')),
          const SizedBox(height: 28),
          Row(children: [
            Expanded(
                child: Text('Your week',
                    style: Theme.of(context).textTheme.titleLarge)),
            Text('Last 7 days', style: Theme.of(context).textTheme.bodySmall)
          ]),
          const SizedBox(height: 12),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                            height: 82,
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: List.generate(7, (i) {
                                  final level = i < history.length
                                      ? history[i].level.index + 1
                                      : 0;
                                  return Expanded(
                                      child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4),
                                          child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 220),
                                                    height: level == 0
                                                        ? 5
                                                        : 12.0 * level,
                                                    decoration: BoxDecoration(
                                                        color: level == 0
                                                            ? scheme
                                                                .surfaceContainerHighest
                                                            : scheme.primary
                                                                .withValues(
                                                                    alpha: .35 +
                                                                        level *
                                                                            .1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8))),
                                                const SizedBox(height: 6),
                                                Text(
                                                    [
                                                      'F',
                                                      'T',
                                                      'W',
                                                      'T',
                                                      'M',
                                                      'S',
                                                      'S'
                                                    ][i],
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall)
                                              ])));
                                }))),
                        const Divider(height: 28),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.insights_outlined,
                                  color: scheme.primary),
                              const SizedBox(width: 10),
                              const Expanded(
                                  child: Text(
                                      'Your recent check-ins look steadier on days after more sleep. Keep noticing gently—this is a pattern, not a diagnosis.'))
                            ]),
                      ]))),
        ]);
  }
}
