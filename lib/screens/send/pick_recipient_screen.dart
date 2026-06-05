import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/contact.dart';
import '../../services/rust_service.dart';
import '../../theme/colors.dart';
import '../../widgets/contact_avatar.dart';

class PickRecipientScreen extends StatefulWidget {
  const PickRecipientScreen({super.key});

  @override
  State<PickRecipientScreen> createState() => _PickRecipientScreenState();
}

class _PickRecipientScreenState extends State<PickRecipientScreen> {
  List<Contact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final raw = RustService.listContacts();
    setState(() {
      _contacts = raw.map(RustService.apiContactToModel).toList();
      _loading = false;
    });
  }

  Future<void> _sendToContact(Contact c) async {
    if (!RustService.isAvailable) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Native library not available — transfers require the desktop app.')),
      );
      return;
    }
    try {
      final (handle, fingerprint) = await RustService.connectToContact(c.id);
      if (!mounted) return;
      context.pushReplacement('/transfer/active', extra: {
        'peer': fingerprint,
        'file': '',
        'size': 0,
        'relay': RustService.sessionType(handle) == 'relay',
        'receive': false,
        'handle': handle.toString(),
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = _contacts.where((c) => c.isOnline).toList();
    final offline = _contacts.where((c) => !c.isOnline).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => context.pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Send to',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w400),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                  : ListView(
                      children: [
                        if (_contacts.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                            child: Center(
                              child: Text(
                                'No contacts yet.\nAdd contacts to send directly.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                              ),
                            ),
                          )
                        else ...[
                          if (online.isNotEmpty) ...[
                            _sectionHeader('Online'),
                            ...online.map((c) => ContactListTile(
                                  contact: c,
                                  onTap: () => _sendToContact(c),
                                )),
                          ],
                          if (offline.isNotEmpty) ...[
                            _sectionHeader('Offline'),
                            ...offline.map((c) => ContactListTile(
                                  contact: c,
                                  onTap: () => _sendToContact(c),
                                )),
                          ],
                        ],
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: const Text(
                            'or share a code',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: OutlinedButton.icon(
                            onPressed: () => context.push('/send/code', extra: ''),
                            icon: const Icon(Icons.qr_code_outlined, color: AppColors.textPrimary),
                            label: const Text(
                              'Generate a share code',
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              side: const BorderSide(color: AppColors.cardBorder),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
      ),
    );
  }
}
