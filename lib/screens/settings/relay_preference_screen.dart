import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/preferences_service.dart';
import '../../theme/colors.dart';

class RelayPreferenceScreen extends StatefulWidget {
  const RelayPreferenceScreen({super.key});

  @override
  State<RelayPreferenceScreen> createState() => _RelayPreferenceScreenState();
}

class _RelayPreferenceScreenState extends State<RelayPreferenceScreen> {
  late RelayMode _selected;

  @override
  void initState() {
    super.initState();
    _selected = PreferencesService.relayMode;
  }

  Future<void> _select(RelayMode mode) async {
    setState(() => _selected = mode);
    await PreferencesService.setRelayMode(mode);
  }

  @override
  Widget build(BuildContext context) {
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
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.textSecondary, size: 20),
                    onPressed: () => context.pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Connection mode',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 16, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 24),
                  const Text(
                    'Choose how Xend connects peers. DHT is peer-to-peer (faster, private). The relay is a fallback server — files stay end-to-end encrypted and the relay cannot read them.',
                    style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  _ModeOption(
                    mode: RelayMode.dhtWithFallback,
                    selected: _selected,
                    title: 'DHT with relay fallback',
                    description:
                        'Tries a direct peer-to-peer connection first. Falls back to the relay if direct fails. Recommended.',
                    recommended: true,
                    onTap: _select,
                  ),
                  const SizedBox(height: 10),
                  _ModeOption(
                    mode: RelayMode.dhtOnly,
                    selected: _selected,
                    title: 'DHT only',
                    description:
                        'Direct peer-to-peer only. Transfer fails if a direct connection cannot be established.',
                    onTap: _select,
                  ),
                  const SizedBox(height: 10),
                  _ModeOption(
                    mode: RelayMode.relayOnly,
                    selected: _selected,
                    title: 'Relay only',
                    description:
                        'Always routes through the relay server. Works through firewalls.',
                    onTap: _select,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  final RelayMode mode;
  final RelayMode selected;
  final String title;
  final String description;
  final bool recommended;
  final Future<void> Function(RelayMode) onTap;

  const _ModeOption({
    required this.mode,
    required this.selected,
    required this.title,
    required this.description,
    this.recommended = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = mode == selected;
    return GestureDetector(
      onTap: () => onTap(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF8FAD8) : AppColors.background,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primary : AppColors.cardBorder,
                    width: isSelected ? 6 : 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (recommended)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'default',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.black),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
