import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/materials_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class TestPapersPage extends StatefulWidget {
  const TestPapersPage({super.key});

  @override
  State<TestPapersPage> createState() => _TestPapersPageState();
}

class _TestPapersPageState extends State<TestPapersPage> {
  final _service = TestService();
  bool _loading = true;
  String? _error;
  List<TestPaper> _papers = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final papers = await _service.fetchTestPapers();
      if (mounted) setState(() => _papers = papers.isNotEmpty ? papers : _fallback);
    } catch (_) {
      if (mounted) setState(() => _papers = _fallback);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static final List<TestPaper> _fallback = [
    const TestPaper(id: '1', title: 'Mid-Term Physics Exam', subject: 'Physics',
        className: '11', durationMinutes: 90, totalMarks: 100,
        questionCount: 25, difficulty: TestDifficulty.medium),
    const TestPaper(id: '2', title: 'Calculus Quiz 1', subject: 'Mathematics',
        className: '12', durationMinutes: 45, totalMarks: 50,
        questionCount: 15, difficulty: TestDifficulty.easy),
    const TestPaper(id: '3', title: 'Data Structures Final', subject: 'Computer Science',
        className: '12', durationMinutes: 120, totalMarks: 150,
        questionCount: 40, difficulty: TestDifficulty.hard),
    const TestPaper(id: '4', title: 'Organic Chemistry Test', subject: 'Chemistry',
        className: '11', durationMinutes: 60, totalMarks: 80,
        questionCount: 20, difficulty: TestDifficulty.medium),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Test Papers',
            subtitle: 'Practice with previous years & mock tests',
            icon: Icons.assignment_rounded,
            colors: AppColors.gradientWarning,
            trailing: IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return _TestShimmer();

    if (_error != null) return ErrorState(message: _error!, onRetry: _load);

    if (_papers.isEmpty) {
      return const EmptyState(
        icon: Icons.assignment_outlined,
        title: 'No Test Papers',
        message: 'No test papers available yet. Check back later.',
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: _papers.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _TestPaperCard(paper: _papers[i]),
        ),
      ),
    );
  }
}

// ── Test Paper Card ───────────────────────────────────────────────────────────
class _TestPaperCard extends StatelessWidget {
  final TestPaper paper;
  const _TestPaperCard({required this.paper});

  Color get _diffColor {
    switch (paper.difficulty) {
      case TestDifficulty.easy: return AppColors.success;
      case TestDifficulty.hard: return AppColors.error;
      default: return AppColors.warning;
    }
  }

  Color get _subjectColor {
    switch (paper.subject.toLowerCase()) {
      case 'physics': return AppColors.info;
      case 'mathematics': return AppColors.primary;
      case 'chemistry': return const Color(0xFFFF6B35);
      case 'computer science': return AppColors.success;
      default: return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _subjectColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.description_rounded,
                    color: _subjectColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paper.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        TagBadge(label: paper.subject, color: _subjectColor),
                        TagBadge(
                            label: paper.difficulty.label, color: _diffColor),
                        if (paper.className.isNotEmpty)
                          TagBadge(
                              label: 'Class ${paper.className}',
                              color: AppColors.info),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stats Row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkBg
                  : AppColors.lightBg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  icon: Icons.timer_outlined,
                  value: '${paper.durationMinutes} min',
                  label: 'Duration',
                ),
                _Divider(),
                _StatItem(
                  icon: Icons.quiz_outlined,
                  value: '${paper.questionCount} Qs',
                  label: 'Questions',
                ),
                _Divider(),
                _StatItem(
                  icon: Icons.star_outline_rounded,
                  value: '${paper.totalMarks} pts',
                  label: 'Total Marks',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Start Button
          GradientButton(
            label: 'Start Test',
            onPressed: () => showAppSnack(
              context,
              'Connect backend to unlock tests.',
            ),
            colors: [_subjectColor, _subjectColor.withValues(alpha: 0.7)],
            icon: Icons.play_arrow_rounded,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatItem({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: AppColors.textMuted.withValues(alpha: 0.2));
  }
}

class _TestShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          height: 180,
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                ShimmerBox(width: 52, height: 52, borderRadius: BorderRadius.circular(14)),
                const SizedBox(width: 14),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: double.infinity, height: 16),
                    SizedBox(height: 8),
                    ShimmerBox(width: 140, height: 12),
                  ],
                )),
              ]),
              const Spacer(),
              ShimmerBox(width: double.infinity, height: 40, borderRadius: BorderRadius.circular(AppRadius.md)),
            ],
          ),
        ),
      ),
    );
  }
}
