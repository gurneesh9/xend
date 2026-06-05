import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/identity_created_screen.dart';
import '../screens/onboarding/how_it_works_screen.dart';
import '../screens/main/main_shell.dart';
import '../screens/main/home_screen.dart';
import '../screens/main/contacts_screen.dart';
import '../screens/main/settings_screen.dart';
import '../screens/send/pick_recipient_screen.dart';
import '../screens/send/share_code_screen.dart';
import '../screens/receive/enter_code_screen.dart';
import '../screens/transfer/connecting_screen.dart';
import '../screens/transfer/transfer_active_screen.dart';
import '../screens/transfer/transfer_complete_screen.dart';
import '../screens/transfer/transfer_failed_screen.dart';
import '../screens/transfer/incoming_transfer_screen.dart';
import '../screens/contacts/contact_detail_screen.dart';
import '../screens/contacts/add_contact_screen.dart';
import '../screens/settings/my_identity_screen.dart';
import '../screens/settings/relay_preference_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (ctx, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding/identity',
      builder: (ctx, state) => const IdentityCreatedScreen(),
    ),
    GoRoute(
      path: '/onboarding/how-it-works',
      builder: (ctx, state) => const HowItWorksScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellKey,
      builder: (ctx, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (ctx, state) => const HomeScreen()),
        GoRoute(path: '/contacts', builder: (ctx, state) => const ContactsScreen()),
        GoRoute(path: '/settings', builder: (ctx, state) => const SettingsScreen()),
      ],
    ),
    GoRoute(
      path: '/send/pick',
      builder: (ctx, state) => const PickRecipientScreen(),
    ),
    GoRoute(
      path: '/send/code',
      builder: (ctx, state) {
        final extra = state.extra;
        final String code;
        final String? filePath;
        if (extra is Map<String, dynamic>) {
          code = extra['code'] as String? ?? '';
          filePath = extra['filePath'] as String?;
        } else {
          code = extra as String? ?? '';
          filePath = null;
        }
        return ShareCodeScreen(code: code, filePath: filePath);
      },
    ),
    GoRoute(
      path: '/receive',
      builder: (ctx, state) => const EnterCodeScreen(),
    ),
    GoRoute(
      path: '/transfer/connecting',
      builder: (ctx, state) {
        final peer = state.extra as String? ?? 'Peer';
        return ConnectingScreen(peerName: peer);
      },
    ),
    GoRoute(
      path: '/transfer/active',
      builder: (ctx, state) {
        final args = state.extra as Map<String, dynamic>? ?? {};
        return TransferActiveScreen(
          peerName: args['peer'] as String? ?? 'Peer',
          fileName: args['file'] as String? ?? 'file.dat',
          fileSizeBytes: args['size'] as int? ?? 0,
          isRelay: args['relay'] as bool? ?? false,
        );
      },
    ),
    GoRoute(
      path: '/transfer/complete',
      builder: (ctx, state) {
        final args = state.extra as Map<String, dynamic>? ?? {};
        return TransferCompleteScreen(
          peerName: args['peer'] as String? ?? 'Peer',
          fileName: args['file'] as String? ?? 'file.dat',
          fileSizeBytes: args['size'] as int? ?? 0,
          durationSeconds: args['duration'] as int? ?? 0,
          speedMBps: args['speed'] as double? ?? 0.0,
          received: args['received'] as bool? ?? false,
          filePath: args['filePath'] as String?,
        );
      },
    ),
    GoRoute(
      path: '/transfer/failed',
      builder: (ctx, state) {
        final extra = state.extra;
        if (extra is Map<String, dynamic>) {
          return TransferFailedScreen(
            peerName: extra['peer'] as String? ?? 'Peer',
            errorDetail: extra['error'] as String?,
          );
        }
        return TransferFailedScreen(peerName: extra as String? ?? 'Peer');
      },
    ),
    GoRoute(
      path: '/transfer/incoming',
      builder: (ctx, state) => const IncomingTransferScreen(),
    ),
    GoRoute(
      path: '/contact/:id',
      builder: (ctx, state) {
        final id = state.pathParameters['id']!;
        return ContactDetailScreen(contactId: id);
      },
    ),
    GoRoute(
      path: '/contact/add',
      builder: (ctx, state) => const AddContactScreen(),
    ),
    GoRoute(
      path: '/settings/identity',
      builder: (ctx, state) => const MyIdentityScreen(),
    ),
    GoRoute(
      path: '/settings/relay',
      builder: (ctx, state) => const RelayPreferenceScreen(),
    ),
  ],
);
