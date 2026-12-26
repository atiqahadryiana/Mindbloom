import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;
  final TextEditingController _eventController = TextEditingController();

  @override
  void dispose() {
    _eventController.dispose();
    super.dispose();
  }

  void _addEvent(DateTime date) {
    final title = _eventController.text.trim();
    if (title.isEmpty) return;

    context.read<WellnessStore>().addReminder(date: date, title: title);
    _eventController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<WellnessStore>();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selected = selectedDay ?? DateTime.now();
    final selectedEvents = store.remindersForDay(selected);
    final selectedTasks = store.tasksForDay(selected);

    return ResponsiveListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: TableCalendar(
              firstDay: DateTime.utc(2020),
              lastDay: DateTime.utc(2030),
              focusedDay: focusedDay,
              selectedDayPredicate: (day) => isSameDay(selectedDay, day),
              onDaySelected: (selected, focused) {
                setState(() {
                  selectedDay = selected;
                  focusedDay = focused;
                });
              },
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                defaultTextStyle: TextStyle(color: scheme.onSurface),
                weekendTextStyle: TextStyle(color: scheme.primary),
                todayDecoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
                selectedDecoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: TextStyle(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
                weekendStyle: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              headerStyle: HeaderStyle(
                titleCentered: true,
                titleTextStyle: textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                formatButtonVisible: false,
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: scheme.primary,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: scheme.primary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: AppRadii.input,
                  ),
                  child: Icon(
                    Icons.event_available,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedDay == null ? 'Today' : 'Selected date',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${selected.day}/${selected.month}/${selected.year}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add a gentle reminder', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _eventController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addEvent(selected),
                        decoration: const InputDecoration(
                          labelText: 'Reminder',
                          hintText: 'Counselling, study, rest...',
                          prefixIcon: Icon(Icons.event_note),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.filled(
                      tooltip: 'Add reminder',
                      onPressed: () => _addEvent(selected),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Tasks due', style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        if (selectedTasks.isEmpty)
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text(
                'No tasks due on this day.',
                style: textTheme.bodySmall,
              ),
            ),
          )
        else
          ...selectedTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Card(
                child: CheckboxListTile(
                  value: task.isCompleted,
                  onChanged: (_) => store.toggleTask(task.id),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(task.priority.label),
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Text('Selected day reminders', style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        if (selectedEvents.isEmpty)
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text(
                'No reminders for this day yet.',
                style: textTheme.bodySmall,
              ),
            ),
          )
        else
          ...selectedEvents.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Card(
                child: ListTile(
                  leading: Icon(
                    Icons.notifications_none,
                    color: scheme.primary,
                  ),
                  title: Text(event.title),
                  trailing: IconButton(
                    tooltip: 'Delete reminder',
                    onPressed: () {
                      final deleted = event;
                      final storeRef = context.read<WellnessStore>();
                      storeRef.deleteReminder(deleted.id);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: const Text('Reminder removed.'),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () => storeRef.restoreReminder(deleted),
                            ),
                          ),
                        );
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
