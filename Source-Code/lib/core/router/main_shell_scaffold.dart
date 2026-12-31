import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/widgets.dart';

/// Persistent 5-tab shell scaffold hosting Home, Bookings, My Pets, Schedule,
/// and Profile routes via GoRouter's [StatefulNavigationShell].
class MainShellScaffold extends StatelessWidget {
  const MainShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return ResponsiveFrame(
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
        ),
      ),
    );
  }
}
