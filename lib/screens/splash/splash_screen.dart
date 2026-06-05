import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/rust_service.dart';
import '../../widgets/xend_logo.dart';
import '../../theme/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        // Skip onboarding if we already have an identity.
        if (RustService.isAvailable && RustService.getIdentity() != null) {
          context.go('/home');
        } else {
          context.go('/onboarding/identity');
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(child: XendLogo(size: 52)),
    );
  }
}
