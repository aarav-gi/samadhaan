import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../theme.dart';
import 'pages/ai_chat_page.dart';
import 'pages/home_page.dart';
import 'pages/mcq_page.dart';
import 'pages/profile_page.dart';
import 'pages/study_materials_page.dart';

class MainShell extends StatefulWidget {
  final bool isDarkMode;
  final Future<void> Function() onToggleTheme;

  const MainShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _index = 0;
  late final List<AnimationController> _iconControllers;

  static const _destinations = [
    _NavDest(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavDest(icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book_rounded, label: 'Study'),
    _NavDest(icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome_rounded, label: 'AI Tutor'),
    _NavDest(icon: Icons.quiz_outlined, activeIcon: Icons.quiz_rounded, label: 'Practice'),
    _NavDest(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    _iconControllers = List.generate(
      _destinations.length,
      (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 250)),
    );
    _iconControllers[0].forward();
  }

  @override
  void dispose() {
    for (final c in _iconControllers) c.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_index == index) return;
    HapticFeedback.selectionClick();
    _iconControllers[_index].reverse();
    _iconControllers[index].forward();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      HomePage(onNavigate: _onTabTapped),
      const StudyMaterialsPage(),
      const AiChatPage(),
      const McqPage(),
      ProfilePage(isDarkMode: widget.isDarkMode, onToggleTheme: widget.onToggleTheme),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _BottomNav(
        destinations: _destinations,
        currentIndex: _index,
        controllers: _iconControllers,
        onTap: _onTabTapped,
        isDark: isDark,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final List<_NavDest> destinations;
  final int currentIndex;
  final List<AnimationController> controllers;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _BottomNav({
    required this.destinations,
    required this.currentIndex,
    required this.controllers,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
        boxShadow: AppShadows.navBar,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(
              destinations.length,
              (i) => Expanded(
                child: _NavItem(
                  dest: destinations[i],
                  isSelected: currentIndex == i,
                  controller: controllers[i],
                  onTap: () => onTap(i),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDest {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavDest({required this.icon, required this.activeIcon, required this.label});
}

class _NavItem extends StatelessWidget {
  final _NavDest dest;
  final bool isSelected;
  final AnimationController controller;
  final VoidCallback onTap;

  const _NavItem({
    required this.dest,
    required this.isSelected,
    required this.controller,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final t = controller.value;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withSafeOpacity(0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isSelected ? dest.activeIcon : dest.icon,
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                  size: 22 + (t * 1.5),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dest.label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}