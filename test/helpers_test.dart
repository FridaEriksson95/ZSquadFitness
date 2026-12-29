import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:zsquadfitness/core/utils/phone_validator.dart';
import 'package:zsquadfitness/features/admin/helpers/upload_class_helper.dart';
import 'package:zsquadfitness/features/profile/helpers/profile_stats_helper.dart';

void main() {
  setUpAll(() => initializeDateFormatting('sv_SE', null));

  group('UploadClassHelper', () {
    test('combines picked date with the start of the time range', () {
      final result = UploadClassHelper.combineDateAndTime(
        date: DateTime(2027, 1, 13),
        timeTextRaw: '17.30 - 18.30',
      );
      expect(result, DateTime(2027, 1, 13, 17, 30));
    });

    test('parses Swedish date text with weekday prefix', () {
      final result = UploadClassHelper.parseClassDateTime(
        dateTextRaw: 'Onsdag 13 januari',
        timeTextRaw: '17.00 - 18.00',
        nowOverride: DateTime(2027, 1, 1),
      );
      expect(result, DateTime(2027, 1, 13, 17));
    });

    test('rolls over to next year when the date has passed', () {
      final result = UploadClassHelper.parseClassDateTime(
        dateTextRaw: '3 januari',
        timeTextRaw: '',
        nowOverride: DateTime(2026, 12, 27),
      );
      expect(result, DateTime(2027, 1, 3));
    });

    test('returns null for unknown month', () {
      final result = UploadClassHelper.parseClassDateTime(
        dateTextRaw: '3 foo',
        timeTextRaw: '',
      );
      expect(result, isNull);
    });

    test('formats display date with capital weekday', () {
      expect(
        UploadClassHelper.formatSwedishDisplayDate(DateTime(2027, 3, 14)),
        'Söndag 14 mars',
      );
    });
  });

  group('validatePhone', () {
    test('accepts Swedish mobile numbers with spaces or dashes', () {
      expect(validatePhone('070-123 45 67'), isNull);
      expect(validatePhone('0701234567'), isNull);
    });

    test('rejects empty, short and non-mobile numbers', () {
      expect(validatePhone(''), isNotNull);
      expect(validatePhone('07012'), isNotNull);
      expect(validatePhone('0211234567'), isNotNull);
    });
  });

  group('ProfileStatsHelper', () {
    test('month buckets end with the current month', () {
      final buckets = ProfileStatsHelper.monthBuckets(3);
      final now = DateTime.now();
      expect(buckets.length, 3);
      expect(buckets.last, DateTime(now.year, now.month, 1));
      expect(buckets.first, DateTime(now.year, now.month - 2, 1));
    });

    test('month labels are Swedish', () {
      expect(ProfileStatsHelper.monthLabelSv(DateTime(2027, 5, 1)), 'maj');
      expect(ProfileStatsHelper.monthLabelSv(DateTime(2027, 10, 1)), 'okt');
    });

    test('ISO week numbers match the Swedish calendar', () {
      expect(ProfileStatsHelper.isoWeekNumber(DateTime(2026, 12, 29)), 53);
      expect(ProfileStatsHelper.isoWeekNumber(DateTime(2027, 1, 4)), 1);
      expect(ProfileStatsHelper.isoWeekNumber(DateTime(2027, 1, 3)), 53);
      expect(ProfileStatsHelper.isoWeekNumber(DateTime(2027, 6, 16)), 24);
    });

    test('week buckets start on Mondays and end with the current week', () {
      final buckets = ProfileStatsHelper.weekBuckets(
        4,
        now: DateTime(2027, 1, 13, 20),
      );
      expect(buckets, [
        DateTime(2026, 12, 21),
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 4),
        DateTime(2027, 1, 11),
      ]);
    });

    test('weekly counts use calendar weeks and skip future classes', () {
      final now = DateTime(2027, 1, 13, 20);
      final buckets = ProfileStatsHelper.weekBuckets(2, now: now);
      final counts = ProfileStatsHelper.weeklyCountsForDates(
        [
          DateTime(2027, 1, 3, 10),
          DateTime(2027, 1, 4, 18),
          DateTime(2027, 1, 10, 10),
          DateTime(2027, 1, 11, 18),
          DateTime(2027, 1, 13, 21),
          null,
        ],
        buckets,
        now: now,
      );
      expect(counts, [2, 1]);
    });
  });
}
