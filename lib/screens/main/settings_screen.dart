import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/preferences_service.dart';
import '../../theme/colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    setState(() {}); // refresh relay label when returning from sub-screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            const SizedBox(height: 16),
            const Text(
              'Settings',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 24),
            _SectionLabel('Identity'),
            const SizedBox(height: 8),
            _SettingsTile(
              title: 'My Fingerprint',
              onTap: () => context.push('/settings/identity'),
            ),
            const SizedBox(height: 24),
            _SectionLabel('Connection'),
            const SizedBox(height: 8),
            _SettingsTile(
              title: 'Connection mode',
              subtitle: PreferencesService.relayMode.label,
              onTap: () async {
                await context.push('/settings/relay');
                if (mounted) setState(() {});
              },
            ),
            const SizedBox(height: 24),
            _SectionLabel('Privacy'),
            const SizedBox(height: 8),
            _SettingsTile(
              title: 'Keep transfer history',
              subtitle: 'Off by default — privacy first',
              onTap: null,
            ),
            _SettingsTile(
              title: 'Clear all history',
              titleColor: AppColors.orange,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Clear all history?'),
                    content: const Text('This cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Clear', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            _SectionLabel('About'),
            const SizedBox(height: 8),
            _SettingsTile(title: 'Version', subtitle: '0.1', onTap: null),
            _SettingsTile(title: 'Open source engine', onTap: () {}),
            _SettingsTile(title: 'How it works', onTap: () {}),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback? onTap;

  const _SettingsTile({required this.title, this.subtitle, this.titleColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.cardBorder),
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
        ),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      color: titleColor ?? AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
