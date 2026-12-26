import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/wellness_storage.dart';
import '../models/wellness_models.dart';
import '../security/app_lock_service.dart';

class SelfCareSuggestion {
  const SelfCareSuggestion({
    required this.title,
    required this.message,
    required this.icon,
    required this.targetTabIndex,
    required this.actionLabel,
  });

  final String title;
  final String message;
  final IconData icon;
  final int targetTabIndex;
  final String actionLabel;
}

class WellnessStore extends ChangeNotifier {
  WellnessStore({
    WellnessStorage? storage,
    DateTime Function()? nowProvider,
  })  : _storage = storage ?? const SharedPrefsWellnessStorage(),
        _now = nowProvider ?? DateTime.now;

  final WellnessStorage _storage;
  final DateTime Function() _now;

  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<MoodEntry> _moods = [];
  List<StudyTask> _tasks = [];
  List<CalendarReminder> _reminders = [];
  List<JournalEntry> _journalEntries = [];
  SafetyPlan _safetyPlan = const SafetyPlan();
  UserProfileData _profile = const UserProfileData();
  String _themeName = 'MindBloom Pink';
  ThemeMode _themeMode = ThemeMode.system;
  String? _pinSalt;
  String? _pinHash;
  bool _isLocked = false;

  List<MoodEntry> get moods => List.unmodifiable(_moods);
  List<StudyTask> get tasks => List.unmodifiable(_tasks);
  List<CalendarReminder> get reminders => List.unmodifiable(_reminders);
  List<JournalEntry> get journalEntries => List.unmodifiable(_journalEntries);
  SafetyPlan get safetyPlan => _safetyPlan;
  UserProfileData get profile => _profile;
  String get themeName => _themeName;
  ThemeMode get themeMode => _themeMode;
  bool get isAppLockEnabled =>
      _pinSalt != null && _pinHash != null && _pinHash!.isNotEmpty;
  bool get isLocked => isAppLockEnabled && _isLocked;

  int get completedTaskCount => _tasks.where((t) => t.isCompleted).length;

  MoodEntry? get todayMood {
    final today = _now();
    for (final entry in _moods) {
      if (_isSameDay(entry.createdAt, today)) {
        return entry;
      }
    }
    return null;
  }

  List<StudyTask> get todayTasks {
    final today = _now();
    return _tasks.where((task) {
      if (task.deadline == null) return true;
      if (_isSameDay(task.deadline!, today)) return true;
      return !task.isCompleted && task.deadline!.isBefore(today);
    }).toList();
  }

  String greeting() {
    final hour = _now().hour;
    final prefix = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final name = _profile.firstName;
    return name == 'there' || name == 'Student' ? prefix : '$prefix, $name';
  }

  SelfCareSuggestion get selfCareSuggestion {
    final mood = todayMood?.level;
    if (mood == MoodLevel.veryLow || mood == MoodLevel.low) {
      return const SelfCareSuggestion(
        title: 'Take one gentle breath',
        message:
            'Today feels heavy. Drink a sip of water, drop your shoulders, and give yourself permission to slow down.',
        icon: Icons.air_outlined,
        targetTabIndex: 3,
        actionLabel: 'View support',
      );
    }
    if (mood == MoodLevel.okay) {
      return const SelfCareSuggestion(
        title: 'Pick just one small step',
        message:
            'A steady day does not need to be packed. Choose one light task, then take a five-minute screen break.',
        icon: Icons.spa_outlined,
        targetTabIndex: 2,
        actionLabel: 'Open plan',
      );
    }
    if (mood == MoodLevel.good || mood == MoodLevel.great) {
      return const SelfCareSuggestion(
        title: 'Notice what helped today',
        message:
            'Write one quick line about what went well so you can revisit it on a harder day.',
        icon: Icons.wb_sunny_outlined,
        targetTabIndex: 1,
        actionLabel: 'Add a note',
      );
    }
    final hour = _now().hour;
    if (hour >= 20 || hour < 5) {
      return const SelfCareSuggestion(
        title: 'Wind down softly',
        message:
            'Dim your screen for a few minutes and write down tomorrow’s single most important step.',
        icon: Icons.nights_stay_outlined,
        targetTabIndex: 2,
        actionLabel: 'Plan lightly',
      );
    }
    return const SelfCareSuggestion(
      title: 'Pause for 10 seconds',
      message:
          'Check in with your mood whenever you are ready. There is no right answer and no streak to keep.',
      icon: Icons.favorite_border,
      targetTabIndex: 1,
      actionLabel: 'Check in',
    );
  }

