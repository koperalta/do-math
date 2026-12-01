import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:do_math/controller/auth_controller.dart';
import 'assets/app_palette.dart';
import 'assets/app_button.dart';
import 'login_view.dart';
import 'signup_view.dart';

class _AppTitle extends StatelessWidget {
  const _AppTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38.0,
          height: 38.0,
          decoration: BoxDecoration(
            color: AppPalette.blue3,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: const Icon(
            Icons.calculate_rounded,
            color: AppPalette.white1,
            size: 24.0,
          ),
        ),
        const SizedBox(width: 10.0),
        const Text(
          'doMath',
          style: TextStyle(
            color: AppPalette.blue3,
            fontSize: 28.0,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _MathIcons extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final double angle;

  const _MathIcons({
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 13.0,
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.05,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 280.0, maxWidth: 280.0),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 230.0,
              height: 230.0,
              decoration: const BoxDecoration(
                color: AppPalette.blue5,
                shape: BoxShape.circle,
              ),
            ),
            const Positioned(
              top: 75,
              left: 81,
              child: _MathIcons(
                label: 'x² + 2 = 0',
                bgColor: AppPalette.blue1,
                textColor: AppPalette.white1,
                angle: -0.5,
              ),
            ),
            const Positioned(
              top: 81,
              right: 77,
              child: _MathIcons(
                label: 'π ≈ 3.14',
                bgColor: AppPalette.accent,
                textColor: AppPalette.white1,
                angle: 0.5,
              ),
            ),
            const Positioned(
              bottom: 79,
              left: 85,
              child: _MathIcons(
                label: '∑ P(x)',
                bgColor: AppPalette.blue2,
                textColor: AppPalette.white1,
                angle: 0.4,
              ),
            ),
            const Positioned(
              bottom: 75,
              right: 83,
              child: _MathIcons(
                label: '△ ABC',
                bgColor: AppPalette.blue4,
                textColor: AppPalette.blue1,
                angle: -0.4,
              ),
            ),
            Container(
              width: 112.0,
              height: 112.0,
              decoration: BoxDecoration(
                color: AppPalette.blue3,
                borderRadius: BorderRadius.circular(28.0),
                boxShadow: [
                  BoxShadow(
                    color: AppPalette.blue2.withValues(alpha: 0.18),
                    blurRadius: 16.0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.functions_rounded,
                color: AppPalette.white1,
                size: 62.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WelcomeView extends StatelessWidget {
  final AuthController authController;

  const WelcomeView({
    super.key,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppPalette.white1,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 24.0),
                  child: _AppTitle(),
                ),
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Flexible(
                        child: _Banner(),
                      ),
                      const SizedBox(height: 28.0),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 310.0),
                        child: const Text(
                          'Ready to test your math mastery?\nClimb the ranks!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppPalette.blue1,
                            fontSize: 28.0,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                            letterSpacing: -0.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 32.0, top: 16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        label: 'Get Started',
                        isPrimary: true,
                        onPressed: () {
                          authController.clearError();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SignupView(
                                authController: authController,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12.0),
                      AppButton(
                        label: 'I Already Have an Account',
                        isPrimary: false,
                        onPressed: () {
                          authController.clearError();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LoginView(
                                authController: authController,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}