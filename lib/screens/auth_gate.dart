import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/finance_service.dart';
import '../services/firestore_service.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final financeService = FinanceService();

    return StreamBuilder<dynamic>(
      stream: authService.authStateChanges(),
      builder: (context, authSnapshot) {
        final firebaseUser = authSnapshot.data;
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (firebaseUser == null) {
          return const AuthScreen();
        }

        return StreamBuilder<AppUser?>(
          stream: firestoreService.watchUser(firebaseUser.uid),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (userSnapshot.data == null) {
              return OnboardingScreen(
                userId: firebaseUser.uid,
                firestoreService: firestoreService,
              );
            }
            return HomeScreen(
              firebaseUser: firebaseUser,
              firestoreService: firestoreService,
              financeService: financeService,
            );
          },
        );
      },
    );
  }
}
