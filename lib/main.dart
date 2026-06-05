import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'navigation/app_router.dart';
import 'services/preferences_service.dart';
import 'services/rust_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation on mobile only — desktop/web ignore this call but some
  // platforms throw if called unconditionally.
  if (defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  // Initialize the Rust FFI layer.  The service catches any load error and
  // sets isAvailable = false so screens gracefully fall back to sample data.
  await RustService.init();
  await PreferencesService.load();

  runApp(const XendApp());
}

class XendApp extends StatelessWidget {
  const XendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Xend',
      theme: AppTheme.light,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
