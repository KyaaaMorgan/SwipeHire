import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';

// Candidate screens
import '../candidate/swipe_screen.dart';
import '../candidate/matches_screen.dart';
import '../candidate/profile_screen.dart';

// Recruiter screens
import '../recruiter/recruiter_home_screen.dart';
import '../recruiter/recruiter_matches_screen.dart';
import '../recruiter/recruiter_profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isCandidate = auth.isCandidate;

    final screens = isCandidate ? _candidateScreens() : _recruiterScreens();
    final navItems = isCandidate ? _candidateNavItems() : _recruiterNavItems();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(isCandidate),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: _buildBottomNav(navItems),
    );
  }

  PreferredSizeWidget? _buildAppBar(bool isCandidate) {
    if (!isCandidate && _currentIndex == 0) return null;

    final titles = isCandidate
        ? ['Temukan Pekerjaan', 'Match Saya', 'Profil']
        : ['Lowongan Saya', 'Match Kandidat', 'Profil'];

    return AppBar(
      title: Text(
        titles[_currentIndex],
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
      actions: [
        if (isCandidate && _currentIndex == 0)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.tune_rounded),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Filter akan hadir di versi berikutnya'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav(List<_NavItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(
              items.length,
              (i) => Expanded(
                child: _NavButton(
                  item: items[i],
                  isSelected: _currentIndex == i,
                  onTap: () => setState(() => _currentIndex = i),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _candidateScreens() => [
        const CandidateSwipeScreen(),
        const CandidateMatchesScreen(),
        const CandidateProfileScreen(),
      ];

  List<Widget> _recruiterScreens() => [
        const RecruiterHomeScreen(),
        const RecruiterMatchesScreen(),
        const RecruiterProfileScreen(),
      ];

  List<_NavItem> _candidateNavItems() => [
        _NavItem(icon: Icons.swipe_rounded, label: 'Swipe', activeIcon: Icons.swipe),
        _NavItem(icon: Icons.favorite_border_rounded, label: 'Match', activeIcon: Icons.favorite_rounded),
        _NavItem(icon: Icons.person_outline_rounded, label: 'Profil', activeIcon: Icons.person_rounded),
      ];

  List<_NavItem> _recruiterNavItems() => [
        _NavItem(icon: Icons.work_outline_rounded, label: 'Lowongan', activeIcon: Icons.work_rounded),
        _NavItem(icon: Icons.people_outline_rounded, label: 'Match', activeIcon: Icons.people_rounded),
        _NavItem(icon: Icons.person_outline_rounded, label: 'Profil', activeIcon: Icons.person_rounded),
      ];
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  _NavItem({required this.icon, required this.activeIcon, required this.label});
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavButton({required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                key: ValueKey(isSelected),
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
