import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/rust_service.dart';
import '../../theme/colors.dart';
import '../../widgets/code_display.dart';

class IdentityCreatedScreen extends StatefulWidget {
  const IdentityCreatedScreen({super.key});

  @override
  State<IdentityCreatedScreen> createState() => _IdentityCreatedScreenState();
}

class _IdentityCreatedScreenState extends State<IdentityCreatedScreen> {
  String _fingerprint = '…';

  @override
  void initState() {
    super.initState();
    _initIdentity();
  }

  void _initIdentity() {
    // Load existing identity or generate one on first run.
    // If Rust is not available (web preview, missing dylib), show a placeholder.
    try {
      var identity = RustService.getIdentity();
      identity ??= RustService.resetIdentity('Me');
      setState(() => _fingerprint = identity!.fingerprint);
    } catch (_) {
      setState(() => _fingerprint = 'XEND-0001-DEMO-0000');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: CustomPaint(
                    size: const Size(40, 40),
                    painter: _FingerprintPainter(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Your identity is ready',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'A unique cryptographic identity was created and\nstored only on this device.',
                style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              CodeDisplay(code: _fingerprint, fontSize: 26),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => context.go('/onboarding/how-it-works'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  child: const Text(
                    'Got it',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _FingerprintPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    for (int i = 1; i <= 4; i++) {
      final r = i * (size.width / 10);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        3.3 + i * 0.1,
        2.8 - i * 0.05,
        false,
        paint,
      );
    }

    canvas.drawLine(Offset(cx, cy - 2), Offset(cx, cy + size.height * 0.3), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
