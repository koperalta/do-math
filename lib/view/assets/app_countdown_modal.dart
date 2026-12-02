import 'dart:async';

import 'package:flutter/material.dart';

import 'app_palette.dart';

Future<void> showAppCountdown({
  required BuildContext context,
  required String sessionTitle,
  required VoidCallback onComplete,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Countdown',
    barrierColor: AppPalette.blue1.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, __) {
      return _AppCountdownModal(
        sessionTitle: sessionTitle,
        onComplete: () {
          Navigator.of(dialogContext).pop();
          onComplete();
        },
      );
    },
  );
}

class _AppCountdownModal extends StatefulWidget {
  final String sessionTitle;
  final VoidCallback onComplete;

  const _AppCountdownModal({
    required this.sessionTitle,
    required this.onComplete,
  });

  @override
  State<_AppCountdownModal> createState() => _AppCountdownModalState();
}

class _AppCountdownModalState extends State<_AppCountdownModal> {
  int _count = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_count > 1) {
        setState(() {
          _count -= 1;
        });
      } else {
        timer.cancel();
        widget.onComplete();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: Container(
            width: 280.0,
            constraints: const BoxConstraints(maxWidth: 320.0),
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 28.0,
            ),
            decoration: BoxDecoration(
              color: AppPalette.white1,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: AppPalette.blue4, width: 2.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.sessionTitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppPalette.blue2,
                    fontSize: 15.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16.0),
                Container(
                  width: 96.0,
                  height: 96.0,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPalette.blue5,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppPalette.blue3, width: 3.0),
                  ),
                  child: Text(
                    '$_count',
                    style: const TextStyle(
                      color: AppPalette.blue3,
                      fontSize: 44.0,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 14.0),
                const Text(
                  'Get ready...',
                  style: TextStyle(
                    color: AppPalette.blue1,
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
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