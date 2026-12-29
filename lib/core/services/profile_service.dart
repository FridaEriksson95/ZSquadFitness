import 'package:firebase_auth/firebase_auth.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/services/database.dart';

//Profile edit service to update information about user if changed
class ProfileEditorService {
  /// Returns true when a verification link was sent to a new email address.
  /// The Email field is updated on the next sign in, once the address is verified.
  Future<bool> saveProfile({
    required User user,
    required String name,
    required String email,
    required String phone,
    required Map<String, dynamic>? existingUserData,
  }) async {
    if (name.isNotEmpty && name != (user.displayName ?? '')) {
      await user.updateDisplayName(name);
    }

    var verificationSent = false;
    if (email.isNotEmpty && email != (user.email ?? '')) {
      final isPasswordUser = user.providerData.any(
        (p) => p.providerId == 'password',
      );
      if (!isPasswordUser) throw Exception(AppStrings.emailManagedByGoogle);

      try {
        await user.verifyBeforeUpdateEmail(email);
      } on FirebaseAuthException catch (e) {
        switch (e.code) {
          case 'requires-recent-login':
            throw Exception(AppStrings.reloginToChangeEmail);
          case 'email-already-in-use':
            throw Exception(AppStrings.emailInUse);
          case 'invalid-email':
            throw Exception(AppStrings.errorEmail);
          default:
            throw Exception(
              '${AppStrings.unknownError} ${e.message ?? e.code}',
            );
        }
      }
      verificationSent = true;
    }

    final userInfoMap = {
      'Name': name.isNotEmpty ? name : (existingUserData?['Name'] ?? ''),
      'Phone': phone,
    };
    await DatabaseService().addUserData(userInfoMap, user.uid);
    return verificationSent;
  }
}
