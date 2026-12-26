import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _Task {
  _Task(this.title, this.priority, {this.done = false});
  final String title;
  final String priority;
  bool done;
}

class _TasksPageState extends State<TasksPage> {
  final _tasks = [
    _Task('Review biology notes', 'Focus'),
    _Task('Email project partner', 'Important'),
    _Task('Refill water bottle', 'Gentle', done: true)
  ];
  final _controller = TextEditingController();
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

  void _addTask() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _tasks.add(_Task(value, 'Gentle'));
      _controller.clear();
    });
  }

  void _breakItDown() => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Let’s make it smaller',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                const Text(
                    'For “Finish research essay”, try these tiny steps:'),
                const SizedBox(height: 16),
                const _Step(
                    number: '1',
                    text: 'Open the assignment brief',
                    recommended: true),
                const _Step(number: '2', text: 'Write three rough headings'),
                const _Step(number: '3', text: 'Find one useful source'),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: () {
                      setState(() => _tasks.insert(
                          0, _Task('Open the assignment brief', 'Gentle')));
                      Navigator.pop(context);
                    },
                    child: const Text('Add the first step'))
              ])));

  @override
  Widget build(BuildContext context) {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    final scheme = Theme.of(context).colorScheme;
    return ResponsiveListView(
        children: [
          Text('Make today manageable',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text('One small step still counts.',
              style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          Card(
              color: scheme.primaryContainer,
              child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Row(children: [
                      Icon(_focusMode
                          ? Icons.school_outlined
                          : Icons.free_breakfast_outlined),
                      const SizedBox(width: 8),
                      Text(_focusMode ? 'Focus session' : 'Short break',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text(_focusMode ? '25 min' : '5 min')
                    ]),
                    const SizedBox(height: 14),
                    Semantics(
                        label:
                            '$minutes minutes and $seconds seconds remaining',
                        child: Text('$minutes:$seconds',
                            style: const TextStyle(
                                fontSize: 46,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.5))),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: FilledButton.icon(
                              onPressed: _toggleTimer,
                              icon: Icon(
                                  _running ? Icons.pause : Icons.play_arrow),
                              label: Text(_running ? 'Pause' : 'Start focus'))),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                          onPressed: _resetTimer,
                          tooltip: 'Reset timer',
                          icon: const Icon(Icons.refresh))
                    ]),
                  ]))),
          const SizedBox(height: 16),
          OutlinedButton.icon(
              onPressed: _breakItDown,
              icon: const Icon(Icons.auto_fix_high_outlined),
              label: const Text('Too overwhelmed? Break down a task')),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(
                child: Text('Today',
                    style: Theme.of(context).textTheme.titleLarge)),
            Text('${_tasks.where((t) => t.done).length}/${_tasks.length} done',
                style: Theme.of(context).textTheme.bodySmall)
          ]),
          const SizedBox(height: 10),
          for (final task in _tasks)
            Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                    child: CheckboxListTile(
                        value: task.done,
                        onChanged: (v) =>
                            setState(() => task.done = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(task.title,
                            style: TextStyle(
                                decoration: task.done
                                    ? TextDecoration.lineThrough
                                    : null)),
                        subtitle: Text(task.priority),
                        secondary: const Icon(Icons.drag_handle)))),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addTask(),
                    decoration: const InputDecoration(
                        labelText: 'Add one small task',
                        prefixIcon: Icon(Icons.add)))),
            const SizedBox(width: 8),
            IconButton.filled(
                onPressed: _addTask,
                tooltip: 'Add task',
                icon: const Icon(Icons.arrow_upward))
          ]),
        ]);
  }
}

class _Step extends StatelessWidget {
  const _Step(
      {required this.number, required this.text, this.recommended = false});
  final String number, text;
  final bool recommended;
  @override
  Widget build(BuildContext context) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text(number)),
      title: Text(text),
      subtitle: recommended ? const Text('A kind place to start') : null,
      trailing: recommended ? const Icon(Icons.recommend_outlined) : null);
}
