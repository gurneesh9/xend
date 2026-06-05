import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/colors.dart';

class TransferActiveScreen extends StatefulWidget {
  final String peerName;
  final String fileName;
  final int fileSizeBytes;
  final bool isRelay;

  const TransferActiveScreen({
    super.key,
    required this.peerName,
    required this.fileName,
    required this.fileSizeBytes,
    required this.isRelay,
  });

  @override
  State<TransferActiveScreen> createState() => _TransferActiveScreenState();
}

class _TransferActiveScreenState extends State<TransferActiveScreen> {
  double _progress = 0.0;
  late Timer _timer;
  int _chunksTransferred = 0;
  final int _totalChunks = 1247;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (_progress < 1.0) {
        setState(() {
          _progress = (_progress + 0.003).clamp(0, 1);
          _chunksTransferred = (_progress * _totalChunks).round();
        });
      } else {
        _timer.cancel();
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            context.pushReplacement('/transfer/complete', extra: {
              'peer': widget.peerName,
              'file': widget.fileName,
              'size': widget.fileSizeBytes,
              'duration': 72,
              'speed': widget.isRelay ? 6.8 : 12.4,
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _speedLabel => widget.isRelay ? '6.8 MB/s' : '12.4 MB/s';
  String get _connectionLabel => widget.isRelay ? 'Via Relay' : 'Direct P2P';
  String get _formattedSize {
    final mb = widget.fileSizeBytes / (1024 * 1024);
    return mb >= 1000
        ? '${(mb / 1024).toStringAsFixed(0)} GB'
        : '${mb.toStringAsFixed(0)} MB';
  }

  int get _secondsLeft {
    final remaining = 1.0 - _progress;
    return (remaining * (widget.isRelay ? 240 : 120)).round();
  }

  String get _timeRemaining {
    final s = _secondsLeft;
    if (s >= 60) return '${s ~/ 60} min remaining';
    return '$s sec remaining';
  }

  @override
  Widget build(BuildContext context) {
    final pct = (_progress * 100).round();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Sending to ',
                    style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
                  ),
                  Text(
                    widget.peerName,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  if (widget.isRelay)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.orange),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Via relay',
                        style: TextStyle(fontSize: 12, color: AppColors.orange),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Center(
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.fileName,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_formattedSize · $_timeRemaining',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  _StatItem(label: 'Speed', value: _speedLabel),
                  _StatItem(label: 'Connection', value: _connectionLabel),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatItem(
                    label: 'Chunks',
                    value: '$_chunksTransferred / $_totalChunks',
                  ),
                  const _StatItem(label: 'Encrypted', value: 'Noise / ChaCha20'),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    side: const BorderSide(color: AppColors.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
