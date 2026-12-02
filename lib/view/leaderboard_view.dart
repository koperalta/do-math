import 'package:do_math/controller/leaderboard_controller.dart';
import 'package:do_math/controller/streak_controller.dart';
import 'package:do_math/model/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'assets/app_palette.dart';
import 'assets/app_button.dart';

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 42.0,
            height: 42.0,
            decoration: BoxDecoration(
              color: AppPalette.white2,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: AppPalette.blue4, width: 1.5),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppPalette.blue1,
              size: 22.0,
            ),
          ),
        ),
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_rounded,
              color: AppPalette.blue3,
              size: 22.0,
            ),
            SizedBox(width: 6.0),
            Text(
              'Leaderboards',
              style: TextStyle(
                color: AppPalette.blue1,
                fontSize: 20.0,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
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
      ],
    );
  }
}

class _WeeklyStandingsCard extends StatelessWidget {
  const _WeeklyStandingsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppPalette.white2,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppPalette.blue4, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 42.0,
            height: 42.0,
            decoration: BoxDecoration(
              color: AppPalette.blue5,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: AppPalette.blue3,
              size: 22.0,
            ),
          ),
          const SizedBox(width: 12.0),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Standings',
                  style: TextStyle(
                    color: AppPalette.blue1,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2.0),
                Text(
                  'Ranked by weekly score • Overall & per topic',
                  style: TextStyle(
                    color: AppPalette.blue2,
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  final String? selectedTopic;
  final ValueChanged<String?> onSelected;

  _CategoryTabs({
    required this.selectedTopic,
    required this.onSelected,
  });

  static const List _tabs = [
    {'label': 'Overall', 'topic': null},
    {'label': 'Algebra', 'topic': 'algebra'},
    {'label': 'Geometry', 'topic': 'geometry'},
    {'label': 'Probability', 'topic': 'probability'},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _tabs.map((tab) {
        final bool isSelected = selectedTopic == tab['topic'];
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3.0),
            child: GestureDetector(
              onTap: () => onSelected(tab['topic']),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                decoration: BoxDecoration(
                  color: isSelected ? AppPalette.blue5 : AppPalette.white2,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: isSelected ? AppPalette.blue3 : AppPalette.blue4,
                    width: isSelected ? 1.8 : 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  tab['label']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? AppPalette.blue3 : AppPalette.blue2,
                    fontSize: 12.0,
                    fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PodiumCard extends StatelessWidget {
  final LeaderboardEntry entry;
  final bool isFirstPlace;

  const _PodiumCard({
    required this.entry,
    required this.isFirstPlace,
  });

  @override
  Widget build(BuildContext context) {
    final Color badgeBg = isFirstPlace
        ? AppPalette.accent.withValues(alpha: 0.18)
        : AppPalette.blue5;
    final Color badgeText = isFirstPlace ? AppPalette.accent : AppPalette.blue2;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.0,
        vertical: isFirstPlace ? 16.0 : 12.0,
      ),
      decoration: BoxDecoration(
        color: entry.isCurrentUser ? AppPalette.blue5 : AppPalette.white2,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: isFirstPlace ? AppPalette.blue3 : AppPalette.blue4,
          width: isFirstPlace ? 2.0 : 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                color: badgeText,
                fontSize: 12.0,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            entry.user.username,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppPalette.blue1,
              fontSize: 13.0,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            '${entry.weeklyPoints}',
            style: const TextStyle(
              color: AppPalette.blue3,
              fontSize: 18.0,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Text(
            'weekly pts',
            style: TextStyle(
              color: AppPalette.blue2,
              fontSize: 10.0,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            '${entry.displayStreak}d • ${entry.totalPoints} tot',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppPalette.blue2,
              fontSize: 10.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentUserBanner extends StatelessWidget {
  final LeaderboardEntry entry;

  const _CurrentUserBanner({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: AppPalette.blue5,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppPalette.blue3, width: 2.0),
      ),
      child: Row(
        children: [
          Container(
            width: 40.0,
            height: 36.0,
            decoration: BoxDecoration(
              color: AppPalette.blue3,
              borderRadius: BorderRadius.circular(10.0),
            ),
            alignment: Alignment.center,
            child: Text(
              '#${entry.rank}',
              style: const TextStyle(
                color: AppPalette.white1,
                fontSize: 13.0,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry.user.username} (You)',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppPalette.blue1,
                    fontSize: 15.0,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  'Total: ${entry.totalPoints} • ${entry.displayStreak}-Day Streak',
                  style: const TextStyle(
                    color: AppPalette.blue3,
                    fontSize: 11.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.weeklyPoints}',
                style: const TextStyle(
                  color: AppPalette.blue1,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'weekly pts',
                style: TextStyle(
                  color: AppPalette.blue3,
                  fontSize: 10.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RankListCard extends StatelessWidget {
  final List<LeaderboardEntry> entries;

  const _RankListCard({required this.entries});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.white2,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppPalette.blue4, width: 1.5),
      ),
      child: Column(
        children: List.generate(entries.length, (index) {
          final entry = entries[index];
          final bool isLast = index == entries.length - 1;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: entry.isCurrentUser ? AppPalette.blue5 : Colors.transparent,
              borderRadius: BorderRadius.vertical(
                top: index == 0 ? const Radius.circular(14.0) : Radius.zero,
                bottom: isLast ? const Radius.circular(14.0) : Radius.zero,
              ),
              border: isLast
                  ? null
                  : const Border(
                      bottom: BorderSide(color: AppPalette.blue4, width: 1.0),
                    ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36.0,
                  height: 30.0,
                  decoration: BoxDecoration(
                    color: entry.isCurrentUser
                        ? AppPalette.blue3
                        : AppPalette.blue5,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '#${entry.rank}',
                    style: TextStyle(
                      color: entry.isCurrentUser
                          ? AppPalette.white1
                          : AppPalette.blue3,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.isCurrentUser
                            ? '${entry.user.username} (You)'
                            : entry.user.username,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppPalette.blue1,
                          fontSize: 14.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        'Total: ${entry.totalPoints} pts • ${entry.displayStreak}-Day Streak',
                        style: const TextStyle(
                          color: AppPalette.blue2,
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${entry.weeklyPoints}',
                      style: const TextStyle(
                        color: AppPalette.blue1,
                        fontSize: 15.0,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'weekly pts',
                      style: TextStyle(
                        color: AppPalette.blue2,
                        fontSize: 10.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class LeaderboardView extends StatefulWidget {
  final String? currentUserId;

  const LeaderboardView({
    super.key,
    required this.currentUserId,
  });

  @override
  State<LeaderboardView> createState() => _LeaderboardViewState();
}

class _LeaderboardViewState extends State<LeaderboardView> {
  late final LeaderboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LeaderboardController(
      userService: UserService(),
      streakController: StreakController(),
    );
    _controller.loadLeaderboard(
      currentUserId: widget.currentUserId,
      topic: null,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildPodium(List<LeaderboardEntry> entries) {
    final LeaderboardEntry? first = entries.isNotEmpty ? entries[0] : null;
    final LeaderboardEntry? second = entries.length > 1 ? entries[1] : null;
    final LeaderboardEntry? third = entries.length > 2 ? entries[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: second != null
              ? _PodiumCard(entry: second, isFirstPlace: false)
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: first != null
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _PodiumCard(entry: first, isFirstPlace: true),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: third != null
              ? _PodiumCard(entry: third, isFirstPlace: false)
              : const SizedBox.shrink(),
        ),
      ],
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
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final entries = _controller.entries;
              final remainingEntries =
                  entries.length > 3 ? entries.sublist(3) : <LeaderboardEntry>[];

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _TopBar(),
                    const SizedBox(height: 18.0),
                    const _WeeklyStandingsCard(),
                    const SizedBox(height: 14.0),
                    _CategoryTabs(
                      selectedTopic: _controller.selectedTopic,
                      onSelected: (topic) {
                        _controller.loadLeaderboard(
                          currentUserId: widget.currentUserId,
                          topic: topic,
                        );
                      },
                    ),
                    const SizedBox(height: 20.0),
                    if (_controller.isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.0),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppPalette.blue3,
                          ),
                        ),
                      )
                    else if (_controller.errorMessage != null)
                      Column(
                        children: [
                          Text(
                            _controller.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppPalette.blue1,
                              fontSize: 15.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          AppButton(
                            label: 'Retry',
                            isPrimary: true,
                            onPressed: () {
                              _controller.loadLeaderboard(
                                currentUserId: widget.currentUserId,
                                topic: _controller.selectedTopic,
                              );
                            },
                          ),
                        ],
                      )
                    else if (entries.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.0),
                        child: Center(
                          child: Text(
                            'No rankings yet. Play a session to claim #1!',
                            style: TextStyle(
                              color: AppPalette.blue2,
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      _buildPodium(entries),
                      if (_controller.currentUserEntry != null) ...[
                        const SizedBox(height: 16.0),
                        _CurrentUserBanner(entry: _controller.currentUserEntry!),
                      ],
                      if (remainingEntries.isNotEmpty) ...[
                        const SizedBox(height: 16.0),
                        _RankListCard(entries: remainingEntries),
                      ],
                    ],
                    const SizedBox(height: 24.0),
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