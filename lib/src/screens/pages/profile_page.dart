import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models.dart';
import '../../services/auth_service.dart';
import '../../services/local_storage.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'backend_settings_page.dart';
import 'notifications_page.dart';
import 'direct_chat_inbox_page.dart';
import 'progress_dashboard_page.dart';
import 'permissions_hub_page.dart';

class ProfilePage extends StatefulWidget {
  final bool isDarkMode;
  final Future<void> Function() onToggleTheme;

  const ProfilePage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AppUserProfile? _profile;
  UserPreferences _prefs = const UserPreferences();
  bool _loading = true;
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
        LocalStorage().getUserPreferences(),
        LocalStorage().getStudyStreak(),
        LocalStorage().getLocalStats(),
      ]);
      if (mounted) {
        final stats = results[3] as Map<String, dynamic>;
        setState(() {
          _profile = results[0] as AppUserProfile?;
          _prefs = results[1] as UserPreferences;
          _streak = results[2] as int;
          _questionsAttempted = (stats['questionsAttempted'] as int?) ?? 0;
          _materialsViewed = (stats['materialsViewed'] as int?) ?? 0;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await AuthService().signOut();
    } catch (e) {
      if (mounted) showAppSnack(context, 'Sign out failed: $e', isError: true);
    }
  }

  void _showEditPreferences() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PreferencesSheet(
        prefs: _prefs,
        onSave: (p) async {
          await LocalStorage().saveUserPreferences(p);
          setState(() => _prefs = p);
          if (mounted) showAppSnack(context, 'Preferences saved!', isSuccess: true);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = _profile?.name.isNotEmpty == true
        ? _profile!.name
        : (user?.displayName ?? 'Student');
    final email = _profile?.email.isNotEmpty == true
        ? _profile!.email
        : (user?.email ?? 'No email');

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _ProfileHeader(name: name, email: email, profile: _profile),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 20),

                        // Stats
                        _StatsSection(
                          streak: _streak,
                          questionsAttempted: _questionsAttempted,
                          materialsViewed: _materialsViewed,
                        ),
                        const SizedBox(height: 20),

                        // Study Preferences
                        SectionHeader(
                          title: 'Study Preferences',
                          actionLabel: 'Edit',
                          onAction: _showEditPreferences,
                        ),
                        const SizedBox(height: 12),
                        _PreferencesCard(prefs: _prefs, onEdit: _showEditPreferences),
                        const SizedBox(height: 20),

                        // Productivity Hub
                        SectionHeader(title: 'Productivity Hub'),
                        const SizedBox(height: 12),
                        _HubActions(
                          onDashboard: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ProgressDashboardPage()),
                          ),
                          onNotifications: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const NotificationsPage()),
                          ),
                          onInbox: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const DirectChatInboxPage()),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // App Settings
                        SectionHeader(title: 'App Settings'),
                        const SizedBox(height: 12),
                        _SettingsSection(
                          isDarkMode: widget.isDarkMode,
                          onToggleTheme: widget.onToggleTheme,
                          onBackendSettings: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const BackendSettingsPage()),
                          ),
                          onPermissions: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PermissionsHubPage()),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Account
                        const SectionHeader(title: 'Account'),
                        const SizedBox(height: 12),
                        _AccountCard(email: email),
                        const SizedBox(height: 24),

                        GradientButton(
                          label: 'Sign Out',
                          onPressed: _signOut,
                          colors: const [AppColors.error, Color(0xFFFF6B9D)],
                          icon: Icons.logout_rounded,
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ─── Profile Header ───────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final String name, email;
  final AppUserProfile? profile;

  const _ProfileHeader({required this.name, required this.email, required this.profile});

  @override
  Widget build(BuildContext context) {
    final initials = profile?.initials ??
        (name.isNotEmpty ? name.trim().split(' ').where((w) => w.isNotEmpty)
            .take(2).map((w) => w[0].toUpperCase()).join() : 'S');

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: AppColors.gradientProfile,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: const BorderRadius.vertical(bottom: const Radius.circular(AppRadius.xl)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 3),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8))
                      ],
                    ),
                    child: Center(
                      child: Text(initials,
                          style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.verified_rounded, color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(name,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(email,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Stats Section ────────────────────────────────────────────────────────────
class _StatsSection extends StatelessWidget {
  final int streak, questionsAttempted, materialsViewed;

  const _StatsSection({
    required this.streak,
    required this.questionsAttempted,
    required this.materialsViewed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: StatCard(label: 'Study Streak', value: '${streak}d', icon: Icons.local_fire_department_rounded, color: const Color(0xFFFF6B35))),
        const SizedBox(width: 12),
        Expanded(child: StatCard(label: 'Questions', value: questionsAttempted > 0 ? '$questionsAttempted' : '0', icon: Icons.quiz_rounded, color: AppColors.primary)),
        const SizedBox(width: 12),
        Expanded(child: StatCard(label: 'Materials', value: materialsViewed > 0 ? '$materialsViewed' : '0', icon: Icons.menu_book_rounded, color: AppColors.info)),
      ],
    );
  }
}

// ─── Preferences Card ─────────────────────────────────────────────────────────
class _PreferencesCard extends StatelessWidget {
  final UserPreferences prefs;
  final VoidCallback onEdit;

  const _PreferencesCard({required this.prefs, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onEdit,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          _PrefRow(icon: Icons.school_rounded, label: 'Class', value: 'Class ${prefs.className}'),
          const Divider(height: 20),
          _PrefRow(icon: Icons.account_balance_rounded, label: 'Board', value: prefs.board),
          const Divider(height: 20),
          _PrefRow(icon: Icons.flag_rounded, label: 'Goal', value: prefs.examGoal),
          const Divider(height: 20),
          _PrefRow(icon: Icons.translate_rounded, label: 'Language', value: prefs.language),
          if (prefs.favoriteSubjects.isNotEmpty) ...[
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.textMuted, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: prefs.favoriteSubjects
                        .map((s) => TagBadge(label: s, color: AppColors.primary, small: true))
                        .toList(),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PrefRow extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _PrefRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 18),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 16),
      ],
    );
  }
}


