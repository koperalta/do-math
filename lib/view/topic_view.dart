import 'package:flutter/material.dart';

import 'package:do_math/controller/profile_controller.dart';
import 'assets/app_palette.dart';
import 'assets/app_button.dart';
import 'assets/app_nav_bottom.dart';
import 'assets/app_countdown_modal.dart';
import 'play_session_view.dart';

class _StatCard extends StatelessWidget {
  final String title;
  final String subtext;
  final String valueText;
  final Widget? bottomWidget;

  const _StatCard({
    required this.title,
    required this.subtext,
    required this.valueText,
    this.bottomWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppPalette.white1,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppPalette.blue4, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppPalette.blue1,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      subtext,
                      style: const TextStyle(
                        color: AppPalette.blue2,
                        fontSize: 12.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12.0),
              Text(
                valueText,
                style: const TextStyle(
                  color: AppPalette.blue3,
                  fontSize: 18.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          if (bottomWidget != null) ...[
            const SizedBox(height: 10.0),
            bottomWidget!,
          ],
        ],
      ),
    );
  }
}

class TopicView extends StatefulWidget {
  final String topicKey;
  final String topicName;
  final ProfileController profileController;

  const TopicView({
    super.key,
    required this.topicKey,
    required this.topicName,
    required this.profileController,
  });

  @override
  State<TopicView> createState() => _TopicViewState();
}

class _TopicViewState extends State<TopicView> {
  IconData _getTopicIcon() {
    switch (widget.topicKey.toLowerCase()) {
      case 'algebra':
        return Icons.functions_rounded;
      case 'geometry':
        return Icons.change_history_rounded;
      case 'statistics':
      case 'probability':
        return Icons.bar_chart_rounded;
      default:
        return Icons.calculate_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.white1,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.profileController,
          builder: (context, _) {
            final user = widget.profileController.user;
            final int currentElo = user?.topicElo[widget.topicKey] ?? 0;
            final int peakElo = user?.peakElo[widget.topicKey] ?? 0;
            final int masteryPercent =
                (user?.topicMastery[widget.topicKey] ?? 0.0).round();
            final int runningAccuracyPercent =
                (user?.runningAccuracy[widget.topicKey] ?? 0.0).round();
            final int weeklyTopicScore =
                user?.weeklyCategoricalScores[widget.topicKey] ?? 0;
            final int totalTopicScore =
                user?.categoryScores[widget.topicKey] ?? 0;
            final double clampedProgress =
                (masteryPercent.clamp(0, 100)) / 100.0;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 42.0,
                                height: 42.0,
                                decoration: BoxDecoration(
                                  color: AppPalette.white2,
                                  borderRadius: BorderRadius.circular(14.0),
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
                                  width: 34.0,
                                  height: 34.0,
                                  decoration: BoxDecoration(
                                    color: AppPalette.blue3,
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  child: const Icon(
                                    Icons.calculate_rounded,
                                    color: AppPalette.white1,
                                    size: 20.0,
                                  ),
                                ),
                                const SizedBox(width: 8.0),
                                const Text(
                                  'doMath',
                                  style: TextStyle(
                                    color: AppPalette.blue3,
                                    fontSize: 22.0,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Container(
                          width: 76.0,
                          height: 76.0,
                          decoration: BoxDecoration(
                            color: AppPalette.blue5,
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: AppPalette.blue4,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            _getTopicIcon(),
                            color: AppPalette.blue3,
                            size: 40.0,
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        Text(
                          widget.topicName,
                          style: const TextStyle(
                            color: AppPalette.blue1,
                            fontSize: 24.0,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 14.0,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.blue5,
                            borderRadius: BorderRadius.circular(14.0),
                            border: Border.all(
                              color: AppPalette.blue4,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Current ELO',
                                    style: TextStyle(
                                      color: AppPalette.blue2,
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    '$currentElo',
                                    style: const TextStyle(
                                      color: AppPalette.blue1,
                                      fontSize: 20.0,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Peak ELO',
                                    style: TextStyle(
                                      color: AppPalette.blue2,
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    '$peakElo',
                                    style: const TextStyle(
                                      color: AppPalette.blue3,
                                      fontSize: 20.0,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14.0),
                        _StatCard(
                          title: 'Topic Mastery',
                          subtext: 'Shows your proficiency in this topic.',
                          valueText: '$masteryPercent%',
                          bottomWidget: LinearProgressIndicator(
                            value: clampedProgress,
                            backgroundColor: AppPalette.blue5,
                            color: AppPalette.blue3,
                            minHeight: 8.0,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        _StatCard(
                          title: 'Running Accuracy',
                          subtext: 'Shows your cumulative answer accuracy for this topic.',
                          valueText: '$runningAccuracyPercent%',
                        ),
                        const SizedBox(height: 12.0),
                        _StatCard(
                          title: "This Week's Topic Score",
                          subtext: "Counts toward this week's category leaderboard.",
                          valueText: '$weeklyTopicScore',
                        ),
                        const SizedBox(height: 12.0),
                        _StatCard(
                          title: 'Total Topic Score',
                          subtext: 'All-time cumulative score in this topic.',
                          valueText: '$totalTopicScore',
                        ),
                        const SizedBox(height: 22.0),
                        AppButton(
                          label: 'Start ${widget.topicName} Play Session',
                          isPrimary: true,
                          onPressed: () {
                            if (user == null) return;
                            showAppCountdown(
                              context: context,
                              sessionTitle:
                                  'Starting ${widget.topicName} Quiz',
                              onComplete: () async {
                                if (!mounted) return;
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PlayView(
                                      sessionType: widget.topicKey,
                                      currentUser: user,
                                    ),
                                  ),
                                );
                                if (mounted) {
                                  widget.profileController
                                      .loadProfile(user.userID);
                                }
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12.0),
                        AppButton(
                          label: 'Start Daily Challenge',
                          isPrimary: false,
                          onPressed: () {
                            showAppCountdown(
                              context: context,
                              sessionTitle: 'Daily Challenge',
                              onComplete: () {
                                // TODO: navigate to DailyChallengeView once ready
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const AppBottomNav(currentIndex: 0, isSubPage: true),
              ],
            );
          },
        ),
      ),
    );
  }
}