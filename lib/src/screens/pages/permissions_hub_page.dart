import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/local_storage.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class PermissionsHubPage extends StatefulWidget {
  const PermissionsHubPage({super.key});

  @override
  State<PermissionsHubPage> createState() => _PermissionsHubPageState();
}

class _PermissionsHubPageState extends State<PermissionsHubPage> {
  final _storage = LocalStorage();
  AppPermissionStatus _status = const AppPermissionStatus();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final value = await _storage.getPermissionStatus();
    if (!mounted) return;
    setState(() {
      _status = value;
      _loading = false;
    });
  }

  Future<void> _update(AppPermissionStatus value) async {
    await _storage.savePermissionStatus(value);
    if (!mounted) return;
    setState(() => _status = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Permission Hub',
            subtitle: 'Transparent controls for notifications, contacts, camera, and mic',
            icon: Icons.admin_panel_settings_rounded,
            colors: AppColors.gradientWarning,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            SectionHeader(title: 'Why this exists'),
                            const SizedBox(height: 12),
                            const Text('This screen keeps permission requests explicit and student-friendly. The current build stores your choices locally so the UI flow is complete before native permission wiring is connected.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _PermissionTile(
                        title: 'Notifications',
                        subtitle: 'Daily reminders, badge counts, and study prompts',
                        value: _status.notifications,
                        onChanged: (v) => _update(_status.copyWith(notifications: v)),
                        icon: Icons.notifications_active_rounded,
                      ),
                      const SizedBox(height: 12),
                      _PermissionTile(
                        title: 'Contacts',
                        subtitle: 'Friend suggestions and faster direct chat setup',
                        value: _status.contacts,
                        onChanged: (v) => _update(_status.copyWith(contacts: v)),
                        icon: Icons.contacts_rounded,
                      ),
                      const SizedBox(height: 12),
                      _PermissionTile(
                        title: 'Microphone',
                        subtitle: 'Voice notes and doubt input',
                        value: _status.microphone,
                        onChanged: (v) => _update(_status.copyWith(microphone: v)),
                        icon: Icons.mic_rounded,
                      ),
                      const SizedBox(height: 12),
                      _PermissionTile(
                        title: 'Camera',
                        subtitle: 'Scan questions and share images in chat',
                        value: _status.camera,
                        onChanged: (v) => _update(_status.copyWith(camera: v)),
                        icon: Icons.camera_alt_rounded,
                      ),
                      const SizedBox(height: 12),
                      _PermissionTile(
                        title: 'Media & Files',
                        subtitle: 'Upload screenshots, PDFs, and study assets',
                        value: _status.media,
                        onChanged: (v) => _update(_status.copyWith(media: v)),
                        icon: Icons.photo_library_rounded,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData icon;

  const _PermissionTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
