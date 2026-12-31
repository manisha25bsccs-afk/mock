import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';
import '../../../models/grooming_package.dart';
import '../../home/controllers/home_controller.dart';
import '../../packages/controllers/packages_controller.dart';

/// Interactive grooming appointment scheduler tab using live configurable packages.
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key, this.initialPackageId});

  final String? initialPackageId;

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  static const _dates = [
    'Today',
    'Tomorrow',
    'Sat, Jan 3',
    'Sun, Jan 4',
    'Mon, Jan 5',
  ];
  static const _slots = [
    '09:30 AM',
    '10:30 AM',
    '12:00 PM',
    '02:30 PM',
    '04:00 PM',
    '05:30 PM',
  ];

  int _petIndex = 0;
  int _packageIndex = 0;
  int _dateIndex = 1;
  int _slotIndex = 1;
  final _promoCtrl = TextEditingController();
  double _discountAmount = 0;
  String? _promoMessage;
  String? _appliedInitialId;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _syncInitialPackage(List<GroomingPackage> packages) {
    final target = widget.initialPackageId;
    if (target == null || target == _appliedInitialId) return;
    final idx = packages.indexWhere((p) => p.id == target);
    if (idx >= 0) {
      _packageIndex = idx;
      _appliedInitialId = target;
    }
  }

  void _applyPromo(double basePrice) {
    final code = _promoCtrl.text.trim().toUpperCase();
    setState(() {
      if (code == 'PAW20') {
        _discountAmount = basePrice * 0.20;
        _promoMessage = 'PAW20 applied (20% off)';
      } else if (code == 'GROOM10') {
        _discountAmount = basePrice * 0.10;
        _promoMessage = 'GROOM10 applied (10% off)';
      } else if (code == 'SPA150') {
        _discountAmount = basePrice >= 150 ? 150 : 0;
        _promoMessage = 'SPA150 applied (₹150 off)';
      } else {
        _discountAmount = 0;
        _promoMessage = code.isEmpty ? null : 'Invalid code. Try PAW20 or GROOM10.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);
    final packagesState = ref.watch(packagesControllerProvider);
    final pets = homeState.pets;
    final packages = packagesState.packages;
    final activeSize = packagesState.selectedSize;
    final colors = context.groomColors;

    _syncInitialPackage(packages);

    if (pets.isEmpty) {
      return Scaffold(
        appBar: const AppTopBar(title: 'Schedule', showDivider: true),
        body: EmptyStateView(
          icon: Icons.pets_rounded,
          title: 'Add a pet first',
          message: 'You need at least one pet profile to book a session.',
          actionLabel: 'Go to My Pets',
          onActionTap: () => context.go('/pets'),
        ),
      );
    }

    final safePetIdx = _petIndex.clamp(0, pets.length - 1);
    final safePkgIdx = _packageIndex.clamp(0, packages.length - 1);
    final selectedPet = pets[safePetIdx];
    final selectedPackage = packages[safePkgIdx];
    final basePrice = selectedPackage.priceForSize(activeSize);
    final total = (basePrice - _discountAmount).clamp(0.0, double.infinity);

    return Scaffold(
      appBar: AppTopBar(
        title: 'Schedule',
        subtitle: 'Book a grooming visit in seconds',
        showDivider: true,
        actions: [
          TextButton(
            onPressed: () => context.push('/packages'),
            child: const Text('Packages'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          const SectionHeader(title: '1. Select Pet'),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < pets.length; i++)
                ChoiceChip(
                  label: Text('${pets[i].name} (${pets[i].speciesLabel})'),
                  selected: i == safePetIdx,
                  onSelected: (_) => setState(() => _petIndex = i),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          SectionHeader(
            title: '2. Grooming Package',
            subtitle: 'Size tier: ${activeSize.label}',
            actionLabel: 'Details',
            onActionTap: () =>
                context.push('/packages/${selectedPackage.id}'),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSegmentedTabs(
            labels: [for (final s in PetSize.values) s.label],
            selectedIndex: PetSize.values.indexOf(activeSize),
            onChanged: (i) {
              ref
                  .read(packagesControllerProvider.notifier)
                  .selectSize(PetSize.values[i]);
              if (_promoCtrl.text.trim().isNotEmpty) {
                _applyPromo(selectedPackage.priceForSize(PetSize.values[i]));
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < packages.length; i++) ...[
            AppCard(
              variant: i == safePkgIdx
                  ? AppCardVariant.elevated
                  : AppCardVariant.outlined,
              onTap: () => setState(() {
                _packageIndex = i;
                if (_promoCtrl.text.trim().isNotEmpty) {
                  _applyPromo(packages[i].priceForSize(activeSize));
                }
              }),
              child: Row(
                children: [
                  Icon(
                    packages[i].icon,
                    color: i == safePkgIdx
                        ? colors.accent
                        : colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          packages[i].name,
                          style: context.textTheme.titleSmall,
                        ),
                        Text(
                          '${packages[i].durationMinutes} min · ${packages[i].tagline}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '${AppConstants.currencySymbol}${packages[i].priceForSize(activeSize).toInt()}',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    i == safePkgIdx
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color:
                        i == safePkgIdx ? colors.accent : colors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.xl),

          const SectionHeader(title: '3. Date & Time Slot'),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _dates.length; i++) ...[
                  ChoiceChip(
                    label: Text(_dates[i]),
                    selected: i == _dateIndex,
                    onSelected: (_) => setState(() => _dateIndex = i),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < _slots.length; i++)
                ChoiceChip(
                  label: Text(_slots[i]),
                  selected: i == _slotIndex,
                  onSelected: (_) => setState(() => _slotIndex = i),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          const SectionHeader(title: '4. Promo Code (Optional)'),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  hint: 'PAW20 / GROOM10 / SPA150',
                  controller: _promoCtrl,
                  prefixIcon: Icons.local_offer_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppButton(
                label: 'Apply',
                variant: AppButtonVariant.secondary,
                onPressed: () => _applyPromo(basePrice),
              ),
            ],
          ),
          if (_promoMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _promoMessage!,
              style: context.textTheme.bodySmall?.copyWith(
                color: _discountAmount > 0 ? colors.success : colors.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),

          // Summary card
          AppAccentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booking Summary',
                  style: context.textTheme.titleMedium?.copyWith(
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${selectedPet.name} · ${selectedPackage.name} (${activeSize.label})\n${_dates[_dateIndex]} at ${_slots[_slotIndex]} · ${selectedPackage.durationMinutes} min',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.cream.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Text(
                      'Total Payable',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${AppConstants.currencySymbol}${total.toStringAsFixed(0)}',
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: AppColors.brassLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Confirm Booking',
                  variant: AppButtonVariant.brass,
                  isFullWidth: true,
                  size: AppButtonSize.large,
                  onPressed: () {
                    final mappedCategory = GroomingCategory(
                      id: selectedPackage.id,
                      label: selectedPackage.name,
                      subtitle: selectedPackage.tagline,
                      startingPrice: basePrice,
                      icon: selectedPackage.icon,
                    );
                    final created =
                        ref.read(homeControllerProvider.notifier).addBooking(
                              pet: selectedPet,
                              service: mappedCategory,
                              studioName: 'PawSpa Atelier · Indiranagar',
                              dateLabel: _dates[_dateIndex],
                              timeSlot: _slots[_slotIndex],
                              finalPrice: total,
                              durationMinutes: selectedPackage.durationMinutes,
                            );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Booked ${created.bookingCode} for ${selectedPet.name}!',
                        ),
                      ),
                    );
                    context.go('/bookings');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
