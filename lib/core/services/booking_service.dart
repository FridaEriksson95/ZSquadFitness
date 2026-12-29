import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/confirmation_status.dart';

/// Result of a repeat booking, used to tell the user what was skipped
class RepeatBookingResult {
  final int booked;
  final int full;

  const RepeatBookingResult({this.booked = 0, this.full = 0});
}

class BookingService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  User? get currentUser => _auth.currentUser;

  /// Bookings use the class id as document id so a user can only book a class once.
  /// firestore.rules relies on this to verify spotsBooked changes.
  DocumentReference<Map<String, dynamic>> _bookingRef(
    String userId,
    String classId,
  ) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('bookings')
        .doc(classId);
  }

  Map<String, dynamic> _bookingData({
    required String classId,
    required Map<String, dynamic> classData,
    required bool sendConfirmation,
  }) {
    return {
      'classId': classId,
      'title': classData['title'],
      'date': classData['date'],
      'time': classData['time'],
      'dateRaw': classData['dateRaw'],
      'locationName': classData['locationName'],
      'locationAddress': classData['locationAddress'],
      'room': classData['room'] ?? '',
      'sendConfirmation': sendConfirmation,
      'confirmationStatus': sendConfirmation
          ? ConfirmationStatus.pending
          : ConfirmationStatus.skipped,
      'bookedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Cancel booking and delete from bookingRef in Firestore
  Future<void> cancelBooking({
    required DocumentReference bookingRef,
    required String classId,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final classRef = _firestore.collection('classes').doc(classId);
      final classSnap = await transaction.get(classRef);

      final booked = classSnap.data()?['spotsBooked'] ?? 0;
      if (booked > 0) {
        transaction.update(classRef, {'spotsBooked': booked - 1});
      }

      transaction.delete(bookingRef);
    });
  }

  /// Book one class only and add data in Firestore
  Future<void> bookSingleClass({
    required User user,
    required String classId,
    required bool sendConfirmation,
  }) async {
    final classRef = _firestore.collection('classes').doc(classId);
    final bookingRef = _bookingRef(user.uid, classId);

    await _firestore.runTransaction((transaction) async {
      final classSnapshot = await transaction.get(classRef);
      final bookingSnapshot = await transaction.get(bookingRef);

      if (!classSnapshot.exists) {
        throw AppStrings.classRemoved;
      }
      if (bookingSnapshot.exists) {
        throw AppStrings.alreadyBooked;
      }

      final classData = classSnapshot.data()!;
      final currentBooked = classData['spotsBooked'] ?? 0;
      final total = classData['spotsTotal'] ?? 0;

      if (currentBooked >= total) {
        throw AppStrings.classFull;
      }

      transaction.update(classRef, {'spotsBooked': currentBooked + 1});
      transaction.set(
        bookingRef,
        _bookingData(
          classId: classId,
          classData: classData,
          sendConfirmation: sendConfirmation,
        ),
      );
    });
  }

  /// Books the same class type on the chosen weekday for the coming weeks.
  /// Classes that are full or already booked are skipped.
  Future<RepeatBookingResult> bookRepeatingClasses({
    required Map<String, dynamic> baseClassData,
    required int weeks,
    required int targetWeekday,
    required bool sendConfirmation,
  }) async {
    final user = currentUser;
    if (user == null || weeks <= 0) return const RepeatBookingResult();

    final currentTs = baseClassData['dateRaw'] as Timestamp?;
    if (currentTs == null) return const RepeatBookingResult();
    final currentDate = currentTs.toDate();
    final endDate = currentDate.add(Duration(days: 7 * weeks));
    final title = baseClassData['title'];

    final query = await _firestore
        .collection('classes')
        .where('dateRaw', isGreaterThan: Timestamp.fromDate(currentDate))
        .where('dateRaw', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('dateRaw')
        .get();

    var booked = 0;
    var full = 0;

    for (final doc in query.docs) {
      final data = doc.data();
      final ts = data['dateRaw'] as Timestamp?;
      if (ts == null) continue;
      if (ts.toDate().weekday != targetWeekday) continue;
      if (data['title'] != title) continue;

      final classRef = doc.reference;
      final bookingRef = _bookingRef(user.uid, doc.id);

      final outcome = await _firestore.runTransaction<String>((
        transaction,
      ) async {
        final snap = await transaction.get(classRef);
        final existing = await transaction.get(bookingRef);
        if (!snap.exists || existing.exists) return 'skipped';

        final classData = snap.data()!;
        final spotsBooked = classData['spotsBooked'] ?? 0;
        final total = classData['spotsTotal'] ?? 0;
        if (spotsBooked >= total) return 'full';

        transaction.update(classRef, {'spotsBooked': spotsBooked + 1});
        transaction.set(
          bookingRef,
          _bookingData(
            classId: doc.id,
            classData: classData,
            sendConfirmation: sendConfirmation,
          ),
        );
        return 'booked';
      });

      if (outcome == 'booked') booked++;
      if (outcome == 'full') full++;
    }

    return RepeatBookingResult(booked: booked, full: full);
  }
}
