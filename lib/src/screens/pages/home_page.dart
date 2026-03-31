import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/auth_service.dart';
import '../../services/local_storage.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'notifications_page.dart';
import 'direct_chat_inbox_page.dart';
import 'progress_dashboard_page.dart';
import 'study_groups_page.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  AppUserProfile? _profile;
  bool _loadingProfile = true;
  int _streak = 0;
  int _questionsAttempted = 0;
  int _materialsViewed = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        AuthService().fetchMe(),
        LocalStorage().getStudyStreak(),
        LocalStorage().getLocalStats(),
        LocalStorage().setLastStudyDate(),
      ]);
      if (mounted) {
        final stats = results[2] as Map<String, dynamic>;
        setState(() {
          _profile = results[0] as AppUserProfile?;
          _streak = results[1] as int;
          _questionsAttempted = (stats['questionsAttempted'] as int?) ?? 0;
          _materialsViewed = (stats['materialsViewed'] as int?) ?? 0;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _displayName {
    final fb = FirebaseAuth.instance.currentUser;
    final name = _profile?.name.isNotEmpty == true
        ? _profile!.name
        : (fb?.displayName ?? 'Student');
    return name.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _HeroHeader(
                greeting: _greeting,
                name: _loadingProfile ? '...' : _displayName,
                profile: _profile,
                streak: _streak,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 24),

                  // Stats Row
                  _StatsRow(
                    streak: _streak,
                    questionsAttempted: _questionsAttempted,
                    materialsViewed: _materialsViewed,
                  ),
                  const SizedBox(height: 18),

                  _ActionStrip(
                    onOpenNotifications: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationsPage()),
                    ),
                    onOpenChats: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DirectChatInboxPage()),
                    ),
                    onOpenDashboard: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProgressDashboardPage()),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Quick Access
                  SectionHeader(title: 'Quick Access'),
                  const SizedBox(height: 16),
                  _QuickAccessGrid(onNavigate: widget.onNavigate),
                  const SizedBox(height: 28),

                  // AI Banner
                  _AiBanner(onNavigate: widget.onNavigate),
                  const SizedBox(height: 28),

                  // Explore Features
                  SectionHeader(title: 'Explore Features'),
                  const SizedBox(height: 16),
                  _FeatureList(onNavigate: widget.onNavigate),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hero Header ──────────────────────────────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  final String greeting;
  final String name;
  final AppUserProfile? profile;
  final int streak;

  const _HeroHeader({
    required this.greeting,
    required this.name,
    required this.profile,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.gradientHome,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: const Radius.circular(AppRadius.xl)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$greeting,',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        if (profile?.className != null) ...[
                          const SizedBox(height: 6),
                          TagBadge(
                            label: 'Class ${profile!.className}',
                            color: Colors.white,
                          ),
                        ],
                      ],
                    ),
                  ),
                  _AvatarBadge(profile: profile),
                ],
              ),
              if (streak > 0) ...[
                const SizedBox(height: 20),
                _StreakBanner(streak: streak),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  final AppUserProfile? profile;
  const _AvatarBadge({required this.profile});

  @override
  Widget build(BuildContext context) {
    final initials = profile?.initials ?? 'S';
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  final int streak;
  const _StreakBanner({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: const BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.circular(10),
            ),
            child: const Icon(Icons.local_fire_department_rounded,
                color: Colors.orange, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$streak day study streak! 🎉',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const Text(
                  'Keep it going — study something today',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats Row ────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int streak;
  final int questionsAttempted;
  final int materialsViewed;

  const _StatsRow({
    required this.streak,
    required this.questionsAttempted,
    required this.materialsViewed,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (label: 'Streak', value: '${streak}d', icon: Icons.local_fire_department_rounded, color: const Color(0xFFFF6B35)),
      (label: 'Studied', value: materialsViewed > 0 ? '$materialsViewed' : '—', icon: Icons.menu_book_rounded, color: AppColors.info),
      (label: 'Questions', value: questionsAttempted > 0 ? '$questionsAttempted' : '—', icon: Icons.quiz_rounded, color: AppColors.primary),
    ];

    return Row(
      children: items.map((s) {
        final isLast = s == items.last;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: isLast ? 0 : 12),
            child: StatCard(
              label: s.label,
              value: s.value,
              icon: s.icon,
              color: s.color,
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Quick Access Grid ────────────────────────────────────────────────────────
class _QuickAccessGrid extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _QuickAccessGrid({required this.onNavigate});

  static const _items = [
    _QuickItem(label: 'Study Materials', icon: Icons.menu_book_rounded,
        colors: [Color(0xFF1CB5E0), Color(0xFF4776E6)], navIndex: 1),
    _QuickItem(label: 'AI Tutor', icon: Icons.auto_awesome_rounded,
        colors: [Color(0xFF11998E), Color(0xFF38EF7D)], navIndex: 2),
    _QuickItem(label: 'MCQ Practice', icon: Icons.quiz_rounded,
        colors: [Color(0xFF6C47FF), Color(0xFFFF4D8F)], navIndex: 3),
    _QuickItem(label: 'My Profile', icon: Icons.person_rounded,
        colors: [Color(0xFFFC466B), Color(0xFF3F5EFB)], navIndex: 4),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.1,
      ),
      itemCount: _items.length,
      itemBuilder: (_, i) => _QuickCard(
        item: _items[i],
        onTap: () => onNavigate(_items[i].navIndex),
      ),
    );
  }
}

class _QuickItem {
  final String label;
  final IconData icon;
  final List<Color> colors;
  final int navIndex;
  const _QuickItem({required this.label, required this.icon, required this.colors, required this.navIndex});
}

class _QuickCard extends StatelessWidget {
  final _QuickItem item;
  final VoidCallback onTap;
  const _QuickCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: item.colors,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      hasBorder: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: Colors.white, size: 22),
          ),
          const Spacer(),
          Text(
            item.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'Open',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white.withValues(alpha: 0.7), size: 12),
            ],
          ),
        ],
      ),
    );
  }
}


