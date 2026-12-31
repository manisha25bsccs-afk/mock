import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/onboarding_controller.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.badge,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final IconData icon;
  final String badge;
  final String title;
  final String description;
  final List<String> highlights;
}

const _slides = [
  _OnboardingSlide(
    icon: Icons.storefront_rounded,
    badge: 'DISCOVER',
    title: 'Find top-rated salons around you',
    description:
        'Explore curated barbershops, grooming studios, and skin specialists with transparent pricing and verified ratings.',
    highlights: ['Curated Studios', 'Live Availability', 'Honest Pricing'],
  ),
  _OnboardingSlide(
    icon: Icons.calendar_month_rounded,
    badge: 'BOOK',
    title: 'Pick your stylist & exact time slot',
    description:
        'Skip the waiting room. Combine haircuts, beard care, or facials and lock in a slot that fits your day in seconds.',
    highlights: ['Choose Stylists', 'Multi-Service', 'Promo GROOM10'],
  ),
  _OnboardingSlide(
    icon: Icons.verified_rounded,
    badge: 'MANAGE',
    title: 'Reschedule, track & rebook effortlessly',
    description:
        'Keep every appointment pass in one place, adjust plans with a tap, and revisit your favorite grooming routines.',
    highlights: ['Instant Pass', 'Easy Reschedule', 'Saved Favorites'],
  ),
];

/// Responsive 3-slide onboarding carousel with Skip, Next, and Get Started.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  bool get _isLastSlide => _currentIndex == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingControllerProvider.notifier).completeOnboarding();
    if (mounted) context.go('/welcome');
  }

  void _next() {
    if (_isLastSlide) {
      _finish();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Top bar with step counter & Skip
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Text(
                      '${_currentIndex + 1} / ${_slides.length}',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    if (!_isLastSlide)
                      AppButton(
                        label: 'Skip',
                        variant: AppButtonVariant.ghost,
                        size: AppButtonSize.small,
                        onPressed: _finish,
                      )
                    else
                      const SizedBox(height: 38),
                  ],
                ),
              ),

              // Carousel slides
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) =>
                      _SlideContent(slide: _slides[index]),
                ),
              ),

              // Indicator + CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            width: i == _currentIndex ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _currentIndex
                                  ? colors.accent
                                  : colors.border,
                              borderRadius: AppRadii.full,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      label: _isLastSlide ? 'Get Started' : 'Continue',
                      trailingIcon: _isLastSlide
                          ? Icons.arrow_forward_rounded
                          : Icons.chevron_right_rounded,
                      isFullWidth: true,
                      size: AppButtonSize.large,
                      onPressed: _next,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 460;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppSpacing.xl).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppAccentCard(
                  padding: EdgeInsets.all(compact ? AppSpacing.xl : AppSpacing.xxxl),
                  child: Column(
                    children: [
                      Container(
                        width: compact ? 72 : 92,
                        height: compact ? 72 : 92,
                        decoration: BoxDecoration(
                          color: AppColors.brass.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.brassLight.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(
                          slide.icon,
                          size: compact ? 36 : 44,
                          color: AppColors.brassLight,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final item in slide.highlights)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs + 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cream.withValues(alpha: 0.10),
                                borderRadius: AppRadii.full,
                                border: Border.all(
                                  color: AppColors.cream.withValues(alpha: 0.16),
                                ),
                              ),
                              child: Text(
                                item,
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: AppColors.cream,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                StatusPill(label: slide.badge, tone: StatusTone.accent),
                const SizedBox(height: AppSpacing.md),
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                Text(
                  slide.description,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
