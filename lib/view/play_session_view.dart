import 'package:do_math/controller/elo_controller.dart';
import 'package:do_math/controller/session_controller.dart';
import 'package:do_math/controller/streak_controller.dart';
import 'package:do_math/model/question_model.dart';
import 'package:do_math/model/question_service.dart';
import 'package:do_math/model/session_models.dart';
import 'package:do_math/model/user_model.dart';
import 'package:do_math/model/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'assets/app_palette.dart';
import 'assets/app_button.dart';

class _PlayTopBar extends StatelessWidget {
  final int currentNumber;
  final int totalQuestions;
  final int runningScore;
  final int runningElo;
  final VoidCallback onExit;

  const _PlayTopBar({
    required this.currentNumber,
    required this.totalQuestions,
    required this.runningScore,
    required this.runningElo,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final double progress =
        totalQuestions == 0 ? 0.0 : currentNumber / totalQuestions;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: onExit,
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
                  Icons.close_rounded,
                  color: AppPalette.blue1,
                  size: 22.0,
                ),
              ),
            ),
            Row(
              children: [
                _StatPill(
                  icon: Icons.emoji_events_rounded,
                  iconColor: AppPalette.blue3,
                  label: '$runningScore',
                ),
                const SizedBox(width: 8.0),
                _StatPill(
                  icon: Icons.bolt_rounded,
                  iconColor: AppPalette.accent,
                  label: '$runningElo Elo',
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 10.0,
                  backgroundColor: AppPalette.blue5,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppPalette.blue3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12.0),
            Text(
              '$currentNumber/$totalQuestions',
              style: const TextStyle(
                color: AppPalette.blue1,
                fontSize: 13.0,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: AppPalette.white2,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: AppPalette.blue4,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 16.0),
          const SizedBox(width: 6.0),
          Text(
            label,
            style: const TextStyle(
              color: AppPalette.blue1,
              fontSize: 13.0,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final QuestionModel question;

  const _QuestionCard({required this.question});

  String get _difficultyLabel {
    switch (question.difficulty) {
      case QuestionDifficulty.easy:
        return 'EASY';
      case QuestionDifficulty.medium:
        return 'MEDIUM';
      case QuestionDifficulty.hard:
        return 'HARD';
    }
  }

  Color get _difficultyColor {
    switch (question.difficulty) {
      case QuestionDifficulty.easy:
        return AppPalette.blue3;
      case QuestionDifficulty.medium:
        return AppPalette.blue2;
      case QuestionDifficulty.hard:
        return AppPalette.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22.0),
      decoration: BoxDecoration(
        color: AppPalette.white2,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(
          color: AppPalette.blue4,
          width: 2.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
            decoration: BoxDecoration(
              color: _difficultyColor,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Text(
              _difficultyLabel,
              style: const TextStyle(
                color: AppPalette.white1,
                fontSize: 11.0,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 18.0),
          Text(
            question.question,
            style: const TextStyle(
              color: AppPalette.blue1,
              fontSize: 20.0,
              fontWeight: FontWeight.w800,
              height: 1.35,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  final int index;
  final String text;
  final bool isSelected;
  final bool? isCorrectFeedback;
  final VoidCallback? onTap;

  const _ChoiceButton({
    required this.index,
    required this.text,
    required this.isSelected,
    required this.isCorrectFeedback,
    required this.onTap,
  });

  static const List<String> _letters = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    Color bgColor = AppPalette.white2;
    Color borderColor = AppPalette.blue4;
    Color badgeColor = AppPalette.blue5;
    Color badgeTextColor = AppPalette.blue1;

    if (isSelected && isCorrectFeedback != null) {
      if (isCorrectFeedback!) {
        bgColor = const Color(0xFFE8F7EE);
        borderColor = const Color(0xFF2E9E5B);
        badgeColor = const Color(0xFF2E9E5B);
        badgeTextColor = AppPalette.white1;
      } else {
        bgColor = const Color(0xFFFDECEC);
        borderColor = const Color(0xFFD94A4A);
        badgeColor = const Color(0xFFD94A4A);
        badgeTextColor = AppPalette.white1;
      }
    }

    final String letter = index < _letters.length ? _letters[index] : '${index + 1}';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: borderColor,
            width: 2.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34.0,
              height: 34.0,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10.0),
              ),
              alignment: Alignment.center,
              child: Text(
                letter,
                style: TextStyle(
                  color: badgeTextColor,
                  fontSize: 14.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: AppPalette.blue1,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconBgColor;

  const _ResultStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconBgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: AppPalette.white2,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: AppPalette.blue4,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32.0,
              height: 32.0,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Icon(icon, color: AppPalette.white1, size: 18.0),
            ),
            const SizedBox(height: 10.0),
            Text(
              value,
              style: const TextStyle(
                color: AppPalette.blue1,
                fontSize: 20.0,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              label,
              style: const TextStyle(
                color: AppPalette.blue2,
                fontSize: 12.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlayView extends StatefulWidget {
  final String sessionType; // 'algebra', 'geometry', or 'probability'
  final UserModel currentUser;

  const PlayView({
    super.key,
    required this.sessionType,
    required this.currentUser,
  });

  @override
  State<PlayView> createState() => _PlayViewState();
}

class _PlayViewState extends State<PlayView> {
  late final SessionController _sessionController;

  bool _isSubmitting = false;
  int? _selectedIndex;
  bool? _lastAnswerCorrect;

  @override
  void dispose() {
    _sessionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _sessionController = SessionController(
      EloController(),
      StreakController(),
      QuestionService(),
      UserService(),
    );
    _initSession();
  }

  Future<void> _initSession() async {
    setState(() {
      _isSubmitting = false;
      _selectedIndex = null;
      _lastAnswerCorrect = null;
    });

    await _sessionController.startSession(
      widget.sessionType,
      widget.currentUser,
    );
    if (mounted) setState(() {});
  }

  Future<void> _onChoiceSelected(int index) async {
    if (_isSubmitting) return;

    final question = _sessionController.currentQuestion;
    if (question == null) return;

    // feedback before advancing
    setState(() {
      _isSubmitting = true;
      _selectedIndex = index;
      _lastAnswerCorrect = index == question.correctChoiceIndex;
    });

    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    await _sessionController.submitAnswer(index);
    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _selectedIndex = null;
      _lastAnswerCorrect = null;
    });
  }

  Widget _buildResultsBody(SessionResultModel result) {
    final String eloSign = result.eloDelta >= 0 ? '+' : '';
    final String eloSummary = '${result.endingElo} ($eloSign${result.eloDelta})';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 36.0),
          Container(
            width: 84.0,
            height: 84.0,
            decoration: BoxDecoration(
              color: AppPalette.blue3,
              borderRadius: BorderRadius.circular(24.0),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.blue2.withValues(alpha: 0.18),
                  blurRadius: 16.0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: AppPalette.white1,
              size: 46.0,
            ),
          ),
          const SizedBox(height: 20.0),
          const Text(
            'Session Complete!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppPalette.blue1,
              fontSize: 28.0,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.35,
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            widget.sessionType.toUpperCase(),
            style: const TextStyle(
              color: AppPalette.blue3,
              fontSize: 13.0,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 28.0),
          Row(
            children: [
              _ResultStatCard(
                label: 'Score Earned',
                value: '+${result.sessionScore}',
                icon: Icons.star_rounded,
                iconBgColor: AppPalette.blue3,
              ),
              const SizedBox(width: 12.0),
              _ResultStatCard(
                label: 'Correct',
                value: '${result.correctCount}/${result.totalQuestions}',
                icon: Icons.check_circle_rounded,
                iconBgColor: AppPalette.blue2,
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              _ResultStatCard(
                label: 'Updated Elo',
                value: eloSummary,
                icon: Icons.bolt_rounded,
                iconBgColor: AppPalette.accent,
              ),
              const SizedBox(width: 12.0),
              _ResultStatCard(
                label: 'Avg. Time',
                value: '${result.averageTimeSeconds}s',
                icon: Icons.timer_rounded,
                iconBgColor: AppPalette.blue1,
              ),
            ],
          ),
          const SizedBox(height: 36.0),
          AppButton(
            label: 'Back to Home',
            isPrimary: true,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 32.0),
        ],
      ),
    );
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
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    // loading State
    if (_sessionController.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppPalette.blue3),
      );
    }

    // error State
    if (_sessionController.errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _sessionController.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppPalette.blue1,
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20.0),
            AppButton(
              label: 'Retry',
              isPrimary: true,
              onPressed: _initSession,
            ),
            const SizedBox(height: 12.0),
            AppButton(
              label: 'Back to Home',
              isPrimary: false,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }

    // results
    if (_sessionController.isSessionComplete &&
        _sessionController.sessionResult != null) {
      return _buildResultsBody(_sessionController.sessionResult!);
    }

    // question state
    final question = _sessionController.currentQuestion!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: _PlayTopBar(
              currentNumber: _sessionController.currentQuestionNumber,
              totalQuestions: _sessionController.totalQuestions,
              runningScore: _sessionController.runningScore,
              runningElo: _sessionController.runningElo,
              onExit: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(height: 28.0),
          _QuestionCard(question: question),
          const SizedBox(height: 24.0),
          ...List.generate(question.choices.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _ChoiceButton(
                index: index,
                text: question.choices[index],
                isSelected: _selectedIndex == index,
                isCorrectFeedback: _lastAnswerCorrect,
                onTap: _isSubmitting ? null : () => _onChoiceSelected(index),
              ),
            );
          }),
          const SizedBox(height: 24.0),
        ],
      ),
    );
  }
}