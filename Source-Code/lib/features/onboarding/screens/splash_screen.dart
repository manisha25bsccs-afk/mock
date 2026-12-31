import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../data/local_database_service.dart';
import '../../home/controllers/home_controller.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../packages/controllers/packages_controller.dart';
import '../../photos/controllers/grooming_photos_controller.dart';
import '../../profile/controllers/addresses_controller.dart';
import '../../recurring/controllers/recurring_schedules_controller.dart';
import '../controllers/onboarding_controller.dart';

/// Branded splash screen that hydrates local session state and routes forward.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
    _boot();
  }

  Future<void> _boot() async {
    await LocalDatabaseService().ensureSchema();
    await Future.wait([
      ref.read(themeModeProvider.notifier).hydrate(),
      ref.read(onboardingControllerProvider.notifier).hydrate(),
      ref.read(homeControllerProvider.notifier).hydrate(),
      ref.read(packagesControllerProvider.notifier).hydrate(),
      ref.read(groomingPhotosProvider.notifier).hydrate(),
      ref.read(recurringSchedulesProvider.notifier).hydrate(),
      ref.read(notificationsProvider.notifier).hydrate(),
      ref.read(addressesProvider.notifier).hydrate(),
    ]);
    _timer = Timer(const Duration(milliseconds: 1200), _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final state = ref.read(onboardingControllerProvider);
    if (state.isAuthenticated) {
      context.go('/home');
    } else if (state.hasCompletedOnboarding) {
      context.go('/welcome');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Scaffold(
      backgroundColor: AppColors.charcoal,
      body: SafeArea(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: colors.heroGradient),
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: AppColors.brass.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: AppColors.brass.withValues(alpha: 0.55),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.content_cut_rounded,
                          size: 42,
                          color: AppColors.brassLight,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        AppConstants.appName,
                        style: context.textTheme.displaySmall?.copyWith(
                          color: AppColors.cream,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        AppConstants.appTagline,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.cream.withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.brassLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
