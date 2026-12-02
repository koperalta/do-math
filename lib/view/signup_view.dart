import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:do_math/controller/auth_controller.dart';
import 'assets/app_palette.dart';
import 'assets/app_button.dart';

class _TopBar extends StatelessWidget {
  final VoidCallback? onBack;

  const _TopBar({this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: onBack ?? () => Navigator.pop(context),
          child: Container(
            width: 42.0,
            height: 42.0,
            decoration: BoxDecoration(
              color: AppPalette.white2,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: AppPalette.blue4,
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppPalette.blue1,
              size: 22.0,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30.0,
              height: 30.0,
              decoration: BoxDecoration(
                color: AppPalette.blue3,
                borderRadius: BorderRadius.circular(9.0),
              ),
              child: const Icon(
                Icons.calculate_rounded,
                color: AppPalette.white1,
                size: 18.0,
              ),
            ),
            const SizedBox(width: 8.0),
            const Text(
              'doMath',
              style: TextStyle(
                color: AppPalette.blue3,
                fontSize: 20.0,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TextBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final bool hideText;
  final bool enabled;
  final VoidCallback? onToggleHide;
  final TextInputType keyboardType;
  final FocusNode? focusNode;

  const _TextBox({
    required this.controller,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.hideText = false,
    this.enabled = true,
    this.onToggleHide,
    this.keyboardType = TextInputType.text,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.white2,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: AppPalette.blue4,
          width: 2.0,
        ),
      ),
      child: TextField(
        focusNode: focusNode,
        controller: controller,
        enabled: enabled,
        obscureText: isPassword ? hideText : false,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: AppPalette.blue1,
          fontSize: 15.0,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppPalette.blue4,
            fontSize: 15.0,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(
            icon,
            color: AppPalette.blue3,
            size: 22.0,
          ),
          suffixIcon: isPassword ?
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleHide,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Icon(
                  hideText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: AppPalette.blue3,
                  size: 22.0,
                ),
              ),
            )
          : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 16.0,
          ),
        ),
      ),
    );
  }
}

class SignUpView extends StatefulWidget {
  final AuthController authController;

  const SignUpView({
    super.key,
    required this.authController,
   });

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9._-]+$');

  final TextEditingController _unameController = TextEditingController();
  final TextEditingController _pwordController = TextEditingController();
  final TextEditingController _confPwordController = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  String _errorText = '';

  final FocusNode _unameFocus = FocusNode();
  final FocusNode _pwordFocus = FocusNode();
  final FocusNode _confPwordFocus = FocusNode();

  @override
  void dispose() {
    _unameController.dispose();
    _pwordController.dispose();
    _confPwordController.dispose();
    _unameFocus.dispose();
    _pwordFocus.dispose();
    _confPwordFocus.dispose();
    super.dispose();
  }

  Future<void> _checkAndSignUp() async {
    if (widget.authController.isLoading) return;
    FocusScope.of(context).unfocus();

    final username = _unameController.text.trim();
    final password = _pwordController.text;
    final confirmPassword = _confPwordController.text;

    if (username.isEmpty) {
      setState(() => _errorText = 'Username is required.');
      return;
    }
    if (username.length < 3 || username.length > 20) {
      setState(() => _errorText = 'Username must be 3 to 20 characters.');
      return;
    }
    if (!_usernamePattern.hasMatch(username)) {
      setState(
        () => _errorText =
            "Username can only contain letters, numbers, '.', '_', or '-'.",
      );
      return;
    }
    if (password.isEmpty) {
      setState(() => _errorText = 'Password is required.');
      return;
    }
    if (password.length < 6) {
      setState(() => _errorText = 'Password must be at least 6 characters.');
      return;
    }
    if (password != confirmPassword) {
      setState(() => _errorText = 'Passwords do not match.');
      return;
    }

    setState(() => _errorText = '');

    final success = await widget.authController.signUp(
      username: username,
      password: password,
    );

    if (success && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    }
  }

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
          child: ListenableBuilder(
            listenable: widget.authController,
            builder: (context, _) {
              final isLoading = widget.authController.isLoading;
              final displayError = _errorText.isNotEmpty
                  ? _errorText
                  : (widget.authController.errorMessage ?? '');

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: _TopBar(
                        onBack: isLoading
                            ? () {}
                            : () {
                                widget.authController.clearError();
                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                } else {
                                  Navigator.pushReplacementNamed(context, '/welcome');
                                }
                              },
                      ),
                    ),
                    const SizedBox(height: 56.0),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Create an account',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppPalette.blue1,
                            fontSize: 28.0,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 28.0),
                        _TextBox(
                          controller: _unameController,
                          hint: 'Username',
                          icon: Icons.person_outline_rounded,
                          keyboardType: TextInputType.text,
                          enabled: !isLoading,
                          focusNode: _unameFocus,
                        ),
                        const SizedBox(height: 16.0),
                        _TextBox(
                          controller: _pwordController,
                          hint: 'Password',
                          icon: Icons.lock_outline_rounded,
                          isPassword: true,
                          hideText: _hidePassword,
                          enabled: !isLoading,
                          onToggleHide: () {
                            setState(() {
                              _hidePassword = !_hidePassword;
                            });
                          },
                          focusNode: _pwordFocus,
                        ),
                        const SizedBox(height: 16.0),
                        _TextBox(
                          controller: _confPwordController,
                          hint: 'Confirm Password',
                          icon: Icons.lock_outline_rounded,
                          isPassword: true,
                          hideText: _hideConfirmPassword,
                          enabled: !isLoading,
                          onToggleHide: () {
                            setState(() {
                              _hideConfirmPassword = !_hideConfirmPassword;
                            });
                          },
                          focusNode: _confPwordFocus,
                        ),
                        if (displayError.isNotEmpty) ...[
                          const SizedBox(height: 12.0),
                          Text(
                            displayError,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 28.0),
                        if (isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.0),
                            child: CircularProgressIndicator(
                              color: AppPalette.accent,
                            ),
                          )
                        else
                          AppButton(
                            label: 'Sign Up',
                            isPrimary: true,
                            onPressed: _checkAndSignUp,
                          ),
                        const SizedBox(height: 24.0),
                        GestureDetector(
                          onTap: isLoading
                              ? null
                              : () {
                                  widget.authController.clearError();
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/login',
                                  );
                                },
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Already have an account? ',
                                  style: TextStyle(
                                    color: AppPalette.blue1,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Log in',
                                  style: TextStyle(
                                    color: AppPalette.blue3,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48.0),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}