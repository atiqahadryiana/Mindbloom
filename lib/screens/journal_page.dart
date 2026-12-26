import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/mood/mood_analytics.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';
import '../widgets/section_header.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final _bodyController = TextEditingController();
  final _searchController = TextEditingController();
  bool _usePrompt = true;
  int _promptIndex = 0;

  static const List<String> _prompts = [
    'What is one small thing that brought you a moment of calm today?',
    'If a close friend felt how you feel right now, what would you tell them?',
    'What feels heaviest today, and what can wait until tomorrow?',
    'Name one thing you did this week that took effort, even if it was small.',
    'What would make tonight feel a little softer or easier?',
  ];

  @override
  void dispose() {
    _bodyController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _nextPrompt() {
    setState(() {
      _promptIndex = (_promptIndex + 1) % _prompts.length;
      _usePrompt = true;
    });
  }

  void _saveEntry() {
    final body = _bodyController.text.trim();
    if (body.isEmpty) return;

    context.read<WellnessStore>().addJournalEntry(
          body: body,
          prompt: _usePrompt ? _prompts[_promptIndex] : null,
        );
    _bodyController.clear();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reflection saved privately on this device.'),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final dayPart = isToday
        ? 'Today'
        : '${MoodAnalytics.weekdayName(dt).substring(0, 3)}, ${dt.day}/${dt.month}';
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$dayPart · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<WellnessStore>();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final query = _searchController.text.trim().toLowerCase();

    final entries = store.journalEntries.where((entry) {
      if (query.isEmpty) return true;
      return entry.body.toLowerCase().contains(query) ||
          (entry.prompt?.toLowerCase().contains(query) ?? false);
    }).toList();

    return ResponsiveListView(
      children: [
        Text('Journal', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'A private space for thoughts, gratitude, or messy feelings. No rules.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_usePrompt) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: AppRadii.input,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const ExcludeSemantics(
                              child: Text('✨', style: TextStyle(fontSize: 15)),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Optional prompt',
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 36),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                foregroundColor: scheme.onPrimaryContainer,
                              ),
                              onPressed: _nextPrompt,
                              child: const Text('Another'),
                            ),
                            IconButton(
                              tooltip: 'Hide prompt',
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  setState(() => _usePrompt = false),
                              icon: Icon(
                                Icons.close,
                                size: 18,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _prompts[_promptIndex],
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ] else
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _usePrompt = true),
                      icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                      label: const Text('Show a gentle prompt'),
                    ),
                  ),
                TextField(
                  controller: _bodyController,
                  minLines: 4,
                  maxLines: 8,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    labelText: 'Your reflection',
                    hintText: 'Write freely. Everything stays on this device.',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: _saveEntry,
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('Save reflection'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: 'Past reflections',
          trailing: Text(
            '${store.journalEntries.length} saved',
            style: textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (store.journalEntries.isNotEmpty) ...[
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Search reflections',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (entries.isEmpty)
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text(
                store.journalEntries.isEmpty
                    ? 'Your saved reflections will appear here whenever you feel like writing.'
                    : 'No reflections match that search.',
                style: textTheme.bodySmall,
              ),
            ),
          )
        else
          for (final entry in entries)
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
                          Expanded(
                            child: Text(
                              _formatDate(entry.createdAt),
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete reflection',
                            onPressed: () {
                              final deleted = entry;
                              store.deleteJournalEntry(deleted.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: const Text('Reflection removed.'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () =>
                                          store.restoreJournalEntry(deleted),
                                    ),
                                  ),
                                );
                            },
                            icon: const Icon(Icons.delete_outline, size: 20),
                          ),
                        ],
                      ),
                      if (entry.prompt != null && entry.prompt!.isNotEmpty) ...[
                        Text(
                          entry.prompt!,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      Text(entry.body, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
