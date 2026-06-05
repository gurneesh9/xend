import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import '../../services/preferences_service.dart';
import '../../services/rust_service.dart';
import '../../theme/colors.dart';

enum _TransferMode { lan, anyNetwork }

class EnterCodeScreen extends StatefulWidget {
  const EnterCodeScreen({super.key});

  @override
  State<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends State<EnterCodeScreen> {
  final _controller = TextEditingController();
  bool _connecting = false;
  _Phase _phase = _Phase.idle;
  String? _error;
  String? _remoteFingerprint;
  _TransferMode _mode = _TransferMode.anyNetwork;

  bool get _hasCode => _controller.text.trim().length >= 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final code = _controller.text.trim().toUpperCase();
    if (code.isEmpty) return;
    if (!RustService.isAvailable) {
      setState(() {
        _error = 'Native library not available — transfers require the device app.';
      });
      return;
    }

    setState(() {
      _connecting = true;
      _phase = _Phase.connecting;
      _error = null;
    });

    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final outputDir = docsDir.path;

      ApiTransferResult result;

      if (_mode == _TransferMode.lan) {
        result = await _receiveViaLan(code, outputDir);
      } else {
        final relayMode = PreferencesService.relayMode;
        switch (relayMode) {
          case RelayMode.relayOnly:
            result = await _receiveViaRelay(code, outputDir);
          case RelayMode.dhtOnly:
            result = await _receiveViaDht(code, outputDir);
          case RelayMode.dhtWithFallback:
            try {
              result = await _receiveViaDht(code, outputDir);
            } catch (_) {
              if (!mounted) return;
              setState(() => _phase = _Phase.connectingRelay);
              result = await _receiveViaRelay(code, outputDir);
            }
        }
      }

      if (!mounted) return;
      context.pushReplacement('/transfer/complete', extra: {
        'peer': _remoteFingerprint ?? 'Sender',
        'file': result.fileName,
        'size': result.bytesTransferred.toInt(),
        'duration': 0,
        'speed': 0.0,
        'received': true,
        'filePath': result.filePath,
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _connecting = false;
        _phase = _Phase.idle;
      });
    }
  }

  Future<ApiTransferResult> _receiveViaLan(
      String code, String outputDir) async {
    setState(() => _phase = _Phase.connectingLan);
    final handle = await RustService.connectLanOnly(code);
    if (!mounted) throw Exception('widget disposed');
    setState(() => _phase = _Phase.receiving);
    return RustService.driveReceive(handle, outputDir);
  }

  Future<ApiTransferResult> _receiveViaDht(
      String code, String outputDir) async {
    setState(() => _phase = _Phase.connecting);
    final (handle, fingerprint) = await RustService.connectToCode(code);
    _remoteFingerprint = fingerprint;
    if (!mounted) throw Exception('widget disposed');
    setState(() => _phase = _Phase.receiving);
    return RustService.driveReceive(handle, outputDir);
  }

  Future<ApiTransferResult> _receiveViaRelay(
      String code, String outputDir) async {
    setState(() => _phase = _Phase.connectingRelay);
    return RustService.receiveFileRelay(code, outputDir);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.textSecondary, size: 22),
                    onPressed: _connecting ? null : () => context.pop(),
                    padding: EdgeInsets.zero,
                  ),
                  const Expanded(
                    child: Text(
                      'Receive a file',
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
              child: _connecting
                  ? _buildProgress()
                  : _buildCodeEntry(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeEntry() {
    return Column(
      children: [
        // Scrollable content — safe when keyboard is open.
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Enter the code\nfrom the sender',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: _controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 4,
                    color: AppColors.textPrimary,
                    fontFamily: 'monospace',
                  ),
                  decoration: InputDecoration(
                    hintText: 'WORD-1234',
                    hintStyle: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 4,
                      color: AppColors.cardBorder,
                      fontFamily: 'monospace',
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _hasCode ? _connect() : null,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Connection type',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ModeChip(
                        icon: Icons.wifi_rounded,
                        label: 'Same WiFi',
                        selected: _mode == _TransferMode.lan,
                        onTap: () => setState(() => _mode = _TransferMode.lan),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ModeChip(
                        icon: Icons.public_rounded,
                        label: 'Any Network',
                        selected: _mode == _TransferMode.anyNetwork,
                        onTap: () =>
                            setState(() => _mode = _TransferMode.anyNetwork),
                      ),
                    ),
                  ],
                ),

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.error, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),

        // Connect button pinned at the bottom — always visible above keyboard.
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: _hasCode ? _connect : null,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              child: Text(
                'Connect',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color:
                      _hasCode ? AppColors.textPrimary : AppColors.textTertiary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgress() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              _phase.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _phase.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 16,
                color: selected
                    ? AppColors.primaryDark
                    : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? AppColors.primaryDark
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Phase {
  idle,
  connectingLan,
  connecting,
  connectingRelay,
  receiving;

  String get title {
    switch (this) {
      case _Phase.idle:
        return '';
      case _Phase.connectingLan:
        return 'Finding sender…';
      case _Phase.connecting:
        return 'Connecting…';
      case _Phase.connectingRelay:
        return 'Connecting via relay…';
      case _Phase.receiving:
        return 'Receiving file…';
    }
  }

  String get subtitle {
    switch (this) {
      case _Phase.idle:
        return '';
      case _Phase.connectingLan:
        return 'Looking for the sender on your local network';
      case _Phase.connecting:
        return 'Looking up the sender on the network';
      case _Phase.connectingRelay:
        return 'Establishing encrypted relay connection';
      case _Phase.receiving:
        return 'Hang tight — the file is on its way';
    }
  }
}
