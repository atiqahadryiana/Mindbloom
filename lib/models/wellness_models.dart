enum MoodLevel { veryLow, low, okay, good, great }

class MoodEntry {
  const MoodEntry(
      {required this.id,
      required this.createdAt,
      required this.level,
      this.tags = const [],
      this.privateNote});
  final String id;
  final DateTime createdAt;
  final MoodLevel level;
  final List<String> tags;
  final String? privateNote;
}

enum TaskPriority { gentle, focus, important }

class StudyTask {
  const StudyTask(
      {required this.id,
      required this.title,
      required this.priority,
      this.deadline,
      this.completedAt});
  final String id;
  final String title;
  final TaskPriority priority;
  final DateTime? deadline;
  final DateTime? completedAt;
}

class HabitLog {
  const HabitLog(
      {required this.habitId, required this.date, required this.completed});
  final String habitId;
  final DateTime date;
  final bool completed;
}

class JournalEntry {
  const JournalEntry(
      {required this.id,
      required this.createdAt,
      required this.body,
      this.prompt});
  final String id;
  final DateTime createdAt;
  final String body;
  final String? prompt;
}

class SafetyPlan {
  const SafetyPlan(
      {this.warningSigns = const [],
      this.copingSteps = const [],
      this.trustedContactName,
      this.trustedContactPhone,
      this.safePlaces = const []});
  final List<String> warningSigns;
  final List<String> copingSteps;
  final String? trustedContactName;
  final String? trustedContactPhone;
  final List<String> safePlaces;
}