class _HubActions extends StatelessWidget {
  final VoidCallback onDashboard;
  final VoidCallback onNotifications;
  final VoidCallback onInbox;

  const _HubActions({
    required this.onDashboard,
    required this.onNotifications,
    required this.onInbox,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _HubCard(label: 'Progress', icon: Icons.insights_rounded, color: AppColors.info, onTap: onDashboard)),
        const SizedBox(width: 12),
        Expanded(child: _HubCard(label: 'Updates', icon: Icons.notifications_active_rounded, color: AppColors.secondary, onTap: onNotifications)),
        const SizedBox(width: 12),
        Expanded(child: _HubCard(label: 'Chats', icon: Icons.forum_rounded, color: AppColors.primary, onTap: onInbox)),
      ],
    );
  }
}

class _HubCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HubCard({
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

// ─── Settings Section ─────────────────────────────────────────────────────────
class _SettingsSection extends StatelessWidget {
  final bool isDarkMode;
  final Future<void> Function() onToggleTheme;
  final VoidCallback onBackendSettings;
  final VoidCallback onPermissions;

  const _SettingsSection({
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onBackendSettings,
    required this.onPermissions,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          SwitchListTile(
            value: isDarkMode,
            onChanged: (_) => onToggleTheme(),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.circular(10),
              ),
              child: Icon(isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: AppColors.primary, size: 20),
            ),
            title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(isDarkMode ? 'Switch to light theme' : 'Switch to dark theme',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.circular(10),
              ),
              child: const Icon(Icons.dns_rounded, color: AppColors.success, size: 20),
            ),
            title: const Text('Backend Settings', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Configure server URL', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: onBackendSettings,
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.circular(10),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.warning, size: 20),
            ),
            title: const Text('Permission Hub', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Review app access and privacy controls', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: onPermissions,
          ),
        ],
      ),
    );
  }
}

