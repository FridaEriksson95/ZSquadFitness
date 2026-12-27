import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final _firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userRef(String id) =>
      _firestore.collection("users").doc(id);

  /// Updates user profile data in Firestore
  Future<void> addUserData(Map<String, dynamic> userInfoMap, String id) async {
    await _userRef(id).set(userInfoMap, SetOptions(merge: true));
  }

  /// Creates the profile on first sign in only, so later Google sign ins
  /// don't overwrite a name the user has edited in the app
  Future<void> createUserIfMissing(
    String id,
    Map<String, dynamic> userInfoMap,
  ) async {
    final ref = _userRef(id);
    final snap = await ref.get();
    if (snap.exists) return;
    await ref.set({...userInfoMap, 'createdAt': FieldValue.serverTimestamp()});
  }

  /// Keeps the Email field in sync after a verified email change in Firebase Auth
  Future<void> syncEmail(String id, String? email) async {
    if (email == null || email.isEmpty) return;
    final ref = _userRef(id);
    final snap = await ref.get();
    if (!snap.exists || snap.data()?['Email'] == email) return;
    await ref.update({'Email': email});
  }

  /// Streams live updates for user document
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserData(String id) {
    return _firestore.collection("users").doc(id).snapshots();
  }
}
