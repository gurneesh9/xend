import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/contact.dart';
import '../../services/rust_service.dart';
import '../../theme/colors.dart';
import '../../widgets/contact_avatar.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Contact> _contacts = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = RustService.listContacts();
    if (mounted) {
      setState(() {
        _contacts = raw.map(RustService.apiContactToModel).toList();
        _loading = false;
      });
    }
    // Refresh presence in background.
    RustService.checkPresence().then((updated) {
      if (!mounted) return;
      setState(() {
        _contacts = updated.map(RustService.apiContactToModel).toList();
      });
    });
  }

  List<Contact> get _filtered {
    if (_search.isEmpty) return _contacts;
    final q = _search.toLowerCase();
    return _contacts.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final online = _filtered.where((c) => c.isOnline).toList();
    final offline = _filtered.where((c) => !c.isOnline).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  const Text(
                    'Contacts',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await context.push('/contact/add');
                      _load();
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.cardBorder),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search',
                    hintStyle:
                        TextStyle(color: AppColors.textSecondary, fontSize: 15),
                    prefixIcon: Icon(Icons.search,
                        color: AppColors.textSecondary, size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : _contacts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.group_outlined,
                                  size: 48, color: AppColors.textTertiary),
                              const SizedBox(height: 12),
                              const Text('No contacts yet.',
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 15)),
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: () async {
                                  await context.push('/contact/add');
                                  _load();
                                },
                                child: const Text('Add a contact'),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView(
                            children: [
                              if (online.isNotEmpty) ...[
                                _sectionHeader('Online'),
                                ...online.map((c) => ContactListTile(
                                      contact: c,
                                      onTap: () async {
                                        await context.push('/contact/${c.id}');
                                        _load();
                                      },
                                    )),
                              ],
                              if (offline.isNotEmpty) ...[
                                _sectionHeader('Offline'),
                                ...offline.map((c) => ContactListTile(
                                      contact: c,
                                      onTap: () async {
                                        await context.push('/contact/${c.id}');
                                        _load();
                                      },
                                    )),
                              ],
                            ],
                          ),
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
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
