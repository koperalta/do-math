import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:do_math/controller/auth_controller.dart';
import 'assets/app_button.dart';
import 'assets/app_palette.dart';
import 'welcome_view.dart';

class AuthGate extends StatefulWidget {
  final AuthController authController;

  const AuthGate({
    super.key,
    required this.authController,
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

              // TODO: Replace _HomePlaceholder with HomeView once ready.
              return _HomePlaceholder(
                user: user,
                authController: widget.authController,
              );
            }

            return WelcomeView(authController: widget.authController);
          },
        );
      },
    );
  }
}

class _HomePlaceholder extends StatelessWidget {
  final User user;
  final AuthController authController;

  const _HomePlaceholder({
    required this.user,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.white1,
      appBar: AppBar(
        backgroundColor: AppPalette.white1,
        title: const Text(
          'doMath',
          style: TextStyle(
            color: AppPalette.blue3,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            onPressed: authController.signOut,
            icon: const Icon(Icons.logout_rounded, color: AppPalette.blue3),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Signed in as ${user.displayName ?? 'Player'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppPalette.blue1,
                    fontSize: 22.0,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  user.email ?? '',
                  style: const TextStyle(
                    color: AppPalette.blue2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'UID: ${user.uid}',
                  style: TextStyle(
                    color: AppPalette.blue2.withValues(alpha: 0.7),
                    fontSize: 12.0,
                  ),
                ),
                const SizedBox(height: 28.0),
                AppButton(
                  label: 'Sign Out',
                  isPrimary: false,
                  onPressed: authController.signOut,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}