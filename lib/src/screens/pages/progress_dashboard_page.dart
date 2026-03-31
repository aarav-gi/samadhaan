import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/local_storage.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class ProgressDashboardPage extends StatefulWidget {
  const ProgressDashboardPage({super.key});

  @override
  State<ProgressDashboardPage> createState() => _ProgressDashboardPageState();
}

class _ProgressDashboardPageState extends State<ProgressDashboardPage> {
  final _storage = LocalStorage();
  ProgressSnapshot _snapshot = const ProgressSnapshot(
    weeklyStudyMinutes: 0,
    weeklyGoalMinutes: 0,
    accuracy: 0,
    strongestSubject: '—',
    weakestSubject: '—',
    revisionDueCount: 0,
  );
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final snapshot = await _storage.getProgressSnapshot();
    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = _snapshot.weeklyGoalMinutes == 0
        ? 0.0
        : (_snapshot.weeklyStudyMinutes / _snapshot.weeklyGoalMinutes).clamp(0.0, 1.0);
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Progress Dashboard',
            subtitle: 'Track consistency, weak topics, and revision readiness',
            icon: Icons.insights_rounded,
            colors: AppColors.gradientInfo,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    color: AppColors.primary,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      children: [
                        AppCard(
                          gradient: const [Color(0xFF111827), Color(0xFF312E81)],
                          hasBorder: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Weekly Goal',
                                style: TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_snapshot.weeklyStudyMinutes} / ${_snapshot.weeklyGoalMinutes} min',
                                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 16),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 10,
                                  backgroundColor: Colors.white24,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${(progress * 100).round()}% of your weekly target completed',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                label: 'Accuracy',
                                value: '${_snapshot.accuracy.toStringAsFixed(0)}%',
                                icon: Icons.track_changes_rounded,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                label: 'Revision Due',
                                value: '${_snapshot.revisionDueCount}',
                                icon: Icons.history_edu_rounded,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionHeader(title: 'Subject Insights'),
                              const SizedBox(height: 14),
                              _InsightTile(
                                title: 'Strongest subject',
                                value: _snapshot.strongestSubject,
                                icon: Icons.workspace_premium_rounded,
                                color: AppColors.success,
                                message: 'Keep building speed and confidence here.',
                              ),
                              const SizedBox(height: 12),
                              _InsightTile(
                                title: 'Weakest subject',
                                value: _snapshot.weakestSubject,
                                icon: Icons.auto_graph_rounded,
                                color: AppColors.error,
                                message: 'This needs revision reminders and targeted practice.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionHeader(title: 'Recommendations'),
                              SizedBox(height: 14),
                              _RecommendationRow(icon: Icons.flash_on_rounded, text: 'Do 10 MCQs in your weakest topic today.'),
                              SizedBox(height: 10),
                              _RecommendationRow(icon: Icons.menu_book_rounded, text: 'Open 2 bookmarked notes before your next test.'),
                              SizedBox(height: 10),
                              _RecommendationRow(icon: Icons.smart_toy_rounded, text: 'Use exam-focused AI mode for your next doubt session.'),
                            ],
                          ),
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

class _InsightTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String message;

  const _InsightTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              const SizedBox(height: 3),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 3),
              Text(message, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecommendationRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RecommendationRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    );
  }
}
