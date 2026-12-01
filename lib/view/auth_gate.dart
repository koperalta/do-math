import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:do_math/controller/auth_controller.dart';
import 'package:do_math/controller/profile_controller.dart';
import 'assets/app_palette.dart';
import 'home_view.dart';
import 'welcome_view.dart';

class AuthGate extends StatefulWidget {
  final AuthController authController;
  final ProfileController profileController;

  const AuthGate({
    super.key,
    required this.authController,
    required this.profileController,
  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<User?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = widget.authController.authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        return ListenableBuilder(
          listenable: widget.authController,
          builder: (context, _) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: AppPalette.white1,
                body: Center(
                  child: CircularProgressIndicator(color: AppPalette.blue3),
                ),
              );
            }

            final isSignedIn =
                snapshot.hasData && !widget.authController.isCreatingAccount;

            if (isSignedIn) {
              final user = widget.authController.currentUser ?? snapshot.data!;

              return HomeView(
                key: ValueKey(user.uid),
                authController: widget.authController,
                profileController: widget.profileController,
              );
            }

            return const WelcomeView();
          },
        );
      },
    );
  }
}