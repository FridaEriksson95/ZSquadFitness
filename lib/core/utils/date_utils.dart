import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

/// Helpers for Firestore timestamps used in date filtering
extension TimestampX on Timestamp? {
  DateTime? toDateOrNull() => this?.toDate();

  bool get isPast {
    final d = toDateOrNull();
    if (d == null) return false;
    return d.isBefore(DateTime.now());
  }

  bool get isUpcomingOrToday {
    final d = toDateOrNull();
    if (d == null) return false;
    return !d.isBefore(DateTime.now());
  }
}

extension DateTimeX on DateTime {
  bool get isPast => isBefore(DateTime.now());
  bool get isUpcomingOrToday => !isBefore(DateTime.now());

  /// For example "31 jan 2027"
  String get shortSv =>
      DateFormat('d MMM yyyy', 'sv_SE').format(this).replaceAll('.', '');
}
