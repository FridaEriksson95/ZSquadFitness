import 'package:cloud_firestore/cloud_firestore.dart';

/// Helper for profile statistics charts (admin and user)
class ProfileStatsHelper {
  static const List<int> userWeekOptions = [4, 8, 12];
  static const List<int> adminMonthOptions = [2, 3, 4];

  static List<DateTime> monthBuckets(int months) {
    final now = DateTime.now();
    final buckets = <DateTime>[];
    for (int i = months - 1; i >= 0; i--) {
      buckets.add(DateTime(now.year, now.month - i, 1));
    }
    return buckets;
  }

  static String monthLabelSv(DateTime d) {
    const names = [
      'jan',
      'feb',
      'mar',
      'apr',
      'maj',
      'jun',
      'jul',
      'aug',
      'sep',
      'okt',
      'nov',
      'dec',
    ];
    return names[d.month - 1];
  }

  /// Sums booked spots per month for completed classes only
  static List<int> monthlyClientCounts(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    List<DateTime> buckets,
  ) {
    final counts = List<int>.filled(buckets.length, 0);
    final now = DateTime.now();

    final first = buckets.first;
    final firstKey = first.year * 12 + first.month;

    for (final doc in docs) {
      final data = doc.data();
      final ts = data['dateRaw'] as Timestamp?;
      if (ts == null) continue;

      final date = ts.toDate();
      if (date.isAfter(now)) continue;

      final key = date.year * 12 + date.month;
      final idx = key - firstKey;
      if (idx < 0 || idx >= counts.length) continue;

      final booked = (data['spotsBooked'] ?? 0) as int;
      counts[idx] += booked;
    }
    return counts;
  }

  /// Mondays of the last [weeks] calendar weeks, ending with the current week
  static List<DateTime> weekBuckets(int weeks, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final monday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    return [
      for (int i = weeks - 1; i >= 0; i--)
        DateTime(monday.year, monday.month, monday.day - 7 * i),
    ];
  }

  /// ISO 8601 week number, as used in Swedish calendars
  static int isoWeekNumber(DateTime date) {
    final d = DateTime.utc(date.year, date.month, date.day);
    final thursday = d.add(Duration(days: 4 - d.weekday));
    final firstDayOfYear = DateTime.utc(thursday.year, 1, 1);
    return thursday.difference(firstDayOfYear).inDays ~/ 7 + 1;
  }

  /// Counts completed bookings per calendar week in [buckets]
  static List<int> weeklyCompletedCounts(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    List<DateTime> buckets, {
    DateTime? now,
  }) {
    return weeklyCountsForDates(
      docs.map((d) => (d.data()['dateRaw'] as Timestamp?)?.toDate()),
      buckets,
      now: now,
    );
  }

  static List<int> weeklyCountsForDates(
    Iterable<DateTime?> dates,
    List<DateTime> buckets, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final counts = List<int>.filled(buckets.length, 0);
    for (final date in dates) {
      if (date == null || date.isAfter(current)) continue;
      for (int i = buckets.length - 1; i >= 0; i--) {
        if (!date.isBefore(buckets[i])) {
          final end = DateTime(
            buckets[i].year,
            buckets[i].month,
            buckets[i].day + 7,
          );
          if (date.isBefore(end)) counts[i]++;
          break;
        }
      }
    }
    return counts;
  }
}
