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
          onTap: onBack ?? () => Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false),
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
  final FocusNode? focusNode;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final bool hideText;
  final bool enabled;
  final VoidCallback? onToggleHide;
  final TextInputType keyboardType;

  const _TextBox({
    required this.controller,
    this.focusNode,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.hideText = false,
    this.enabled = true,
    this.onToggleHide,
    this.keyboardType = TextInputType.text,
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
        controller: controller,
        focusNode: focusNode,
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
          suffixIcon: isPassword
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggleHide,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Icon(
                      hideText
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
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

class LoginView extends StatefulWidget {
  final AuthController authController;

  const LoginView({
    super.key,
    required this.authController,
  });

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _unameController = TextEditingController();
  final TextEditingController _pwordController = TextEditingController();
  final FocusNode _unameFocus = FocusNode();
  final FocusNode _pwordFocus = FocusNode();
  bool _hidePassword = true;
  String _localError = '';

  @override
  void dispose() {
    _unameController.dispose();
    _pwordController.dispose();
    _unameFocus.dispose();
    _pwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (widget.authController.isLoading) return;
    FocusScope.of(context).unfocus();

    final username = _unameController.text.trim();
    final password = _pwordController.text;

    if (username.isEmpty) {
      setState(() => _localError = 'Username is required.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _localError = 'Password is required.');
      return;
    }

    setState(() => _localError = '');

    final success = await widget.authController.signIn(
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
              final errorText = _localError.isNotEmpty
                  ? _localError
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
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/welcome',
                                  );
                                }
                              },
                      ),
                    ),
                    const SizedBox(height: 56.0),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Welcome Back',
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
                          focusNode: _unameFocus,
                          hint: 'Username',
                          icon: Icons.person_outline_rounded,
                          keyboardType: TextInputType.text,
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16.0),
                        _TextBox(
                          controller: _pwordController,
                          focusNode: _pwordFocus,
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
                        ),
                        if (errorText.isNotEmpty) ...[
                          const SizedBox(height: 12.0),
                          Text(
                            errorText,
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
                            label: 'Log In',
                            isPrimary: true,
                            onPressed: _handleLogin,
                          ),
                        const SizedBox(height: 24.0),
                        GestureDetector(
                          onTap: isLoading
                              ? null
                              : () {
                                  widget.authController.clearError();
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/signup',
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
                                  text: "Don't have an account yet? ",
                                  style: TextStyle(
                                    color: AppPalette.blue1,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Create one',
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