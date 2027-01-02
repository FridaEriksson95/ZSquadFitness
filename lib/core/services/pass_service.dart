import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';

/// How a booking is paid, set by the applyBookingPass Cloud Function
class PaidWith {
  static const membership = 'membership';
  static const clip = 'clip';
  static const event = 'event';
  static const onSite = 'onSite';

  static String? label(String? paidWith) => switch (paidWith) {
    membership => AppStrings.paidMembership,
    clip => AppStrings.paidClip,
    event => AppStrings.paidEvent,
    onSite => AppStrings.paidOnSite,
    _ => null,
  };
}

/// A client's digital 10-card clips and membership
class UserPass {
  final int clips;
  final DateTime? membershipUntil;

  const UserPass({this.clips = 0, this.membershipUntil});

  factory UserPass.fromMap(Map<String, dynamic>? data) {
    return UserPass(
      clips: (data?['clips'] as num?)?.toInt() ?? 0,
      membershipUntil: (data?['membershipUntil'] as Timestamp?)?.toDate(),
    );
  }

  bool get isMember =>
      membershipUntil != null && membershipUntil!.isAfter(DateTime.now());

  bool coversDate(DateTime? date) =>
      membershipUntil != null &&
      date != null &&
      !date.isAfter(membershipUntil!);
}

class PassService {
  final _passes = FirebaseFirestore.instance.collection('passes');

  Stream<UserPass> streamPass(String uid) =>
      _passes.doc(uid).snapshots().map((s) => UserPass.fromMap(s.data()));

  /// Every client's pass keyed by uid, for the admin
  Stream<Map<String, UserPass>> streamAll() => _passes.snapshots().map(
    (qs) => {for (final d in qs.docs) d.id: UserPass.fromMap(d.data())},
  );

  /// Adds or removes clips; firestore.rules rejects going below zero
  Future<void> addClips(String uid, int amount) {
    return _passes.doc(uid).set({
      'clips': FieldValue.increment(amount),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Extends the membership by one month from today or from its current end
  Future<void> extendMembership(String uid, UserPass pass) {
    final now = DateTime.now();
    final from = pass.isMember ? pass.membershipUntil! : now;
    final lastDayNextMonth = DateTime(from.year, from.month + 2, 0).day;
    final day = from.day > lastDayNextMonth ? lastDayNextMonth : from.day;
    final until = DateTime(from.year, from.month + 1, day, 23, 59, 59);
    return _setMembership(uid, until);
  }

  Future<void> endMembership(String uid) => _setMembership(uid, null);

  Future<void> _setMembership(String uid, DateTime? until) {
    return _passes.doc(uid).set({
      // Keeps clips an int when the document is created here
      'clips': FieldValue.increment(0),
      'membershipUntil': until == null ? null : Timestamp.fromDate(until),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