class _ActionStrip extends StatelessWidget {
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenChats;
  final VoidCallback onOpenDashboard;

  const _ActionStrip({
    required this.onOpenNotifications,
    required this.onOpenChats,
    required this.onOpenDashboard,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MiniActionCard(
            label: 'Inbox',
            icon: Icons.forum_rounded,
            color: AppColors.primary,
            onTap: onOpenChats,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MiniActionCard(
            label: 'Updates',
            icon: Icons.notifications_active_rounded,
            color: AppColors.secondary,
            onTap: onOpenNotifications,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MiniActionCard(
            label: 'Progress',
            icon: Icons.insights_rounded,
            color: AppColors.info,
            onTap: onOpenDashboard,
          ),
        ),
      ],
    );
  }
}

class _MiniActionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MiniActionCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ─── AI Banner ────────────────────────────────────────────────────────────────
class _AiBanner extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _AiBanner({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: const [Color(0xFF1A0A4A), Color(0xFF2D1B69)],
      onTap: () => onNavigate(2),
      hasBorder: false,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TagBadge(label: 'AI Powered', color: AppColors.accent),
                const SizedBox(height: 12),
                const Text(
                  'Ask your AI tutor\nanything, anytime',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                    borderRadius: const BorderRadius.circular(AppRadius.pill),
                    boxShadow: AppShadows.glow(AppColors.primary),
                  ),
                  child: const Text(
                    'Start Chat →',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.3), width: 2),
            ),
            child: const Icon(Icons.psychology_rounded,
                color: AppColors.primaryLight, size: 42),
          ),
        ],
      ),
    );
  }
}

// ─── Feature List ─────────────────────────────────────────────────────────────
class _FeatureList extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _FeatureList({required this.onNavigate});

  static const _features = [
    _FeatureItem('Study Materials', 'Notes, PDFs, and resources', Icons.library_books_rounded, AppColors.info, 1),
    _FeatureItem('MCQ Practice', 'Daily quiz to test your knowledge', Icons.quiz_rounded, AppColors.primary, 3),
    _FeatureItem('AI Chat Tutor', 'Get instant answers to any question', Icons.smart_toy_rounded, AppColors.success, 2),
    _FeatureItem('Study Groups', 'Discover peers and collaborative study spaces', Icons.groups_rounded, AppColors.secondary, -1),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _features.map((f) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppCard(
          onTap: () {
            if (f.navIndex == -1) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyGroupsPage()));
              return;
            }
            onNavigate(f.navIndex);
          },
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: f.color.withValues(alpha: 0.12),
                  borderRadius: const BorderRadius.circular(14),
                ),
                child: Icon(f.icon, color: f.color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.title,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(f.subtitle,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      )).toList(),
    );
  }
}

class _FeatureItem {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final int navIndex;
  const _FeatureItem(this.title, this.subtitle, this.icon, this.color, this.navIndex);
}
