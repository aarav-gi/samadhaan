import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models.dart';
import '../../services/local_storage.dart';
import '../../services/materials_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class McqPage extends StatefulWidget {
  const McqPage({super.key});

  @override
  State<McqPage> createState() => _McqPageState();
}

class _McqPageState extends State<McqPage> with TickerProviderStateMixin {
  final _service = TestService();
  bool _loading = true;
  List<McqQuestion> _questions = const [];
  int _currentIndex = 0;
  int? _selectedIndex;
  bool _isAnswered = false;
  int _score = 0;
  bool _isComplete = false;
  String _selectedSubject = 'All';
  final List<McqAnswerRecord> _answers = [];

  // Timer
  int _secondsLeft = 30;
  Timer? _timer;
  bool _timedOut = false;

  late final AnimationController _progressController;
  late final AnimationController _questionController;

  static const _subjects = ['All', 'Physics', 'Math', 'Chemistry', 'Biology', 'CS', 'History'];

  static final List<McqQuestion> _fallback = [
    const McqQuestion(id: '1', question: 'What is the SI unit of force?',
        options: ['Newton', 'Joule', 'Watt', 'Pascal'], correctAnswerIndex: 0,
        explanation: 'Force is measured in Newtons (N), named after Sir Isaac Newton. F = ma',
        subject: 'Physics', difficulty: QuestionDifficulty.easy),
    const McqQuestion(id: '2', question: 'Which of these is a prime number?',
        options: ['4', '9', '15', '17'], correctAnswerIndex: 3,
        explanation: '17 is prime — divisible only by 1 and itself. 4=2×2, 9=3×3, 15=3×5.',
        subject: 'Math', difficulty: QuestionDifficulty.easy),
    const McqQuestion(id: '3', question: 'What does CPU stand for?',
        options: ['Central Processing Unit', 'Computer Personal Unit',
          'Central Peripheral Unit', 'Core Processing Unit'],
        correctAnswerIndex: 0,
        explanation: 'CPU = Central Processing Unit, the brain of the computer that executes instructions.',
        subject: 'CS', difficulty: QuestionDifficulty.easy),
    const McqQuestion(id: '4', question: 'Photosynthesis occurs in which organelle?',
        options: ['Mitochondria', 'Nucleus', 'Chloroplast', 'Ribosome'],
        correctAnswerIndex: 2,
        explanation: 'Chloroplasts contain chlorophyll and are where light energy is converted to glucose.',
        subject: 'Biology', difficulty: QuestionDifficulty.medium),
    const McqQuestion(id: '5', question: 'What is the chemical symbol for Gold?',
        options: ['Go', 'Gd', 'Au', 'Ag'], correctAnswerIndex: 2,
        explanation: 'Gold\'s symbol Au comes from "Aurum", the Latin word for gold.',
        subject: 'Chemistry', difficulty: QuestionDifficulty.medium),
    const McqQuestion(id: '6', question: 'What is Newton\'s second law of motion?',
        options: ['F = mv', 'F = ma', 'F = m/a', 'F = a/m'], correctAnswerIndex: 1,
        explanation: 'F = ma: Force equals mass multiplied by acceleration.',
        subject: 'Physics', difficulty: QuestionDifficulty.medium),
    const McqQuestion(id: '7', question: 'What is the value of π (pi) to 2 decimal places?',
        options: ['3.12', '3.14', '3.16', '3.18'], correctAnswerIndex: 1,
        explanation: 'π ≈ 3.14159... commonly rounded to 3.14.',
        subject: 'Math', difficulty: QuestionDifficulty.easy),
    const McqQuestion(id: '8', question: 'Which planet is known as the Red Planet?',
        options: ['Venus', 'Jupiter', 'Mars', 'Saturn'], correctAnswerIndex: 2,
        explanation: 'Mars appears red due to iron oxide (rust) on its surface.',
        subject: 'Science', difficulty: QuestionDifficulty.easy),
  ];

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _questionController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final qs = await _service.fetchMcqQuestions();
      if (mounted) {
        setState(() => _questions = qs.isNotEmpty ? qs : _fallback);
      }
    } catch (_) {
      if (mounted) setState(() => _questions = _fallback);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _startTimer();
        _progressController.animateTo(1 / _filteredQuestions.length);
      }
    }
  }

  List<McqQuestion> get _filteredQuestions => _selectedSubject == 'All'
      ? _questions
      : _questions.where((q) => q.subject == _selectedSubject).toList();

  void _startTimer() {
    _timer?.cancel();
    setState(() { _secondsLeft = 30; _timedOut = false; });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          t.cancel();
          _timedOut = true;
          if (!_isAnswered) _autoSubmit();
        }
      });
    });
  }

  void _autoSubmit() {
    HapticFeedback.mediumImpact();
    final q = _filteredQuestions[_currentIndex];
    setState(() {
      _isAnswered = true;
      _answers.add(McqAnswerRecord(
        question: q,
        selectedIndex: null,
        isCorrect: false,
      ));
    });
  }

  void _selectOption(int index) {
    if (_isAnswered) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  void _submitAnswer() {
    if (_selectedIndex == null && !_timedOut) return;
    _timer?.cancel();
    HapticFeedback.mediumImpact();
    final qs = _filteredQuestions;
    final isCorrect = _selectedIndex == qs[_currentIndex].correctAnswerIndex;
    setState(() {
      _isAnswered = true;
      if (isCorrect) _score++;
      _answers.add(McqAnswerRecord(
        question: qs[_currentIndex],
        selectedIndex: _selectedIndex,
        isCorrect: isCorrect,
      ));
    });
    if (isCorrect) HapticFeedback.heavyImpact();
  }

  void _nextQuestion() {
    final qs = _filteredQuestions;
    if (_currentIndex >= qs.length - 1) {
      _timer?.cancel();
      setState(() => _isComplete = true);
      LocalStorage().incrementStat('questionsAttempted');
      return;
    }
    _questionController.forward().then((_) => _questionController.reverse());
    setState(() {
      _currentIndex++;
      _selectedIndex = null;
      _isAnswered = false;
      _timedOut = false;
    });
    _progressController.animateTo((_currentIndex + 1) / qs.length);
    _startTimer();
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedIndex = null;
      _isAnswered = false;
      _score = 0;
      _isComplete = false;
      _answers.clear();
      _timedOut = false;
    });
    _progressController.animateTo(1 / _filteredQuestions.length);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: Column(
          children: [
            GradientHeader(title: 'MCQ Practice', subtitle: 'Test your knowledge',
                icon: Icons.quiz_rounded, colors: AppColors.gradientSuccess),
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
      );
    }

    if (_isComplete) {
      return _ResultScreen(
        result: McqAttemptResult(
          score: _score,
          total: _filteredQuestions.length,
          timeTaken: const Duration(minutes: 5),
          answers: _answers,
        ),
        onRestart: _restart,
        onReview: () => _showReviewSheet(context),
      );
    }

    final qs = _filteredQuestions;
    if (qs.isEmpty) {
      return Scaffold(
        body: Column(
          children: [
            GradientHeader(title: 'MCQ Practice', subtitle: 'Test your knowledge',
                icon: Icons.quiz_rounded, colors: AppColors.gradientSuccess),
            Expanded(child: EmptyState(
              icon: Icons.quiz_rounded,
              title: 'No questions for "$_selectedSubject"',
              message: 'Try selecting a different subject.',
              actionLabel: 'Show All',
              onAction: () => setState(() { _selectedSubject = 'All'; _currentIndex = 0; }),
            )),
          ],
        ),
      );
    }

    final question = qs[_currentIndex];
    final progress = (_currentIndex + 1) / qs.length;

    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'MCQ Practice',
            subtitle: 'Test your knowledge with quick quizzes',
            icon: Icons.quiz_rounded,
            colors: AppColors.gradientSuccess,
            trailing: TagBadge(label: '$_score pts', color: Colors.white),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subject filter
                  FilterChipRow(
                    items: _subjects,
                    selected: _selectedSubject,
                    onSelect: (v) {
                      setState(() { _selectedSubject = v; _currentIndex = 0; _selectedIndex = null; _isAnswered = false; _score = 0; _answers.clear(); });
                      _startTimer();
                    },
                  ),
                  const SizedBox(height: 20),

                  // Progress + Timer
                  _ProgressHeader(
                    current: _currentIndex + 1,
                    total: qs.length,
                    score: _score,
                    secondsLeft: _secondsLeft,
                    isAnswered: _isAnswered,
                  ),
                  const SizedBox(height: 16),

                  // Animated progress bar
                  AnimatedBuilder(
                    animation: _progressController,
                    builder: (_, __) => ClipRRect(
                      borderRadius: const BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.lightBorder,
                        valueColor: const AlwaysStoppedAnimation(AppColors.success),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Badges
                  Row(
                    children: [
                      if (question.subject != null)
                        TagBadge(label: question.subject!, color: AppColors.success),
                      const SizedBox(width: 8),
                      DifficultyBadge(label: question.difficulty.name),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Question
                  Text(
                    'Q${_currentIndex + 1}. ${question.question}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Options
                  ...List.generate(question.options.length, (i) =>
                    _OptionTile(
                      label: String.fromCharCode(65 + i),
                      text: question.options[i],
                      state: _optionState(i, question.correctAnswerIndex),
                      onTap: () => _selectOption(i),
                    ),
                  ),

                  // Time out message
                  if (_timedOut && _isAnswered)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: const BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        children: const [
                          const Icon(Icons.timer_off_rounded, color: AppColors.warning, size: 18),
                          const SizedBox(width: 8),
                          Text('Time\'s up! Moving to next question.',
                              style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    ),

                  // Explanation
                  if (_isAnswered && question.explanation != null) ...[
                    const SizedBox(height: 20),
                    _ExplanationCard(text: question.explanation!),
                  ],

                  const SizedBox(height: 24),

                  // Actions
                  if (!_isAnswered)
                    GradientButton(
                      label: 'Submit Answer',
                      onPressed: _selectedIndex != null ? _submitAnswer : null,
                      colors: AppColors.gradientSuccess,
                    )
                  else
                    GradientButton(
                      label: _currentIndex < qs.length - 1 ? 'Next Question →' : 'View Results',
                      onPressed: _nextQuestion,
                      colors: AppColors.gradientPrimary,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _OptionState _optionState(int i, int correct) {
    if (!_isAnswered) {
      return _selectedIndex == i ? _OptionState.selected : _OptionState.idle;
    }
    if (i == correct) return _OptionState.correct;
    if (i == _selectedIndex) return _OptionState.wrong;
    return _OptionState.idle;
  }

  void _showReviewSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, ctrl) => _ReviewSheet(answers: _answers, scrollController: ctrl),
      ),
    );
  }
}

// ─── Progress Header ──────────────────────────────────────────────────────────
class _ProgressHeader extends StatelessWidget {
  final int current, total, score, secondsLeft;
  final bool isAnswered;

  const _ProgressHeader({
    required this.current, required this.total, required this.score,
    required this.secondsLeft, required this.isAnswered,
  });

  @override
  Widget build(BuildContext context) {
    final timerColor = secondsLeft > 15
        ? AppColors.success
        : secondsLeft > 8
            ? AppColors.warning
            : AppColors.error;

    return Row(
      children: [
        Text('$current / $total', style: Theme.of(context).textTheme.titleSmall),
        const Spacer(),
        if (!isAnswered)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: timerColor.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: timerColor.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                const Icon(Icons.timer_rounded, color: timerColor, size: 15),
                const SizedBox(width: 5),
                Text(
                  '${secondsLeft}s',
                  style: TextStyle(
                    color: timerColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(width: 12),
        TagBadge(label: '$score pts', color: AppColors.primary),
      ],
    );
  }
}

// ─── Option Tile ──────────────────────────────────────────────────────────────
enum _OptionState { idle, selected, correct, wrong }

class _OptionTile extends StatelessWidget {
  final String label, text;
  final _OptionState state;
  final VoidCallback onTap;

  const _OptionTile({required this.label, required this.text, required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color borderColor, bgColor, textColor;
    IconData? trailingIcon;

    switch (state) {
      case _OptionState.selected:
        borderColor = AppColors.primary;
        bgColor = AppColors.primary.withValues(alpha: 0.1);
        textColor = AppColors.primary;
        trailingIcon = null;
        break;
      case _OptionState.correct:
        borderColor = AppColors.success;
        bgColor = AppColors.success.withValues(alpha: 0.1);
        textColor = AppColors.success;
        trailingIcon = Icons.check_circle_rounded;
        break;
      case _OptionState.wrong:
        borderColor = AppColors.error;
        bgColor = AppColors.error.withValues(alpha: 0.1);
        textColor = AppColors.error;
        trailingIcon = Icons.cancel_rounded;
        break;
      default:
        borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
        bgColor = isDark ? AppColors.darkCard : AppColors.lightCard;
        textColor = isDark ? AppColors.textDark : AppColors.textLight;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.circular(AppRadius.md),
          border: Border.all(color: borderColor, width: state != _OptionState.idle ? 1.5 : 1),
          boxShadow: state == _OptionState.selected ? AppShadows.soft(AppColors.primary) : null,
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Center(
                child: Text(label,
                    style: TextStyle(color: borderColor, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            if (trailingIcon != null)
              Icon(trailingIcon, color: borderColor, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Explanation Card ─────────────────────────────────────────────────────────
class _ExplanationCard extends StatelessWidget {
  final String text;
  const _ExplanationCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: const BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded, color: AppColors.info, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                const Text('Explanation',
                    style: TextStyle(color: AppColors.info, fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                Text(text, style: const TextStyle(fontSize: 14, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Result Screen ────────────────────────────────────────────────────────────
class _ResultScreen extends StatelessWidget {
  final McqAttemptResult result;
  final VoidCallback onRestart;
  final VoidCallback onReview;

  const _ResultScreen({required this.result, required this.onRestart, required this.onReview});

  @override
  Widget build(BuildContext context) {
    final pct = result.percentage;
    final isPassed = result.isPassed;
    final color = pct >= 80 ? AppColors.success : pct >= 60 ? AppColors.warning : AppColors.error;
    final emoji = pct >= 80 ? '🎉' : pct >= 60 ? '👍' : '💪';

    // Subject breakdown
    final subjectMap = <String, List<McqAnswerRecord>>{};
    for (final r in result.answers) {
      final s = r.question.subject ?? 'General';
      subjectMap.putIfAbsent(s, () => []).add(r);
    }

    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Results $emoji',
            subtitle: isPassed ? 'Great job! Keep it up!' : 'Keep practising — you\'ll get there!',
            icon: Icons.emoji_events_rounded,
            colors: isPassed ? AppColors.gradientSuccess : AppColors.gradientWarning,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              child: Column(
                children: [
                  // Score circle
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)]),
                      border: Border.all(color: color.withValues(alpha: 0.4), width: 3),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${result.score}/${result.total}',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color),
                        ),
                        Text(
                          '${pct.round()}%',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary cards
                  Row(
                    children: [
                      Expanded(child: _SummaryCard(label: 'Correct', value: '${result.score}', color: AppColors.success, icon: Icons.check_circle_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: _SummaryCard(label: 'Wrong', value: '${result.total - result.score}', color: AppColors.error, icon: Icons.cancel_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: _SummaryCard(label: 'Accuracy', value: '${pct.round()}%', color: AppColors.primary, icon: Icons.analytics_rounded)),
                    ],
                  ),

                  // Subject breakdown
                  if (subjectMap.length > 1) ...[
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Subject Breakdown', style: Theme.of(context).textTheme.titleSmall),
                    ),
                    const SizedBox(height: 12),
                    ...subjectMap.entries.map((e) {
                      final correct = e.value.where((r) => r.isCorrect).length;
                      final total = e.value.length;
                      final pctS = total > 0 ? correct / total : 0.0;
                      final c = pctS >= 0.8 ? AppColors.success : pctS >= 0.6 ? AppColors.warning : AppColors.error;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.06),
                          borderRadius: const BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: c.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            const Spacer(),
                            Text('$correct/$total', style: TextStyle(color: c, fontWeight: FontWeight.w700)),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 60,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: pctS,
                                  backgroundColor: c.withValues(alpha: 0.15),
                                  valueColor: AlwaysStoppedAnimation(c),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],

                  const SizedBox(height: 28),
                  GradientButton(
                    label: 'Review Answers',
                    onPressed: onReview,
                    colors: AppColors.gradientInfo,
                    icon: Icons.rate_review_rounded,
                  ),
                  const SizedBox(height: 12),
                  GradientButton(
                    label: 'Try Again',
                    onPressed: onRestart,
                    colors: AppColors.gradientPrimary,
                    icon: Icons.refresh_rounded,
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

class _SummaryCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _SummaryCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: const BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── Review Sheet ─────────────────────────────────────────────────────────────
class _ReviewSheet extends StatelessWidget {
  final List<McqAnswerRecord> answers;
  final ScrollController scrollController;

  const _ReviewSheet({required this.answers, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 4,
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.textMuted.withValues(alpha: 0.3),
            borderRadius: const BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('Review Answers', style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: answers.length,
            itemBuilder: (_, i) {
              final r = answers[i];
              final q = r.question;
              final correct = q.correctAnswerIndex;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: r.isCorrect ? AppColors.success.withValues(alpha: 0.06) : AppColors.error.withValues(alpha: 0.06),
                  borderRadius: const BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: r.isCorrect ? AppColors.success.withValues(alpha: 0.25) : AppColors.error.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(r.isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            color: r.isCorrect ? AppColors.success : AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Text('Q${i + 1}',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: r.isCorrect ? AppColors.success : AppColors.error)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(q.question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 8),
                    if (r.selectedIndex != null)
                      Text('Your answer: ${q.options[r.selectedIndex!]}',
                          style: TextStyle(
                              color: r.isCorrect ? AppColors.success : AppColors.error,
                              fontSize: 13, fontWeight: FontWeight.w500)),
                    if (!r.isCorrect) ...[
                      Text('Correct: ${q.options[correct]}',
                          style: const TextStyle(color: AppColors.success, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                    if (q.explanation != null) ...[
                      const SizedBox(height: 8),
                      Text(q.explanation!,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.4)),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
