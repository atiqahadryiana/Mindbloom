enum MoodLevel {
  veryLow('Very low'),
  low('Low'),
  okay('Okay'),
  good('Good'),
  great('Great');

  const MoodLevel(this.label);
  final String label;

  static MoodLevel fromName(String? value) {
    return MoodLevel.values.firstWhere(
      (level) => level.name == value,
      orElse: () => MoodLevel.okay,
    );
  }
}

class MoodEntry {
  const MoodEntry({
    required this.id,
    required this.createdAt,
    required this.level,
    this.tags = const [],
    this.privateNote,
  });

  final String id;
  final DateTime createdAt;
  final MoodLevel level;
  final List<String> tags;
  final String? privateNote;

  MoodEntry copyWith({
    String? id,
    DateTime? createdAt,
    MoodLevel? level,
    List<String>? tags,
    String? privateNote,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      level: level ?? this.level,
      tags: tags ?? this.tags,
      privateNote: privateNote ?? this.privateNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'level': level.name,
        'tags': tags,
        'privateNote': privateNote,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        level: MoodLevel.fromName(json['level'] as String?),
        tags: (json['tags'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        privateNote: json['privateNote'] as String?,
      );
}

enum TaskPriority {
  gentle('Gentle'),
  focus('Focus'),
  important('Important');

  const TaskPriority(this.label);
  final String label;

  static TaskPriority fromName(String? value) {
    return TaskPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => TaskPriority.gentle,
    );
  }
}

class StudyTask {
  const StudyTask({
    required this.id,
    required this.title,
    required this.priority,
    this.deadline,
    this.reminderTime,
    this.completedAt,
  });

  final String id;
  final String title;
  final TaskPriority priority;
  final DateTime? deadline;
  final DateTime? reminderTime;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  StudyTask copyWith({
    String? id,
    String? title,
    TaskPriority? priority,
    DateTime? deadline,
    bool clearDeadline = false,
    DateTime? reminderTime,
    bool clearReminder = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return StudyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
      reminderTime:
          clearReminder ? null : (reminderTime ?? this.reminderTime),
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'deadline': deadline?.toIso8601String(),
        'reminderTime': reminderTime?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        priority: TaskPriority.fromName(json['priority'] as String?),
        deadline: DateTime.tryParse(json['deadline'] as String? ?? ''),
        reminderTime: DateTime.tryParse(json['reminderTime'] as String? ?? ''),
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
      );
}

class HabitLog {
  const HabitLog({
    required this.habitId,
    required this.date,
    required this.completed,
  });

  final String habitId;
  final DateTime date;
  final bool completed;

  Map<String, dynamic> toJson() => {
        'habitId': habitId,
        'date': date.toIso8601String(),
        'completed': completed,
      };

  factory HabitLog.fromJson(Map<String, dynamic> json) => HabitLog(
        habitId: json['habitId'] as String? ?? '',
        date:
            DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        completed: json['completed'] as bool? ?? false,
      );
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.createdAt,
    required this.body,
    this.prompt,
  });

  final String id;
  final DateTime createdAt;
  final String body;
  final String? prompt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'body': body,
        'prompt': prompt,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        body: json['body'] as String? ?? '',
        prompt: json['prompt'] as String?,
      );
}

class SafetyPlan {
  const SafetyPlan({
    this.warningSigns = const [],
    this.copingSteps = const [],
    this.trustedContactName,
    this.trustedContactPhone,
    this.safePlaces = const [],
  });

  final List<String> warningSigns;
  final List<String> copingSteps;
  final String? trustedContactName;
  final String? trustedContactPhone;
  final List<String> safePlaces;

  Map<String, dynamic> toJson() => {
        'warningSigns': warningSigns,
        'copingSteps': copingSteps,
        'trustedContactName': trustedContactName,
        'trustedContactPhone': trustedContactPhone,
        'safePlaces': safePlaces,
      };

  factory SafetyPlan.fromJson(Map<String, dynamic> json) => SafetyPlan(
        warningSigns: (json['warningSigns'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        copingSteps: (json['copingSteps'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        trustedContactName: json['trustedContactName'] as String?,
        trustedContactPhone: json['trustedContactPhone'] as String?,
        safePlaces: (json['safePlaces'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

class CalendarReminder {
  const CalendarReminder({
    required this.id,
    required this.date,
    required this.title,
  });

  final String id;
  final DateTime date;
  final String title;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'title': title,
      };

  factory CalendarReminder.fromJson(Map<String, dynamic> json) =>
      CalendarReminder(
        id: json['id'] as String? ?? '',
        date:
            DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        title: json['title'] as String? ?? '',
      );
}

class UserProfileData {
  const UserProfileData({
    this.name = 'Student',
    this.email = '',
    this.age = '',
    this.reminderNote = 'Optional daily check-in at 8:00 PM',
  });

  final String name;
  final String email;
  final String age;
  final String reminderNote;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  UserProfileData copyWith({
    String? name,
    String? email,
    String? age,
    String? reminderNote,
  }) {
    return UserProfileData(
      name: name ?? this.name,
      email: email ?? this.email,
      age: age ?? this.age,
      reminderNote: reminderNote ?? this.reminderNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'age': age,
        'reminderNote': reminderNote,
      };

  factory UserProfileData.fromJson(Map<String, dynamic> json) =>
      UserProfileData(
        name: json['name'] as String? ?? 'Student',
        email: json['email'] as String? ?? '',
        age: json['age'] as String? ?? '',
        reminderNote: json['reminderNote'] as String? ??
            'Optional daily check-in at 8:00 PM',
      );
}
