import '../../models/wellness_models.dart';

class MoodDayPoint {
  const MoodDayPoint({
    required this.date,
    required this.entries,
  });

  final DateTime date;
  final List<MoodEntry> entries;

  bool get hasEntries => entries.isNotEmpty;
  int get count => entries.length;

  MoodLevel? get latestMood => hasEntries ? entries.first.level : null;

  double? get averageScore {
    if (!hasEntries) return null;
    final total = entries.fold<int>(0, (sum, e) => sum + e.level.index + 1);
    return total / entries.length;
  }
}

class MoodAnalytics {
  const MoodAnalytics._();

  static String weekdayInitial(DateTime date) {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return labels[date.weekday - 1];
  }

  static String weekdayName(DateTime date) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[date.weekday - 1];
  }

  static List<MoodDayPoint> weeklySeries(
    List<MoodEntry> entries,
    DateTime today,
  ) {
    return _seriesForDays(entries, today, 7);
  }

  static List<MoodDayPoint> monthlySeries(
    List<MoodEntry> entries,
    DateTime today,
  ) {
    return _seriesForDays(entries, today, 30);
  }

  static List<MoodDayPoint> _seriesForDays(
    List<MoodEntry> entries,
    DateTime today,
    int days,
  ) {
    final end = DateTime(today.year, today.month, today.day);
    final result = <MoodDayPoint>[];

    for (var offset = days - 1; offset >= 0; offset--) {
      final day = end.subtract(Duration(days: offset));
      final dayEntries = entries
          .where((e) =>
              e.createdAt.year == day.year &&
              e.createdAt.month == day.month &&
              e.createdAt.day == day.day)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      result.add(MoodDayPoint(date: day, entries: dayEntries));
    }

    return result;
  }

  static List<MoodEntry> entriesInDays(
    List<MoodEntry> entries,
    DateTime today,
    int days,
  ) {
    final end = DateTime(today.year, today.month, today.day);
    final start = end.subtract(Duration(days: days - 1));
    return entries.where((entry) {
      final d = DateTime(
        entry.createdAt.year,
        entry.createdAt.month,
        entry.createdAt.day,
      );
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();
  }

  static List<MapEntry<String, int>> topTags(
    List<MoodEntry> entries, {
    int limit = 3,
  }) {
    final counts = <String, int>{};
    for (final entry in entries) {
      for (final tag in entry.tags) {
        final cleaned = tag.trim();
        if (cleaned.isEmpty) continue;
        counts[cleaned] = (counts[cleaned] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return sorted.take(limit).toList();
  }

  static String gentleSummary(
    List<MoodEntry> periodEntries, {
    required bool isMonthly,
  }) {
    final periodLabel = isMonthly ? 'past 30 days' : 'past 7 days';
    if (periodEntries.isEmpty) {
      return 'No check-ins in the $periodLabel yet. Whenever you feel ready, '
          'a quick tap helps you notice what supports you.';
    }

    final count = periodEntries.length;
    final avg = periodEntries.fold<int>(
          0,
          (sum, e) => sum + e.level.index + 1,
        ) /
        count;

    final tone = avg >= 4.0
        ? 'mostly bright'
        : avg >= 3.0
            ? 'fairly steady'
            : avg >= 2.0
                ? 'a bit mixed or heavy'
                : 'quite heavy';

    final tags = topTags(periodEntries, limit: 1);
    final tagNote = tags.isEmpty
        ? ''
        : ' A frequent context you noted was "${tags.first.key}".';

    final entryWord = count == 1 ? 'check-in' : 'check-ins';
    return 'You logged $count $entryWord in the $periodLabel, feeling $tone '
        'overall.$tagNote This is a gentle reflection, not a diagnosis.';
  }
}
