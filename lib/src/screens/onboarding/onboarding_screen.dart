import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../../services/local_storage.dart';
import '../../models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageController = PageController();
  int _currentPage = 0;
  late final AnimationController _animController;

  // Step 2 — preferences
  String _selectedClass = '10';
  String _selectedBoard = 'CBSE';
  String _selectedGoal = 'Board Exam';
  final Set<String> _selectedSubjects = {};

  static const _classes = ['6','7','8','9','10','11','12'];
  static const _boards = ['CBSE','ICSE','State Board','IB'];
  static const _goals = ['Board Exam','JEE','NEET','UPSC','General Study'];
  static const _subjects = [
    'Mathematics','Physics','Chemistry','Biology',
    'English','History','Geography','Computer Science',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final prefs = UserPreferences(
      className: _selectedClass,
      board: _selectedBoard,
      examGoal: _selectedGoal,
      favoriteSubjects: _selectedSubjects.toList(),
    );
    await LocalStorage().saveUserPreferences(prefs);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D0B1E), Color(0xFF1A1245), Color(0xFF0D0B1E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Decorative circles
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withSafeOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withSafeOpacity(0.08),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Skip button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _finish,
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            color: Colors.white54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Page indicator
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: List.generate(3, (i) => Expanded(
                      child: Container(
                        margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                        height: 3,
                        decoration: BoxDecoration(
                          color: i <= _currentPage
                              ? AppColors.primary
                              : Colors.white.withSafeOpacity(0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    )),
                  ),
                ),

                // Pages
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    children: [
                      _WelcomePage(),
                      _PreferencesPage(
                        selectedClass: _selectedClass,
                        selectedBoard: _selectedBoard,
                        classes: _classes,
                        boards: _boards,
                        onClassChange: (v) => setState(() => _selectedClass = v),
                        onBoardChange: (v) => setState(() => _selectedBoard = v),
                      ),
                      _GoalSubjectsPage(
                        selectedGoal: _selectedGoal,
                        selectedSubjects: _selectedSubjects,
                        goals: _goals,
                        subjects: _subjects,
                        onGoalChange: (v) => setState(() => _selectedGoal = v),
                        onSubjectToggle: (v) => setState(() {
                          _selectedSubjects.contains(v)
                              ? _selectedSubjects.remove(v)
                              : _selectedSubjects.add(v);
                        }),
                      ),
                    ],
                  ),
                ),

                // Bottom CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: GradientButton(
                    label: _currentPage < 2 ? 'Continue' : 'Get Started',
                    onPressed: _nextPage,
                    colors: AppColors.gradientPrimary,
                    icon: _currentPage < 2
                        ? Icons.arrow_forward_rounded
                        : Icons.rocket_launch_rounded,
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

// ─── Page 1: Welcome ──────────────────────────────────────────────────────────
class _WelcomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.gradientHome),
                borderRadius: BorderRadius.circular(36),
                boxShadow: AppShadows.glowStrong(AppColors.primary),
              ),
              child: const Icon(Icons.school_rounded, color: Colors.white, size: 64),
            ),
          ),
          const SizedBox(height: 36),
          const Text(
            'Welcome to\nSamadhaan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your AI-powered study companion. Learn smarter, score higher, and achieve your goals.',
            style: TextStyle(
              color: Colors.white.withSafeOpacity(0.7),
              fontSize: 16,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 36),
          _FeatureRow(icon: Icons.auto_awesome_rounded, color: AppColors.primary,
              text: 'AI Tutor — ask anything, get clear answers'),
          const SizedBox(height: 16),
          _FeatureRow(icon: Icons.quiz_rounded, color: AppColors.success,
              text: 'MCQ Practice — test yourself daily'),
          const SizedBox(height: 16),
          _FeatureRow(icon: Icons.groups_rounded, color: AppColors.secondary,
              text: 'Study Groups — collaborate with peers'),
          const SizedBox(height: 16),
          _FeatureRow(icon: Icons.menu_book_rounded, color: AppColors.info,
              text: 'Study Materials — notes & resources'),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _FeatureRow({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withSafeOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Page 2: Preferences ─────────────────────────────────────────────────────
class _PreferencesPage extends StatelessWidget {
  final String selectedClass;
  final String selectedBoard;
  final List<String> classes;
  final List<String> boards;
  final ValueChanged<String> onClassChange;
  final ValueChanged<String> onBoardChange;

  const _PreferencesPage({
    required this.selectedClass,
    required this.selectedBoard,
    required this.classes,
    required this.boards,
    required this.onClassChange,
    required this.onBoardChange,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.gradientInfo),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.tune_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 24),
          const Text(
            'Set up your\nlearning profile',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Personalised content based on your class and board',
            style: TextStyle(color: Colors.white.withSafeOpacity(0.6), fontSize: 15),
          ),
          const SizedBox(height: 32),
          _OnboardLabel(label: 'Select your Class'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: classes.map((c) => _SelectChip(
              label: 'Class $c',
              isSelected: selectedClass == c,
              onTap: () => onClassChange(c),
            )).toList(),
          ),
          const SizedBox(height: 28),
          _OnboardLabel(label: 'Select your Board'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: boards.map((b) => _SelectChip(
              label: b,
              isSelected: selectedBoard == b,
              onTap: () => onBoardChange(b),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Page 3: Goals & Subjects ─────────────────────────────────────────────────
class _GoalSubjectsPage extends StatelessWidget {
  final String selectedGoal;
  final Set<String> selectedSubjects;
  final List<String> goals;
  final List<String> subjects;
  final ValueChanged<String> onGoalChange;
  final ValueChanged<String> onSubjectToggle;

  const _GoalSubjectsPage({
    required this.selectedGoal,
    required this.selectedSubjects,
    required this.goals,
    required this.subjects,
    required this.onGoalChange,
    required this.onSubjectToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.gradientSuccess),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.flag_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 24),
          const Text(
            'What are you\nstudying for?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'We\'ll tailor content to match your goal',
            style: TextStyle(color: Colors.white.withSafeOpacity(0.6), fontSize: 15),
          ),
          const SizedBox(height: 32),
          _OnboardLabel(label: 'Exam Goal'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: goals.map((g) => _SelectChip(
              label: g,
              isSelected: selectedGoal == g,
              onTap: () => onGoalChange(g),
            )).toList(),
          ),
          const SizedBox(height: 28),
          _OnboardLabel(label: 'Favourite Subjects (optional)'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: subjects.map((s) => _SelectChip(
              label: s,
              isSelected: selectedSubjects.contains(s),
              onTap: () => onSubjectToggle(s),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _OnboardLabel extends StatelessWidget {
  final String label;
  const _OnboardLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: AppColors.gradientPrimary)
              : null,
          color: isSelected
              ? null
              : Colors.white.withSafeOpacity(0.08),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : Colors.white.withSafeOpacity(0.2),
          ),
          boxShadow: isSelected ? AppShadows.glow(AppColors.primary) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}