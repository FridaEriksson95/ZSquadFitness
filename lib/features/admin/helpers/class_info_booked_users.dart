import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';

/// ClientRow user for ClassInfoPage
class BookedUserRow {
  final DocumentReference bookingRef;
  final String name;
  final String phone;
  final String email;
  final String userId;
  final String? paidWith;
  final bool attended;

  const BookedUserRow({
    this.attended = false,
    required this.bookingRef,
    required this.userId,
    this.paidWith,
    required this.name,
    required this.phone,
    required this.email,
  });
}

class ClassInfoBookedUsersHelper {
  /// Loads user data for each booking document
  static Future<List<BookedUserRow>> loadBookedUsers(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> bookingDocs,
  ) async {
    final futures = bookingDocs.map((doc) async {
      final userId = doc.reference.parent.parent!.id;
      final userSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      final data = userSnap.data();

      return BookedUserRow(
        bookingRef: doc.reference,
        userId: userId,
        paidWith: doc.data()['paidWith'] as String?,
        attended: doc.data()['attended'] == true,
        name: data?['Name'] as String? ?? AppStrings.unknown,
        phone: data?['Phone'] as String? ?? AppStrings.unknown,
        email: data?['Email'] as String? ?? AppStrings.unknown,
      );
    });
    return Future.wait(futures);
  }

  /// Returns only valid emails for the 'email all' action
  static List<String> extractValidEmails(List<BookedUserRow> rows) {
    return rows
        .map((e) => e.email)
        .where(
          (e) => e.isNotEmpty && e != AppStrings.unknown && e.contains('@'),
        )
        .toList();
  }
}
