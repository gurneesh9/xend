import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/preferences_service.dart';
import '../../services/rust_service.dart';
import '../../theme/colors.dart';
import '../../widgets/code_display.dart';
import '../../widgets/file_icon.dart';

enum _TransferMode { lan, anyNetwork }

class ShareCodeScreen extends StatefulWidget {
  final String code;
  final String? filePath;

  const ShareCodeScreen({super.key, required this.code, this.filePath});

  @override
  State<ShareCodeScreen> createState() => _ShareCodeScreenState();
}

class _ShareCodeScreenState extends State<ShareCodeScreen> {
  int _secondsLeft = 587;
  late Timer _timer;
  _Phase _phase = _Phase.generatingCode;
  String _displayCode = '';
  String? _error;
  BigInt? _sessionHandle;
  int? _fileSize;
  _TransferMode? _selectedMode;

  @override
  void initState() {
    super.initState();
    _displayCode = widget.code;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _timer.cancel();
      }
    });
    _generateCode();
    _loadFileSize();
  }

  @override
  void dispose() {
    _timer.cancel();
    if (_sessionHandle != null) RustService.closeSession(_sessionHandle!);
    super.dispose();
  }

  Future<void> _loadFileSize() async {
    final fp = widget.filePath;
    if (fp == null) return;
    try {
      final size = await File(fp).length();
      if (mounted) setState(() => _fileSize = size);
    } catch (_) {}
  }

  // Phase 1: generate code and show mode selector.
  Future<void> _generateCode() async {
    if (!RustService.isAvailable) {
      setState(() {
        _error = 'Native library not available — transfers require the device app.';
        _phase = _Phase.error;
      });
      return;
    }
    try {
      final code = RustService.generateShareCode();
      if (!mounted) return;
      setState(() {
        _displayCode = code;
        _phase = _Phase.selectingMode;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _phase = _Phase.error;
      });
    }
  }

  // Phase 2: user picked a mode — start the network flow.
  Future<void> _onModeSelected(_TransferMode mode) async {
    setState(() {
      _selectedMode = mode;
      _phase = _Phase.waitingForPeer;
    });
    await _waitForPeer(_displayCode, mode);
  }

  Future<void> _waitForPeer(String code, _TransferMode mode) async {
    BigInt handle;
    try {
      if (mode == _TransferMode.lan) {
        handle = await RustService.beginSendLanOnly(code);
      } else {
        final relayMode = PreferencesService.relayMode;
        switch (relayMode) {
          case RelayMode.relayOnly:
            if (mounted) setState(() => _phase = _Phase.waitingRelay);
            handle = await RustService.beginSendRelayOnly(code);
          case RelayMode.dhtOnly:
            handle = await RustService.beginSend(code);
          case RelayMode.dhtWithFallback:
            try {
              handle = await RustService.beginSend(code);
            } catch (_) {
              if (!mounted) return;
              setState(() => _phase = _Phase.waitingRelay);
              handle = await RustService.beginSendRelayOnly(code);
            }
        }
      }

      if (!mounted) return;
      _sessionHandle = handle;
      setState(() => _phase = _Phase.transferring);

      if (widget.filePath != null) {
        await _driveTransfer(handle);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _phase = _Phase.error;
      });
    }
  }

  Future<void> _driveTransfer(BigInt handle) async {
    final fp = widget.filePath!;
    try {
      await RustService.driveSend(handle, fp);
      if (!mounted) return;
      _sessionHandle = null;
      context.pushReplacement('/transfer/complete', extra: {
        'peer': 'Peer',
        'file': fp.split('/').last,
        'size': _fileSize ?? 0,
        'duration': 0,
        'speed': 0.0,
      });
    } catch (e) {
      if (!mounted) return;
      context.pushReplacement('/transfer/failed', extra: {
        'peer': 'Peer',
        'error': e.toString(),
      });
    }
  }

  String get _timeDisplay {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.textSecondary, size: 22),
                    onPressed: () => context.pop(),
                    padding: EdgeInsets.zero,
                  ),
                  const Expanded(
                    child: Text(
                      'Share this code',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        _timeDisplay,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 32),

                    if (_phase == _Phase.error)
                      _ErrorBox(message: _error!)
                    else if (_phase == _Phase.generatingCode)
                      _LoadingCodeBox()
                    else
                      CodeDisplay(code: _displayCode),

                    const SizedBox(height: 24),

                    if (widget.filePath != null) _buildFileCard(),

                    const SizedBox(height: 20),

                    if (_phase == _Phase.selectingMode)
                      _buildModeSelector()
                    else if (_phase != _Phase.error)
                      _StatusLine(phase: _phase, mode: _selectedMode),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    side: const BorderSide(color: AppColors.cardBorder),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How would you like to connect?',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ModeCard(
                icon: Icons.wifi_rounded,
                label: 'Same WiFi',
                subtitle: 'Direct · fastest',
                selected: _selectedMode == _TransferMode.lan,
                onTap: () => _onModeSelected(_TransferMode.lan),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ModeCard(
                icon: Icons.public_rounded,
                label: 'Any Network',
                subtitle: 'Works anywhere',
                selected: _selectedMode == _TransferMode.anyNetwork,
                onTap: () => _onModeSelected(_TransferMode.anyNetwork),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFileCard() {
    final fp = widget.filePath!;
    final name = fp.split('/').last;
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          FileIcon(extension: ext),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _fileSize != null ? _formatSize(_fileSize!) : 'Calculating…',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.12) : const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                size: 22,
                color: selected ? AppColors.primaryDark : AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.primaryDark : AppColors.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCodeBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 52),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, color: AppColors.primaryDark),
          ),
          SizedBox(height: 14),
          Text(
            'Generating code…',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Phase {
  generatingCode,
  selectingMode,
  waitingForPeer,
  waitingRelay,
  transferring,
  error,
}

class _StatusLine extends StatelessWidget {
  final _Phase phase;
  final _TransferMode? mode;
  const _StatusLine({required this.phase, this.mode});

  @override
  Widget build(BuildContext context) {
    final isLan = mode == _TransferMode.lan;
    final (text, showDot) = switch (phase) {
      _Phase.generatingCode => ('Setting up session…', false),
      _Phase.selectingMode => ('', false),
      _Phase.waitingForPeer => (
          isLan
              ? 'Looking for receiver on local network…'
              : 'Waiting for receiver to enter this code',
          true,
        ),
      _Phase.waitingRelay => ('Connecting via relay…', false),
      _Phase.transferring => ('Connected — transferring file…', false),
      _Phase.error => ('', false),
    };

    if (text.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showDot) ...[
          const SizedBox(
            width: 8,
            height: 8,
            child: _PulsingDot(),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) => Opacity(
        opacity: _anim.value,
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.onlineDot,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
