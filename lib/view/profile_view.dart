import 'package:do_math/controller/auth_controller.dart';
import 'package:do_math/controller/firebase_connector.dart';
import 'package:do_math/controller/profile_controller.dart';
import 'package:do_math/controller/streak_controller.dart';
import 'package:do_math/model/auth_service.dart';
import 'package:do_math/model/profile_models.dart';
import 'package:do_math/model/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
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

class _ProfileHeader extends StatelessWidget {
  final String username;

  const _ProfileHeader({required this.username});

  @override
  Widget build(BuildContext context) {
    final String initial =
        username.isNotEmpty ? username[0].toUpperCase() : 'P';

    return Row(
      children: [
        Container(
          width: 64.0,
          height: 64.0,
          decoration: BoxDecoration(
            color: AppPalette.blue3,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: AppPalette.blue2.withValues(alpha: 0.18),
                blurRadius: 12.0,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              color: AppPalette.white1,
              fontSize: 28.0,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                username,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppPalette.blue1,
                  fontSize: 24.0,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.35,
                ),
              ),
              const SizedBox(height: 2.0),
              const Text(
                'Player Profile',
                style: TextStyle(
                  color: AppPalette.blue3,
                  fontSize: 14.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconBgColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconBgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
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
              child: Icon(
                icon,
                color: AppPalette.white1,
                size: 18.0,
              ),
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

class _MasteryTable extends StatelessWidget {
  final List<TopicMasteryRow> rows;

  const _MasteryTable({required this.rows});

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
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: const BoxDecoration(
              color: AppPalette.blue5,
              borderRadius: BorderRadius.vertical(top: Radius.circular(14.0)),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Topic',
                    style: TextStyle(
                      color: AppPalette.blue1,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Elo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppPalette.blue1,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Acc.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppPalette.blue1,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Mastery',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: AppPalette.blue1,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Table Rows
          ...List.generate(rows.length, (index) {
            final row = rows[index];
            final bool isLast = index == rows.length - 1;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : const Border(
                        bottom: BorderSide(
                          color: AppPalette.blue4,
                          width: 1.0,
                        ),
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      row.displayName,
                      style: const TextStyle(
                        color: AppPalette.blue1,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${row.currentElo}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppPalette.blue3,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${row.runningAccuracy.toStringAsFixed(1)}%',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppPalette.blue2,
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${row.masteryPercent.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            color: AppPalette.blue1,
                            fontSize: 13.0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5.0),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6.0),
                          child: LinearProgressIndicator(
                            value: (row.masteryPercent / 100.0).clamp(0.0, 1.0),
                            minHeight: 7.0,
                            backgroundColor: AppPalette.blue5,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppPalette.blue3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class ProfileView extends StatefulWidget {
  final String userID;

  const ProfileView({
    super.key,
    required this.userID,
  });

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final ProfileController _profileController;
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _profileController = ProfileController(
      UserService(),
      StreakController(),
    );
    _authController = AuthController(
      AuthService(FirebaseConnector.auth, FirebaseConnector.db),
    );
    _profileController.loadProfile(widget.userID);
  }

  @override
  void dispose() {
    _profileController.dispose();
    _authController.dispose();
    super.dispose();
  }
  Future<void> _handleSignOut() async {
    await _authController.signOut();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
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
            listenable: _profileController,
            builder: (context, _) {
              if (_profileController.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppPalette.blue3),
                );
              }

              if (_profileController.errorMessage != null ||
                  _profileController.user == null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 16.0),
                        child: _TopBar(),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _profileController.errorMessage ??
                                  'Unable to load profile.',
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
                              onPressed: () {
                                _profileController.loadProfile(widget.userID);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              final user = _profileController.user!;

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 16.0),
                      child: _TopBar(),
                    ),
                    const SizedBox(height: 28.0),
                    _ProfileHeader(username: user.username),
                    const SizedBox(height: 24.0),

                    // Stats Row
                    Row(
                      children: [
                        _StatCard(
                          label: 'Total Score',
                          value: '${user.totalScore}',
                          icon: Icons.emoji_events_rounded,
                          iconBgColor: AppPalette.blue3,
                        ),
                        const SizedBox(width: 12.0),
                        _StatCard(
                          label: 'Weekly',
                          value: '${user.weeklyScore}',
                          icon: Icons.leaderboard_rounded,
                          iconBgColor: AppPalette.blue2,
                        ),
                        const SizedBox(width: 12.0),
                        _StatCard(
                          label: 'Streak',
                          value: '${_profileController.displayStreak}d',
                          icon: Icons.local_fire_department_rounded,
                          iconBgColor: AppPalette.accent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32.0),

                    // Mastery Section
                    const Text(
                      'Topic Mastery',
                      style: TextStyle(
                        color: AppPalette.blue1,
                        fontSize: 20.0,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    _MasteryTable(rows: _profileController.masteryTable),
                    const SizedBox(height: 32.0),
                    AppButton(
                      label: 'Sign Out',
                      isPrimary: false,
                      onPressed: _handleSignOut,
                    ),
                    const SizedBox(height: 32.0),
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