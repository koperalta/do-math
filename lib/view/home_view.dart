import 'package:flutter/material.dart';

import 'package:do_math/controller/auth_controller.dart';
import 'package:do_math/controller/daily_challenge_controller.dart';
import 'package:do_math/controller/profile_controller.dart';
import 'assets/app_palette.dart';
import 'assets/app_button.dart';

class _TopicCard extends StatefulWidget {
  final IconData icon;
  final String topicName;
  final int elo;
  final int accuracyPercent;
  final int weeklyPoints;
  final int masteryPercent;
  final VoidCallback? onTap;

  const _TopicCard({
    required this.icon,
    required this.topicName,
    required this.elo,
    required this.accuracyPercent,
    required this.weeklyPoints,
    required this.masteryPercent,
    this.onTap,
  });

  @override
  State<_TopicCard> createState() => _TopicCardState();
}

class _TopicCardState extends State<_TopicCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double clampedProgress = (widget.masteryPercent.clamp(0, 100)) / 100.0;
    const double lipHeight = 4.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap?.call();
      },
      onTapCancel: () => _setPressed(false),
      child: Stack(
        children: [
          Positioned.fill(
            top: lipHeight,
            child: Container(
              decoration: BoxDecoration(
                color: AppPalette.blue4,
                borderRadius: BorderRadius.circular(14.0),
              ),
            ),
          ),
          AnimatedPadding(
            duration: const Duration(milliseconds: 70),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(
              top: _isPressed ? lipHeight : 0.0,
              bottom: _isPressed ? 0.0 : lipHeight,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: _isPressed ? AppPalette.blue5 : AppPalette.white1,
                borderRadius: BorderRadius.circular(14.0),
                border: Border.all(color: AppPalette.blue4, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(widget.icon, color: AppPalette.blue3, size: 22.0),
                          const SizedBox(width: 8.0),
                          Text(
                            widget.topicName,
                            style: const TextStyle(
                              color: AppPalette.blue1,
                              fontSize: 16.0,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${widget.elo}',
                        style: const TextStyle(
                          color: AppPalette.blue3,
                          fontSize: 13.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Accuracy: ${widget.accuracyPercent}%',
                        style: const TextStyle(color: AppPalette.blue2, fontSize: 12.0),
                      ),
                      Text(
                        'Weekly Pts: ${widget.weeklyPoints}',
                        style: const TextStyle(color: AppPalette.blue2, fontSize: 12.0),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Topic Mastery',
                        style: TextStyle(
                          color: AppPalette.blue1,
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${widget.masteryPercent}%',
                        style: const TextStyle(
                          color: AppPalette.blue1,
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6.0),
                  LinearProgressIndicator(
                    value: clampedProgress,
                    backgroundColor: AppPalette.blue5,
                    color: AppPalette.blue3,
                    minHeight: 7.0,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _BottomTab({
    required this.icon,
    required this.label,
    required this.isActive,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isActive ? AppPalette.blue3 : AppPalette.blue2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22.0),
          const SizedBox(height: 2.0),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.0,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeView extends StatefulWidget {
  final AuthController authController;
  final ProfileController profileController;

  const HomeView({
    super.key,
    required this.authController,
    required this.profileController,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentUser();
    });
  }

  void _loadCurrentUser() {
    final uid = widget.authController.currentUser?.uid;
    if (uid != null && mounted) {
      widget.profileController.loadProfile(uid);
    }
  }

  Future<void> _openProfile() async {
    await Navigator.pushNamed(context, '/profile');
    if (mounted) {
      _loadCurrentUser();
    }
  }

  Future<void> _openLeaderboards() async {
    await Navigator.pushNamed(context, '/leaderboards');
    if (mounted) {
      _loadCurrentUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? activeUid = widget.authController.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppPalette.white1,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.profileController,
          builder: (context, _) {
            final user = widget.profileController.user;
            final bool isCurrentUserLoaded =
                user != null && (activeUid == null || user.userID == activeUid);

            if (widget.profileController.isLoading && !isCurrentUserLoaded) {
              return const Center(
                child: CircularProgressIndicator(color: AppPalette.blue3),
              );
            }

            if (!isCurrentUserLoaded) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.profileController.errorMessage ??
                            'Unable to load player data.',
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
                        onPressed: _loadCurrentUser,
                      ),
                    ],
                  ),
                ),
              );
            }

            final String todayUtc =
                DailyChallengeController.formatUtcDateKey(DateTime.now().toUtc());
            final bool isDailyChallengeDone =
                user.lastDailyChallengeDate == todayUtc;
            final int dailyStreak = widget.profileController.displayStreak;
            final Color streakColor =
                dailyStreak > 0 ? AppPalette.accent : Colors.grey;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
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
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  color: streakColor,
                                  size: 18.0,
                                ),
                                const SizedBox(width: 4.0),
                                Text(
                                  '$dailyStreak',
                                  style: TextStyle(
                                    color: streakColor,
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 12.0),
                                Text(
                                  '${user.weeklyScore} Weekly Points',
                                  style: const TextStyle(
                                    color: AppPalette.blue2,
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Text(
                          'Hello, ${user.username}',
                          style: const TextStyle(
                            color: AppPalette.blue1,
                            fontSize: 24.0,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          'Total Score: ${user.totalScore}',
                          style: const TextStyle(
                            color: AppPalette.blue2,
                            fontSize: 13.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: AppPalette.blue5,
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.track_changes_rounded,
                                    color: AppPalette.blue3,
                                    size: 20.0,
                                  ),
                                  SizedBox(width: 6.0),
                                  Text(
                                    'Daily Challenge',
                                    style: TextStyle(
                                      color: AppPalette.blue1,
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                isDailyChallengeDone
                                    ? "You've completed today's challenge! Come back tomorrow."
                                    : 'Complete your daily challenges to boost your weekly score and keep your streak!',
                                style: const TextStyle(
                                  color: AppPalette.blue2,
                                  fontSize: 13.0,
                                ),
                              ),
                              const SizedBox(height: 12.0),
                              AppButton(
                                label: isDailyChallengeDone
                                    ? 'Completed Today'
                                    : 'Start Daily Challenge',
                                isPrimary: !isDailyChallengeDone,
                                onPressed: () {
                                  if (isDailyChallengeDone) return;
                                  // TODO: open daily challenge view
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24.0),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              'Topics',
                              style: TextStyle(
                                color: AppPalette.blue1,
                                fontSize: 20.0,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Select a topic to start',
                              style: TextStyle(
                                color: AppPalette.blue2,
                                fontSize: 13.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12.0),
                        _TopicCard(
                          icon: Icons.functions_rounded,
                          topicName: 'Algebra',
                          elo: user.topicElo['algebra'] ?? 0,
                          accuracyPercent:
                              (user.runningAccuracy['algebra'] ?? 0.0).round(),
                          weeklyPoints:
                              user.weeklyCategoricalScores['algebra'] ?? 0,
                          masteryPercent:
                              (user.topicMastery['algebra'] ?? 0.0).round(),
                          onTap: () {
                            // TODO: open Algebra quiz
                          },
                        ),
                        const SizedBox(height: 14.0),
                        _TopicCard(
                          icon: Icons.change_history_rounded,
                          topicName: 'Geometry',
                          elo: user.topicElo['geometry'] ?? 0,
                          accuracyPercent:
                              (user.runningAccuracy['geometry'] ?? 0.0).round(),
                          weeklyPoints:
                              user.weeklyCategoricalScores['geometry'] ?? 0,
                          masteryPercent:
                              (user.topicMastery['geometry'] ?? 0.0).round(),
                          onTap: () {
                            // TODO: open Geometry quiz
                          },
                        ),
                        const SizedBox(height: 14.0),
                        _TopicCard(
                          icon: Icons.bar_chart_rounded,
                          topicName: 'Probability',
                          elo: user.topicElo['probability'] ?? 0,
                          accuracyPercent:
                              (user.runningAccuracy['probability'] ?? 0.0)
                                  .round(),
                          weeklyPoints:
                              user.weeklyCategoricalScores['probability'] ?? 0,
                          masteryPercent:
                              (user.topicMastery['probability'] ?? 0.0).round(),
                          onTap: () {
                            // TODO: open Probability quiz
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  decoration: const BoxDecoration(
                    color: AppPalette.white1,
                    border: Border(top: BorderSide(color: AppPalette.blue4)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _BottomTab(
                        icon: Icons.home_rounded,
                        label: 'Home',
                        isActive: true,
                        onTap: () {},
                      ),
                      _BottomTab(
                        icon: Icons.leaderboard_rounded,
                        label: 'Leaderboards',
                        isActive: false,
                        onTap: _openLeaderboards,
                      ),
                      _BottomTab(
                        icon: Icons.person_rounded,
                        label: 'Profile',
                        isActive: false,
                        onTap: _openProfile,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}