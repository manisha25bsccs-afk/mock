import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/design_system/screens/design_system_screen.dart';

/// Root GoRouter configuration (expanded with full feature routes in M2–M5).
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DesignSystemScreen(),
      ),
    ],
  );
});