  Future<void> load() async {
    try {
      final raw = await _storage.read();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _applyJson(decoded);
      } else {
        _seedDefaults();
      }
    } catch (_) {
      _seedDefaults();
    }
    _loaded = true;
    notifyListeners();
  }

  void _seedDefaults() {
    final now = _now();
    _moods = [
      MoodEntry(
        id: 'seed-mood-1',
        createdAt: now.subtract(const Duration(days: 1)),
        level: MoodLevel.good,
        tags: const ['Sleep'],
        privateNote: 'Felt steadier after going to bed earlier.',
      ),
      MoodEntry(
        id: 'seed-mood-2',
        createdAt: now.subtract(const Duration(days: 2)),
        level: MoodLevel.okay,
        tags: const ['Exam stress'],
      ),
      MoodEntry(
        id: 'seed-mood-3',
        createdAt: now.subtract(const Duration(days: 3)),
        level: MoodLevel.great,
        tags: const ['Friends'],
      ),
    ];
    _tasks = [
      StudyTask(
        id: 'seed-task-1',
        title: 'Review lecture notes (15 min)',
        priority: TaskPriority.focus,
        deadline: now,
      ),
      StudyTask(
        id: 'seed-task-2',
        title: 'Message project partner',
        priority: TaskPriority.important,
        deadline: now,
      ),
      StudyTask(
        id: 'seed-task-3',
        title: 'Refill water bottle',
        priority: TaskPriority.gentle,
        deadline: now,
        completedAt: now,
      ),
    ];
    _reminders = [];
    _journalEntries = [];
    _profile = const UserProfileData();
  }

  void _applyJson(Map<String, dynamic> json) {
    _moods = (json['moods'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(MoodEntry.fromJson)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    _tasks = (json['tasks'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(StudyTask.fromJson)
        .toList();

    _reminders = (json['reminders'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(CalendarReminder.fromJson)
        .toList();

    _journalEntries = (json['journalEntries'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(JournalEntry.fromJson)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final safetyJson = json['safetyPlan'];
    if (safetyJson is Map<String, dynamic>) {
      _safetyPlan = SafetyPlan.fromJson(safetyJson);
    }

    final profileJson = json['profile'];
    if (profileJson is Map<String, dynamic>) {
      _profile = UserProfileData.fromJson(profileJson);
    }

    _themeName = json['themeName'] as String? ?? 'MindBloom Pink';
    final modeName = json['themeMode'] as String?;
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == modeName,
      orElse: () => ThemeMode.system,
    );

    final salt = json['pinSalt'] as String?;
    final hash = json['pinHash'] as String?;
    if (salt != null && salt.isNotEmpty && hash != null && hash.isNotEmpty) {
      _pinSalt = salt;
      _pinHash = hash;
      _isLocked = true;
    } else {
      _pinSalt = null;
      _pinHash = null;
      _isLocked = false;
    }
  }

  Map<String, dynamic> toJson({bool includeSecrets = true}) => {
        'version': 1,
        'exportedAt': _now().toIso8601String(),
        'moods': _moods.map((e) => e.toJson()).toList(),
        'tasks': _tasks.map((e) => e.toJson()).toList(),
        'reminders': _reminders.map((e) => e.toJson()).toList(),
        'journalEntries': _journalEntries.map((e) => e.toJson()).toList(),
        'safetyPlan': _safetyPlan.toJson(),
        'profile': _profile.toJson(),
        'themeName': _themeName,
        'themeMode': _themeMode.name,
        if (includeSecrets && _pinSalt != null) 'pinSalt': _pinSalt,
        if (includeSecrets && _pinHash != null) 'pinHash': _pinHash,
      };

  String exportJson() => const JsonEncoder.withIndent('  ')
      .convert(toJson(includeSecrets: false));

  Future<void> _persist() async {
    try {
      await _storage.write(jsonEncode(toJson()));
    } catch (_) {
      // Keep UI responsive even if local storage fails unexpectedly.
    }
  }

  void addMood({
    required MoodLevel level,
    List<String> tags = const [],
    String? privateNote,
  }) {
    final cleanedNote = privateNote?.trim();
    _moods.insert(
      0,
      MoodEntry(
        id: _newId('mood'),
        createdAt: _now(),
        level: level,
        tags: List.unmodifiable(tags),
        privateNote:
            cleanedNote == null || cleanedNote.isEmpty ? null : cleanedNote,
      ),
    );
    notifyListeners();
    unawaited(_persist());
  }

  void updateMood({
    required String id,
    required MoodLevel level,
    List<String> tags = const [],
    String? privateNote,
  }) {
    final index = _moods.indexWhere((m) => m.id == id);
    if (index == -1) return;
    final cleanedNote = privateNote?.trim();
    _moods[index] = MoodEntry(
      id: _moods[index].id,
      createdAt: _moods[index].createdAt,
      level: level,
      tags: List.unmodifiable(tags),
      privateNote:
          cleanedNote == null || cleanedNote.isEmpty ? null : cleanedNote,
    );
    notifyListeners();
    unawaited(_persist());
  }

  void deleteMood(String id) {
    _moods.removeWhere((m) => m.id == id);
    notifyListeners();
    unawaited(_persist());
  }

  void restoreMood(MoodEntry entry) {
    _moods.add(entry);
    _moods.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    unawaited(_persist());
  }

  void addTask({
    required String title,
    TaskPriority priority = TaskPriority.gentle,
    DateTime? deadline,
    DateTime? reminderTime,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _tasks.insert(
      0,
      StudyTask(
        id: _newId('task'),
        title: trimmed,
        priority: priority,
        deadline: deadline ?? _now(),
        reminderTime: reminderTime,
      ),
    );
    notifyListeners();
    unawaited(_persist());
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = _tasks[index];
    _tasks[index] = current.isCompleted
        ? current.copyWith(clearCompletedAt: true)
        : current.copyWith(completedAt: _now());
    notifyListeners();
    unawaited(_persist());
  }

  void updateTask({
    required String id,
    required String title,
    required TaskPriority priority,
    DateTime? deadline,
    bool clearDeadline = false,
    DateTime? reminderTime,
    bool clearReminder = false,
  }) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _tasks[index] = _tasks[index].copyWith(
      title: trimmed,
      priority: priority,
      deadline: deadline,
      clearDeadline: clearDeadline,
      reminderTime: reminderTime,
      clearReminder: clearReminder,
    );
    notifyListeners();
    unawaited(_persist());
  }

  List<StudyTask> tasksForDay(DateTime day) {
    return _tasks
        .where((t) => t.deadline != null && _isSameDay(t.deadline!, day))
        .toList();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    unawaited(_persist());
  }

  void restoreTask(StudyTask task) {
    _tasks.insert(0, task);
    notifyListeners();
    unawaited(_persist());
  }

  void addReminder({required DateTime date, required String title}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _reminders.add(
      CalendarReminder(
        id: _newId('rem'),
        date: date,
        title: trimmed,
      ),
    );
    notifyListeners();
    unawaited(_persist());
  }

  void deleteReminder(String id) {
    _reminders.removeWhere((r) => r.id == id);
    notifyListeners();
    unawaited(_persist());
  }

  void restoreReminder(CalendarReminder reminder) {
    _reminders.add(reminder);
    notifyListeners();
    unawaited(_persist());
  }

  List<CalendarReminder> remindersForDay(DateTime day) {
    return _reminders.where((r) => _isSameDay(r.date, day)).toList();
  }

  void addJournalEntry({required String body, String? prompt}) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    _journalEntries.insert(
      0,
      JournalEntry(
        id: _newId('journal'),
        createdAt: _now(),
        body: trimmed,
        prompt: prompt,
      ),
    );
    notifyListeners();
    unawaited(_persist());
  }

  void deleteJournalEntry(String id) {
    _journalEntries.removeWhere((e) => e.id == id);
    notifyListeners();
    unawaited(_persist());
  }

  void restoreJournalEntry(JournalEntry entry) {
    _journalEntries.add(entry);
    _journalEntries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    unawaited(_persist());
  }

  void updateProfile(UserProfileData profile) {
    _profile = profile;
    notifyListeners();
    unawaited(_persist());
  }

  void updateAppearance({String? themeName, ThemeMode? themeMode}) {
    if (themeName != null) _themeName = themeName;
    if (themeMode != null) _themeMode = themeMode;
    notifyListeners();
    unawaited(_persist());
  }

  void updateSafetyPlan(SafetyPlan plan) {
    _safetyPlan = plan;
    notifyListeners();
    unawaited(_persist());
  }

  bool enableAppLock(String pin) {
    if (!AppLockService.isValidPin(pin)) return false;
    final salt = AppLockService.generateSalt();
    _pinSalt = salt;
    _pinHash = AppLockService.hashPin(pin, salt);
    _isLocked = false;
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  bool verifyAppLockPin(String pin) {
    if (!isAppLockEnabled) return true;
    return AppLockService.verifyPin(
      pin: pin,
      salt: _pinSalt!,
      expectedHash: _pinHash!,
    );
  }

  bool disableAppLock(String currentPin) {
    if (!verifyAppLockPin(currentPin)) return false;
    _pinSalt = null;
    _pinHash = null;
    _isLocked = false;
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  void lockApp() {
    if (!isAppLockEnabled || _isLocked) return;
    _isLocked = true;
    notifyListeners();
  }

  bool unlockApp(String pin) {
    if (!isAppLockEnabled) return true;
    if (!verifyAppLockPin(pin)) return false;
    _isLocked = false;
    notifyListeners();
    return true;
  }

  Future<void> clearAllData() async {
    _moods = [];
    _tasks = [];
    _reminders = [];
    _journalEntries = [];
    _safetyPlan = const SafetyPlan();
    _profile = const UserProfileData();
    _pinSalt = null;
    _pinHash = null;
    _isLocked = false;
    await _storage.clear();
    notifyListeners();
  }

  String _newId(String prefix) =>
      '$prefix-${_now().microsecondsSinceEpoch}-${_moods.length + _tasks.length + _reminders.length + _journalEntries.length}';

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
