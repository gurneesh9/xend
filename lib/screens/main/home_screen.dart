import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/contact.dart';
import '../../services/rust_service.dart';
import '../../theme/colors.dart';
import '../../widgets/contact_avatar.dart';
import '../../widgets/xend_logo.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Contact> _contacts = [];
  String _initial = 'M';
  bool _pickingFile = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final identity = RustService.getIdentity();
    final raw = RustService.listContacts();
    setState(() {
      _contacts = raw.map(RustService.apiContactToModel).toList();
      _initial = identity?.displayName.isNotEmpty == true
          ? identity!.displayName[0].toUpperCase()
          : 'M';
    });
    // Presence in background.
    RustService.checkPresence().then((updated) {
      if (!mounted) return;
      setState(() {
        _contacts = updated.map(RustService.apiContactToModel).toList();
      });
    });
  }

  Future<void> _onSend() async {
    setState(() => _pickingFile = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: false,
      );
      if (!mounted) return;
      final picked = result?.files.firstOrNull;
      if (picked == null) return;

      // On iOS, file paths from the picker may be in security-scoped or ephemeral
      // locations. Copy to the app's temp dir so Rust can read it reliably.
      String? path = picked.path;
      if (path != null) {
        final tmpDir = await getTemporaryDirectory();
        final dest = File('${tmpDir.path}/${picked.name}');
        final src = File(path);
        if (await src.exists()) {
          await src.copy(dest.path);
          path = dest.path;
        }
      }

      if (!mounted) return;
      if (path == null) return;
      context.push('/send/code', extra: {'filePath': path, 'code': ''});
    } finally {
      if (mounted) setState(() => _pickingFile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _ActionCard(
                      icon: Icons.arrow_upward_rounded,
                      title: 'Send a file',
                      subtitle: 'Pick any file and share it securely',
                      loading: _pickingFile,
                      onTap: _pickingFile ? null : _onSend,
                    ),
                    const SizedBox(height: 12),
                    _ActionCard(
                      icon: Icons.arrow_downward_rounded,
                      title: 'Receive a file',
                      subtitle: 'Enter the code from the sender',
                      onTap: () => context.push('/receive'),
                    ),
                    if (_contacts.isNotEmpty) ...[
                      const SizedBox(height: 36),
                      Row(
                        children: [
                          const Text(
                            'People',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => context.push('/contacts'),
                            child: const Text(
                              'See all',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildContactsRow(),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          const XendLogo(size: 26),
          const Spacer(),
          GestureDetector(
            onTap: () => context.push('/settings/identity'),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  _initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsRow() {
    return SizedBox(
      height: 76,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._contacts.map(
            (c) => GestureDetector(
              onTap: () => context.push('/contact/${c.id}'),
              child: Padding(
                padding: const EdgeInsets.only(right: 20),
                child: ContactAvatar(contact: c, size: 44, showName: true),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/contact/add'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Icon(Icons.add, size: 20, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                const Text('Add',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool loading;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: onTap == null ? 0.5 : 1.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border.all(color: AppColors.cardBorder),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7D0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.primaryDark,
                        ),
                      )
                    : Icon(icon, size: 26, color: AppColors.primaryDark),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
