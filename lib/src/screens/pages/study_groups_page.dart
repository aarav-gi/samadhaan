import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models.dart';
import '../../services/materials_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class StudyGroupsPage extends StatefulWidget {
  const StudyGroupsPage({super.key});

  @override
  State<StudyGroupsPage> createState() => _StudyGroupsPageState();
}

class _StudyGroupsPageState extends State<StudyGroupsPage> {
  final _service = GroupsService();
  bool _loading = true;
  String? _error;
  List<StudyGroup> _groups = const [];
  final Set<String> _joiningIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groups = await _service.fetchGroups();
      if (mounted) setState(() => _groups = groups);
    } catch (e) {
      // Use local fallback data when backend not available
      if (mounted) {
        setState(() {
          _groups = _fallbackGroups;
          _error = null; // Don't show error if we have fallback
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _joinGroup(StudyGroup group) async {
    if (_joiningIds.contains(group.id)) return;
    setState(() => _joiningIds.add(group.id));
    try {
      await _service.joinGroup(group.id);
      if (!mounted) return;
      showAppSnack(context, 'Joined ${group.name}!', isSuccess: true);
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, 'Could not join group. Backend may be offline.', isError: true);
    } finally {
      if (mounted) setState(() => _joiningIds.remove(group.id));
    }
  }

  void _showCreateGroupDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CreateGroupSheet(),
    );
  }

  static final List<StudyGroup> _fallbackGroups = [
    const StudyGroup(
      id: '1',
      name: 'Physics Enthusiasts',
      description: 'Discussing advanced mechanics, optics and modern physics.',
      subject: 'Physics',
      memberCount: 128,
      lastMessage: 'Does anyone have notes on Quantum Mechanics?',
    ),
    const StudyGroup(
      id: '2',
      name: 'Mathematics Club',
      description: 'Solving calculus, algebra and geometry problems together.',
      subject: 'Math',
      memberCount: 256,
      lastMessage: 'The solution to the last problem is x = 42.',
    ),
    const StudyGroup(
      id: '3',
      name: 'Computer Science Hub',
      description: 'Algorithms, data structures, AI and Flutter development.',
      subject: 'CS',
      memberCount: 512,
      lastMessage: 'Check out this new Flutter tutorial!',
    ),
    const StudyGroup(
      id: '4',
      name: 'Biology & Life Sciences',
      description: 'Cell biology, genetics, ecology and human anatomy.',
      subject: 'Biology',
      memberCount: 89,
      lastMessage: 'Share your notes on cell division.',
    ),
    const StudyGroup(
      id: '5',
      name: 'Chemistry Reactions',
      description: 'Organic, inorganic, and physical chemistry discussions.',
      subject: 'Chemistry',
      memberCount: 143,
      lastMessage: 'What is the hybridization of SF6?',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Study Groups',
            subtitle: 'Collaborate with fellow students',
            icon: Icons.groups_rounded,
            colors: AppColors.gradientGroups,
            trailing: IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateGroupDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create Group',
            style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return _GroupShimmer();

    if (_error != null) {
      return ErrorState(message: _error!, onRetry: _load);
    }

    if (_groups.isEmpty) {
      return const EmptyState(
        icon: Icons.groups_outlined,
        title: 'No Groups Yet',
        message: 'Be the first to create a study group!',
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: _groups.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _GroupCard(
            group: _groups[i],
            isJoining: _joiningIds.contains(_groups[i].id),
            onJoin: () => _joinGroup(_groups[i]),
          ),
        ),
      ),
    );
  }
}

// ── Group Card ────────────────────────────────────────────────────────────────
class _GroupCard extends StatelessWidget {
  final StudyGroup group;
  final bool isJoining;
  final VoidCallback onJoin;

  const _GroupCard({
    required this.group,
    required this.isJoining,
    required this.onJoin,
  });

  Color get _subjectColor {
    switch (group.subject.toLowerCase()) {
      case 'physics':
        return AppColors.info;
      case 'math':
      case 'mathematics':
        return AppColors.primary;
      case 'cs':
      case 'computer science':
        return AppColors.success;
      case 'chemistry':
        return const Color(0xFFFF6B35);
      case 'biology':
        return const Color(0xFF10B981);
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      onTap: () => HapticFeedback.lightImpact(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _subjectColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    group.name[0].toUpperCase(),
                    style: TextStyle(
                      color: _subjectColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        TagBadge(label: group.subject, color: _subjectColor),
                        const SizedBox(width: 8),
                        const Icon(Icons.people_rounded,
                            size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 3),
                        Text(
                          '${group.memberCount}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Join Button
              if (!group.isJoined)
                _JoinButton(isJoining: isJoining, onJoin: onJoin),
            ],
          ),

          if (group.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              group.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          if (group.lastMessage.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBg : AppColors.lightBg,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded,
                      size: 13, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      group.lastMessage,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _JoinButton extends StatelessWidget {
  final bool isJoining;
  final VoidCallback onJoin;
  const _JoinButton({required this.isJoining, required this.onJoin});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isJoining ? null : onJoin,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: isJoining
              ? null
              : const LinearGradient(colors: AppColors.gradientPrimary),
          color: isJoining ? AppColors.textMuted.withValues(alpha: 0.2) : null,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: isJoining
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : const Text(
                'Join',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

// ── Shimmer ───────────────────────────────────────────────────────────────────
class _GroupShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              ShimmerBox(
                  width: 48,
                  height: 48,
                  borderRadius: BorderRadius.circular(14)),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: double.infinity, height: 16),
                    SizedBox(height: 8),
                    ShimmerBox(width: 120, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Create Group Sheet ────────────────────────────────────────────────────────
class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet();

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _subject = 'General';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Create Study Group',
                    style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Group Name',
                prefixIcon: Icon(Icons.groups_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.description_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _subject,
              items: ['General', 'Math', 'Physics', 'Chemistry', 'Biology', 'CS', 'English']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _subject = v ?? _subject),
              decoration: const InputDecoration(
                labelText: 'Subject',
                prefixIcon: Icon(Icons.school_rounded),
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: 'Create Group',
              onPressed: () {
                Navigator.pop(context);
                showAppSnack(
                  context,
                  'Group creation requires backend connection.',
                );
              },
              colors: AppColors.gradientGroups,
              icon: Icons.add_rounded,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
