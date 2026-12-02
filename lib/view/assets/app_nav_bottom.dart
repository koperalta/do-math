import 'package:flutter/material.dart';
import 'app_palette.dart';

class AppBottomNav extends StatelessWidget {
  /// 0 = Home, 1 = Leaderboards, 2 = Profile
  final int currentIndex;
  final bool isSubPage;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    this.isSubPage = false,
  });

  void _onTabTapped(BuildContext context, int targetIndex) {
    if (targetIndex == currentIndex && !isSubPage) return;

    switch (targetIndex) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        break;
      case 1:
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/leaderboards',
          (route) => false,
        );
        break;
      case 2:
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/profile',
          (route) => false,
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppPalette.white1,
        border: Border(top: BorderSide(color: AppPalette.blue4)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomTab(
                icon: Icons.home_rounded,
                label: 'Home',
                isActive: currentIndex == 0,
                onTap: () => _onTabTapped(context, 0),
              ),
              _BottomTab(
                icon: Icons.leaderboard_rounded,
                label: 'Leaderboards',
                isActive: currentIndex == 1,
                onTap: () => _onTabTapped(context, 1),
              ),
              _BottomTab(
                icon: Icons.person_rounded,
                label: 'Profile',
                isActive: currentIndex == 2,
                onTap: () => _onTabTapped(context, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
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