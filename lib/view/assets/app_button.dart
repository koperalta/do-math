import 'package:flutter/material.dart';
import 'app_palette.dart';

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isPrimary = true,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = widget.isPrimary ? AppPalette.accent : AppPalette.white1;
    final Color shadowColor = widget.isPrimary ? AppPalette.accentShadow : AppPalette.blue4;
    final Color textColor = widget.isPrimary ? AppPalette.white1 : AppPalette.blue3;

    const double lipHeight = 4.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: SizedBox(
        width: double.infinity,
        height: 56.0,
        child: Stack(
          children: [
            Positioned(
              top: lipHeight,
              right: 0,
              bottom: 0,
              left: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: shadowColor,
                  borderRadius: BorderRadius.circular(16.0),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 60),
              curve: Curves.easeOut,
              top: _isPressed ? lipHeight : 0,
              right: 0,
              bottom: _isPressed ? 0 : lipHeight,
              left: 0,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(16.0),
                  border: widget.isPrimary ? null : Border.all(color: AppPalette.blue4, width: 2.0),
                ),
                child: Text(
                  widget.label.toUpperCase(),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15.0,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ); 
  }
}