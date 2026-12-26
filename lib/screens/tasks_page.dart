import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wellness_models.dart';
import '../state/wellness_store.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import '../theme/mood_visuals.dart';
import '../widgets/responsive_page.dart';
import '../widgets/section_header.dart';

enum _TaskFilter { all, active, today, done }

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _controller = TextEditingController();
  _TaskFilter _filter = _TaskFilter.all;
  Timer? _timer;
  int _seconds = 25 * 60;
  bool _running = false;
  bool _focusMode = true;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_seconds <= 1) {
        timer.cancel();
        setState(() {
          _running = false;
          _focusMode = !_focusMode;
          _seconds = (_focusMode ? 25 : 5) * 60;
        });
      } else {
        setState(() => _seconds--);
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _seconds = (_focusMode ? 25 : 5) * 60;
    });
  }

  void _quickAddTask() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    context.read<WellnessStore>().addTask(title: value);
    _controller.clear();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<StudyTask> _applyFilter(List<StudyTask> tasks) {
    final today = DateTime.now();
    switch (_filter) {
      case _TaskFilter.all:
        return tasks;
      case _TaskFilter.active:
        return tasks.where((t) => !t.isCompleted).toList();
      case _TaskFilter.today:
        return tasks
            .where((t) => t.deadline != null && _isSameDay(t.deadline!, today))
            .toList();
      case _TaskFilter.done:
        return tasks.where((t) => t.isCompleted).toList();
    }
  }

  Future<void> _openTaskSheet({StudyTask? existing}) async {
    final titleController = TextEditingController(
      text: existing?.title ?? _controller.text.trim(),
    );
    var priority = existing?.priority ?? TaskPriority.gentle;
    DateTime? deadline = existing == null ? DateTime.now() : existing.deadline;
    var hasReminder = existing?.reminderTime != null;
    TimeOfDay reminderTime = existing?.reminderTime != null
        ? TimeOfDay.fromDateTime(existing!.reminderTime!)
        : const TimeOfDay(hour: 18, minute: 0);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final scheme = Theme.of(ctx).colorScheme;
            final textTheme = Theme.of(ctx).textTheme;

            Future<void> pickDate() async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: ctx,
                initialDate: deadline ?? now,
                firstDate: now.subtract(const Duration(days: 30)),
                lastDate: now.add(const Duration(days: 365 * 2)),
              );
              if (picked != null) {
                setSheetState(() => deadline = picked);
              }
            }

            Future<void> pickTime() async {
              final picked = await showTimePicker(
                context: ctx,
                initialTime: reminderTime,
              );
              if (picked != null) {
                setSheetState(() {
                  reminderTime = picked;
                  hasReminder = true;
                });
              }
            }

            final now = DateTime.now();
            final tomorrow = now.add(const Duration(days: 1));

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
                      existing == null ? 'Add a task' : 'Edit task',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: titleController,
                      autofocus: existing == null,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Task title',
                        hintText: 'What is one small step?',
                        prefixIcon: Icon(Icons.task_alt_outlined),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Priority', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in TaskPriority.values)
                          ChoiceChip(
                            label: Text(p.label),
                            selected: priority == p,
                            selectedColor: scheme.primaryContainer,
                            onSelected: (_) =>
                                setSheetState(() => priority = p),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Due date', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Today'),
                          selected: deadline != null &&
                              _isSameDay(deadline!, now),
                          onSelected: (_) =>
                              setSheetState(() => deadline = now),
                        ),
                        ChoiceChip(
                          label: const Text('Tomorrow'),
                          selected: deadline != null &&
                              _isSameDay(deadline!, tomorrow),
                          onSelected: (_) =>
                              setSheetState(() => deadline = tomorrow),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.calendar_today, size: 16),
                          label: Text(
                            deadline == null
                                ? 'Pick date'
                                : _formatShortDate(deadline!),
                          ),
                          onPressed: pickDate,
                        ),
                        if (deadline != null)
                          TextButton(
                            onPressed: () =>
                                setSheetState(() => deadline = null),
                            child: const Text('Clear date'),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Optional gentle reminder'),
                      subtitle: Text(
                        hasReminder
                            ? 'Soft nudge at ${reminderTime.format(ctx)} · no streak penalties'
                            : 'Only if a nudge would feel helpful',
                      ),
                      value: hasReminder,
                      onChanged: (value) =>
                          setSheetState(() => hasReminder = value),
                    ),
                    if (hasReminder)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: pickTime,
                          icon: const Icon(Icons.schedule_outlined),
                          label: Text('Time: ${reminderTime.format(ctx)}'),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton.icon(
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;

                        final baseDate = deadline ?? now;
                        final reminderDateTime = hasReminder
                            ? DateTime(
                                baseDate.year,
                                baseDate.month,
                                baseDate.day,
                                reminderTime.hour,
                                reminderTime.minute,
                              )
                            : null;

                        final store = context.read<WellnessStore>();
                        if (existing == null) {
                          store.addTask(
                            title: title,
                            priority: priority,
                            deadline: deadline,
                            reminderTime: reminderDateTime,
                          );
                          _controller.clear();
                        } else {
                          store.updateTask(
                            id: existing.id,
                            title: title,
                            priority: priority,
                            deadline: deadline,
                            clearDeadline: deadline == null,
                            reminderTime: reminderDateTime,
                            clearReminder: !hasReminder,
                          );
                        }
                        Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: Text(existing == null ? 'Add task' : 'Save changes'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(titleController.dispose);
  }

  void _breakItDown(List<StudyTask> activeTasks) {
    final targetController = TextEditingController(
      text: activeTasks.isNotEmpty ? activeTasks.first.title : '',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Let’s make it smaller',
                style: Theme.of(sheetContext).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text('Name the task that feels heavy right now:'),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: targetController,
                decoration: const InputDecoration(
                  labelText: 'Task',
                  hintText: 'e.g., Finish research essay',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _Step(
                number: '1',
                text: 'Open the file or brief for 2 minutes',
                recommended: true,
              ),
              const _Step(
                number: '2',
                text: 'Jot down three rough bullet points',
              ),
              const _Step(
                number: '3',
                text: 'Finish one tiny section, then pause',
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: () {
                  final name = targetController.text.trim();
                  final stepTitle = name.isEmpty
                      ? 'Open the file for 2 minutes'
                      : 'Open "$name" for 2 minutes';
                  context.read<WellnessStore>().addTask(
                        title: stepTitle,
                        priority: TaskPriority.gentle,
                      );
                  Navigator.pop(sheetContext);
                },
                child: const Text('Add the first gentle step'),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(targetController.dispose);
  }

  String _formatShortDate(DateTime date) {
    final now = DateTime.now();
    if (_isSameDay(date, now)) return 'Today';
    if (_isSameDay(date, now.add(const Duration(days: 1)))) return 'Tomorrow';
    final todayStart = DateTime(now.year, now.month, now.day);
    final dateStart = DateTime(date.year, date.month, date.day);
    if (dateStart.isBefore(todayStart)) {
      return 'Earlier · ${date.day}/${date.month}';
    }
    return '${date.day}/${date.month}';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<WellnessStore>();
    final allTasks = store.tasks;
    final filteredTasks = _applyFilter(allTasks);
    final activeTasks = allTasks.where((t) => !t.isCompleted).toList();
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ResponsiveListView(
      children: [
        Text('Make today manageable', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'One small step still counts.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      _focusMode
                          ? Icons.school_outlined
                          : Icons.free_breakfast_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _focusMode ? 'Focus session' : 'Short break',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _focusMode ? '25 min' : '5 min',
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  label: '$minutes minutes and $seconds seconds remaining',
                  child: Text(
                    '$minutes:$seconds',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _toggleTimer,
                        icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                        label: Text(_running ? 'Pause' : 'Start focus'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.filledTonal(
                      onPressed: _resetTimer,
                      tooltip: 'Reset timer',
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () => _breakItDown(activeTasks),
          icon: const Icon(Icons.auto_fix_high_outlined),
          label: const Text('Too overwhelmed? Break down a task'),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: 'Your tasks',
          trailing: Text(
            '${store.completedTaskCount}/${allTasks.length} done',
            style: textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in _TaskFilter.values) ...[
                ChoiceChip(
                  label: Text(
                    f.name[0].toUpperCase() + f.name.substring(1),
                  ),
                  selected: _filter == f,
                  selectedColor: scheme.primaryContainer,
                  onSelected: (_) => setState(() => _filter = f),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filteredTasks.isEmpty)
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text(
                _filter == _TaskFilter.done
                    ? 'No finished tasks yet. Small steps add up gently.'
                    : 'No tasks here right now. Add one when you feel ready.',
                style: textTheme.bodySmall,
              ),
            ),
          )
        else
          for (final task in filteredTasks)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: _TaskCard(
                task: task,
                dueLabel: task.deadline == null
                    ? null
                    : _formatShortDate(task.deadline!),
                reminderLabel: task.reminderTime == null
                    ? null
                    : _formatTime(task.reminderTime!),
                onToggle: () => store.toggleTask(task.id),
                onEdit: () => _openTaskSheet(existing: task),
                onDelete: () {
                  final deleted = task;
                  store.deleteTask(deleted.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: const Text('Task removed.'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () => store.restoreTask(deleted),
                        ),
                      ),
                    );
                },
              ),
            ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _quickAddTask(),
                decoration: const InputDecoration(
                  labelText: 'Add one small task',
                  prefixIcon: Icon(Icons.add),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton.filledTonal(
              onPressed: () => _openTaskSheet(),
              tooltip: 'Add with due date, priority or reminder',
              icon: const Icon(Icons.tune),
            ),
            const SizedBox(width: AppSpacing.xxs),
            IconButton.filled(
              onPressed: _quickAddTask,
              tooltip: 'Add task',
              icon: const Icon(Icons.arrow_upward),
            ),
          ],
        ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.dueLabel,
    required this.reminderLabel,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final StudyTask task;
  final String? dueLabel;
  final String? reminderLabel;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color priorityBg;
    final Color priorityFg;
    switch (task.priority) {
      case TaskPriority.gentle:
        priorityBg = isDark
            ? const Color(0xFF283A2D)
            : MindBloomPalette.successTint;
        priorityFg = isDark ? const Color(0xFFC5DFCA) : const Color(0xFF2E5035);
      case TaskPriority.focus:
        priorityBg = isDark
            ? const Color(0xFF23323C)
            : MindBloomPalette.infoTint;
        priorityFg = isDark ? const Color(0xFFC1DBEC) : const Color(0xFF26495E);
      case TaskPriority.important:
        priorityBg = isDark
            ? const Color(0xFF423121)
            : MindBloomPalette.warningTint;
        priorityFg = isDark ? const Color(0xFFF3D4AE) : const Color(0xFF6B421A);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: task.isCompleted,
                  onChanged: (_) => onToggle(),
                ),
                Expanded(
                  child: Text(
                    task.title,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.isCompleted
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit task',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
                IconButton(
                  tooltip: 'Delete task',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 20),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 48, right: 12),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: priorityBg,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      '${MoodVisuals.priorityEmoji(task.priority)} ${task.priority.label}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: priorityFg,
                      ),
                    ),
                  ),
                  if (dueLabel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            dueLabel!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (reminderLabel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 12,
                            color: scheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            reminderLabel!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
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

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.text,
    this.recommended = false,
  });

  final String number;
  final String text;
  final bool recommended;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(child: Text(number)),
        title: Text(text),
        subtitle: recommended ? const Text('A kind place to start') : null,
        trailing: recommended ? const Icon(Icons.recommend_outlined) : null,
      );
}
