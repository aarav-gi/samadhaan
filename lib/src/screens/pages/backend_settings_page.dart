import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../../config/api_config.dart';
import '../../config/app_environment.dart';
import '../../services/network_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class BackendSettingsPage extends StatefulWidget {
  const BackendSettingsPage({super.key});

  @override
  State<BackendSettingsPage> createState() => _BackendSettingsPageState();
}

class _BackendSettingsPageState extends State<BackendSettingsPage> {
  final _ctrl = TextEditingController();
  final _network = NetworkService();
  final _formKey = GlobalKey<FormState>();

  bool _loading = true;
  bool _testing = false;
  _PingStatus? _pingStatus;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final url = await ApiConfig.getBaseUrl();
    _ctrl.text = url;
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!AppEnvironment.allowRuntimeBackendOverride) {
      if (!mounted) return;
      showAppSnack(context, 'Backend override is disabled in production.', isError: true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    await ApiConfig.setBaseUrl(_ctrl.text.trim());
    if (!mounted) return;
    showAppSnack(context, 'Backend URL saved!', isSuccess: true);
    setState(() => _pingStatus = null);
  }

  Future<void> _reset() async {
    if (!AppEnvironment.allowRuntimeBackendOverride) {
      if (!mounted) return;
      showAppSnack(context, 'Backend override is disabled in production.', isError: true);
      return;
    }
    await ApiConfig.resetBaseUrl();
    await _load();
    if (!mounted) return;
    setState(() => _pingStatus = null);
    showAppSnack(context, 'Reset to default URL');
  }

  Future<void> _test() async {
    if (!AppEnvironment.allowRuntimeBackendOverride) {
      if (!mounted) return;
      showAppSnack(context, 'Production uses the compile-time backend only.', isError: true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    await ApiConfig.setBaseUrl(_ctrl.text.trim());
    setState(() {
      _testing = true;
      _pingStatus = null;
    });
    final ok = await _network.pingBackend();
    if (!mounted) return;
    setState(() {
      _testing = false;
      _pingStatus = ok ? _PingStatus.success : _PingStatus.failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backend Settings'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _UrlCard(
                  ctrl: _ctrl,
                  formKey: _formKey,
                  testing: _testing,
                  pingStatus: _pingStatus,
                  onSave: _save,
                  onTest: _test,
                  onReset: _reset,
                ),
                if (!AppEnvironment.allowRuntimeBackendOverride) ...[
                  const SizedBox(height: 16),
                  AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lock_rounded, color: AppColors.warning),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Production backend locked', style: Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 6),
                              const Text(
                                'Production flavor reads the backend URL from compile-time configuration. Runtime override is intentionally disabled for security.',
                                style: TextStyle(color: AppColors.textMuted, height: 1.45),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                _TipsCard(),
                const SizedBox(height: 20),
                _CommonUrlsCard(onSelect: (url) {
                  _ctrl.text = url;
                  setState(() {});
                }),
              ],
            ),
    );
  }
}

enum _PingStatus { success, failed }

// ── URL Card ──────────────────────────────────────────────────────────────────
class _UrlCard extends StatelessWidget {
  final TextEditingController ctrl;
  final GlobalKey<FormState> formKey;
  final bool testing;
  final _PingStatus? pingStatus;
  final VoidCallback onSave;
  final VoidCallback onTest;
  final VoidCallback onReset;

  const _UrlCard({
    required this.ctrl,
    required this.formKey,
    required this.testing,
    required this.pingStatus,
    required this.onSave,
    required this.onTest,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.info.withSafeOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.link_rounded,
                    color: AppColors.info, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'API Base URL',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),

          Form(
            key: formKey,
            child: TextFormField(
              controller: ctrl,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'Backend URL',
                hintText: 'http://192.168.1.5:8080',
                prefixIcon: const Icon(Icons.language_rounded),
                suffixIcon: IconButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: ctrl.text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('URL copied')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'URL cannot be empty';
                try {
                  final normalized = Uri.parse(v.trim());
                  if (!normalized.hasScheme || normalized.host.isEmpty) {
                    return 'Please enter a valid URL';
                  }
                } catch (_) {
                  return 'Please enter a valid URL';
                }
                return null;
              },
              readOnly: !AppEnvironment.allowRuntimeBackendOverride,
            ),
          ),

          // Ping Status
          if (pingStatus != null) ...[
            const SizedBox(height: 14),
            _PingStatusBadge(status: pingStatus!),
          ],

          const SizedBox(height: 16),

          // Buttons
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  label: 'Save',
                  onPressed: onSave,
                  colors: AppColors.gradientPrimary,
                  icon: Icons.save_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: testing ? null : onTest,
                  icon: testing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_find_rounded, size: 18),
                  label: Text(testing ? 'Testing...' : 'Test Connection'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PingStatusBadge extends StatelessWidget {
  final _PingStatus status;
  const _PingStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isOk = status == _PingStatus.success;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isOk ? AppColors.success : AppColors.error).withSafeOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: (isOk ? AppColors.success : AppColors.error).withSafeOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isOk ? Icons.check_circle_rounded : Icons.error_rounded,
            color: isOk ? AppColors.success : AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isOk
                  ? 'Backend is reachable! Auth and AI routes should work.'
                  : 'Cannot reach backend. Check IP, port, Wi-Fi and server status.',
              style: TextStyle(
                color: isOk ? AppColors.success : AppColors.error,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tips Card ─────────────────────────────────────────────────────────────────
class _TipsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const tips = [
      _Tip(
        icon: Icons.phone_android_rounded,
        label: 'Same device (Termux)',
        value: 'http://127.0.0.1:8080',
        color: AppColors.success,
      ),
      _Tip(
        icon: Icons.laptop_rounded,
        label: 'Android Emulator',
        value: 'http://10.0.2.2:8080',
        color: AppColors.info,
      ),
      _Tip(
        icon: Icons.wifi_rounded,
        label: 'Same Wi-Fi Network',
        value: 'http://192.168.x.x:8080',
        color: AppColors.warning,
      ),
      _Tip(
        icon: Icons.cloud_rounded,
        label: 'Cloud / VPS Server',
        value: 'https://your-domain.com',
        color: AppColors.primary,
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.warning.withSafeOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.lightbulb_rounded,
                    color: AppColors.warning, size: 20),
              ),
              const SizedBox(width: 12),
              Text('URL Guide',
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 16),
          ...tips.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Icon(t.icon, color: t.color, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.label,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted)),
                          Text(t.value,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _Tip {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _Tip(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});
}

// ── Common URLs Card ──────────────────────────────────────────────────────────
class _CommonUrlsCard extends StatelessWidget {
  final ValueChanged<String> onSelect;

  const _CommonUrlsCard({required this.onSelect});

  static const _urls = [
    'http://10.0.2.2:8080',
    'http://127.0.0.1:8080',
    'http://localhost:8080',
    'http://192.168.1.5:8080',
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Select', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _urls
                .map((url) => GestureDetector(
                      onTap: () => onSelect(url),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withSafeOpacity(0.08),
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: AppColors.primary.withSafeOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          url,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}