// ─── Account Card ─────────────────────────────────────────────────────────────
class _AccountCard extends StatelessWidget {
  final String email;

  const _AccountCard({required this.email});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.circular(12),
            ),
            child: const Icon(Icons.email_rounded, color: AppColors.info, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Email', style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(email, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
          ),
          const TagBadge(label: 'Verified', color: AppColors.success, icon: Icons.verified_rounded, small: true),
        ],
      ),
    );
  }
}

// ─── Preferences Bottom Sheet ─────────────────────────────────────────────────
class _PreferencesSheet extends StatefulWidget {
  final UserPreferences prefs;
  final Future<void> Function(UserPreferences) onSave;

  const _PreferencesSheet({required this.prefs, required this.onSave});

  @override
  State<_PreferencesSheet> createState() => _PreferencesSheetState();
}

class _PreferencesSheetState extends State<_PreferencesSheet> {
  late String _className, _board, _goal, _language;
  late Set<String> _subjects;
  bool _saving = false;

  static const _classes = ['6','7','8','9','10','11','12'];
  static const _boards = ['CBSE','ICSE','State Board','IB'];
  static const _goals = ['Board Exam','JEE','NEET','UPSC','General Study'];
  static const _languages = ['English','Hindi','Tamil','Telugu','Kannada','Marathi'];
  static const _subjectList = ['Mathematics','Physics','Chemistry','Biology','English','History','Geography','CS'];

  @override
  void initState() {
    super.initState();
    _className = widget.prefs.className;
    _board = widget.prefs.board;
    _goal = widget.prefs.examGoal;
    _language = widget.prefs.language;
    _subjects = widget.prefs.favoriteSubjects.toSet();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await widget.onSave(UserPreferences(
      className: _className,
      board: _board,
      examGoal: _goal,
      language: _language,
      favoriteSubjects: _subjects.toList(),
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, ctrl) => Column(
          children: [
            Container(
              width: 36, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.textMuted.withValues(alpha: 0.3),
                borderRadius: const BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text('Study Preferences', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  GradientButton(
                    label: 'Save',
                    onPressed: _save,
                    loading: _saving,
                    colors: AppColors.gradientPrimary,
                    width: 90,
                    height: 40,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                controller: ctrl,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SheetLabel('Class'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: _classes.map((c) => _Chip(
                        label: 'Class $c',
                        selected: _className == c,
                        onTap: () => setState(() => _className = c),
                      )).toList(),
                    ),
                    const SizedBox(height: 20),
                    const _SheetLabel('Board'),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8,
                        children: _boards.map((b) => _Chip(
                          label: b, selected: _board == b,
                          onTap: () => setState(() => _board = b),
                        )).toList()),
                    const SizedBox(height: 20),
                    const _SheetLabel('Exam Goal'),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8,
                        children: _goals.map((g) => _Chip(
                          label: g, selected: _goal == g,
                          onTap: () => setState(() => _goal = g),
                        )).toList()),
                    const SizedBox(height: 20),
                    const _SheetLabel('Language'),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8,
                        children: _languages.map((l) => _Chip(
                          label: l, selected: _language == l,
                          onTap: () => setState(() => _language = l),
                        )).toList()),
                    const SizedBox(height: 20),
                    const _SheetLabel('Favourite Subjects'),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8,
                        children: _subjectList.map((s) => _Chip(
                          label: s, selected: _subjects.contains(s),
                          onTap: () => setState(() => _subjects.contains(s) ? _subjects.remove(s) : _subjects.add(s)),
                        )).toList()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  final String text;
  const _SheetLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.textMuted));
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: AppColors.gradientPrimary) : null,
          color: selected ? null : (isDark ? AppColors.darkCardAlt : AppColors.lightCardAlt),
          borderRadius: const BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? Colors.transparent : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : (isDark ? AppColors.textDark : AppColors.textLight),
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
