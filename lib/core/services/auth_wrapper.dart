import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/features/auth/views/auth_page.dart';
import 'package:zsquadfitness/features/auth/views/phone_required.dart';
import 'package:zsquadfitness/core/services/database.dart';
import 'package:zsquadfitness/shared/ui/components/bottom_nav.dart';
import 'package:zsquadfitness/shared/ui/components/responsive_layout.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // 1) Listen to Firebase auth state if signed in/out
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (!authSnapshot.hasData || authSnapshot.data == null) {
          return const AuthPage();
        }
        final user = authSnapshot.data!;

        // 2) When signed in, stream user profile document
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: DatabaseService().getUserData(user.uid),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(body: cpi);
            }

            // 3) Google users without phonenr are routed to phone req
            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              final isGoogleUser = user.providerData.any(
                (p) => p.providerId == 'google.com',
              );

              if (isGoogleUser) {
                return NarrowContent(
                  child: PhoneRequiredPage(userId: user.uid),
                );
              }
              return Scaffold(body: cpi);
            }
            final data = userSnapshot.data!.data();
            final phone = data?['Phone'] as String?;
            final isGoogleUser = user.providerData.any(
              (p) => p.providerId == 'google.com',
            );
            if (isGoogleUser && (phone == null || phone.isEmpty)) {
              return NarrowContent(child: PhoneRequiredPage(userId: user.uid));
            }
            return BottomNav(key: BottomNav.globalKey);
          },
        );
      },
    );
  }
}
