import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';
import '../../../models/grooming_package.dart';
import '../../../models/pet.dart';
import '../../home/controllers/home_controller.dart';
import '../../packages/controllers/packages_controller.dart';
import '../../pets/widgets/pet_avatar.dart';

/// Complete validated GroomGo appointment booking flow:
/// select pet, package, date, time slot, service address, special instructions,
/// optional promo code, and booking confirmation pass.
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
    'Tue, Jan 6',
    'Wed, Jan 7',
  ];
  static const _slots = [
    '09:30 AM',
    '10:30 AM',
    '12:00 PM',
    '02:30 PM',
    '04:00 PM',
    '05:30 PM',
  ];
  static const _studioAddress =
      'PawSpa Atelier, 100 Feet Road, Indiranagar, Bengaluru';
  static const _studioPincode = '560038';
  static const _instructionSuggestions = [
    'Low-noise dryer please',
    'Call on arrival',
    'Ring gently — shy pet',
    'Give treat breaks',
  ];

  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();

  int _petIndex = 0;
  int _packageIndex = 0;
  int? _dateIndex = 1;
  int? _slotIndex = 1;
  bool _isHomeService = true;
  double _discountAmount = 0;
  String? _appliedPromoCode;
  String? _promoMessage;
  String? _appliedInitialId;
  String? _slotError;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _landmarkCtrl.dispose();
    _pincodeCtrl.dispose();
    _instructionsCtrl.dispose();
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

  void _useSavedAddress() {
    setState(() {
      _addressCtrl.text = 'Flat 402, Palm Grove Residency, 12th Main';
      _landmarkCtrl.text = 'Near Indiranagar Metro';
      _pincodeCtrl.text = '560038';
    });
    if (_autovalidateMode != AutovalidateMode.disabled) {
      _formKey.currentState?.validate();
    }
  }

  void _appendInstruction(String suggestion) {
    final current = _instructionsCtrl.text.trim();
    if (current.toLowerCase().contains(suggestion.toLowerCase())) return;
    setState(() {
      _instructionsCtrl.text =
          current.isEmpty ? suggestion : '$current; $suggestion';
    });
  }

  void _applyPromo(double basePrice) {
    final code = _promoCtrl.text.trim().toUpperCase();
    setState(() {
      if (code == 'PAW20') {
        _discountAmount = basePrice * 0.20;
        _appliedPromoCode = 'PAW20';
        _promoMessage = 'PAW20 applied (20% off)';
      } else if (code == 'GROOM10') {
        _discountAmount = basePrice * 0.10;
        _appliedPromoCode = 'GROOM10';
        _promoMessage = 'GROOM10 applied (10% off)';
      } else if (code == 'SPA150') {
        _discountAmount = basePrice >= 150 ? 150 : 0;
        _appliedPromoCode = 'SPA150';
        _promoMessage = 'SPA150 applied (₹150 off)';
      } else {
        _discountAmount = 0;
        _appliedPromoCode = null;
        _promoMessage =
            code.isEmpty ? null : 'Invalid code. Try PAW20, GROOM10 or SPA150.';
      }
    });
  }

  Future<void> _submitBooking({
    required Pet selectedPet,
    required GroomingPackage selectedPackage,
    required PetSize activeSize,
    required double basePrice,
    required double total,
  }) async {
    FocusScope.of(context).unfocus();

    final hasDateAndSlot = _dateIndex != null && _slotIndex != null;
    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (!hasDateAndSlot || !isFormValid) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        _slotError =
            hasDateAndSlot ? null : 'Please choose both a date and time slot';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required booking details.'),
        ),
      );
      return;
    }

    setState(() => _slotError = null);

    final mappedCategory = GroomingCategory(
      id: selectedPackage.id,
      label: selectedPackage.name,
      subtitle: selectedPackage.tagline,
      startingPrice: basePrice,
      icon: selectedPackage.icon,
    );

    final fullAddress = _isHomeService
        ? [
            _addressCtrl.text.trim(),
            if (_landmarkCtrl.text.trim().isNotEmpty)
              _landmarkCtrl.text.trim(),
          ].join(', ')
        : _studioAddress;
    final pin = _isHomeService ? _pincodeCtrl.text.trim() : _studioPincode;

    final created = ref.read(homeControllerProvider.notifier).addBooking(
          pet: selectedPet,
          service: mappedCategory,
          studioName: _isHomeService
              ? 'GroomGo Home Van · Indiranagar'
              : 'PawSpa Atelier · Indiranagar',
          dateLabel: _dates[_dateIndex!],
          timeSlot: _slots[_slotIndex!],
          finalPrice: total,
          durationMinutes: selectedPackage.durationMinutes,
          petSizeLabel: activeSize.label,
          serviceMode: _isHomeService ? 'Home Service' : 'In-Studio',
          serviceAddress: fullAddress,
          pincode: pin,
          specialInstructions: _instructionsCtrl.text.trim(),
          promoCode: _appliedPromoCode,
        );

    final goToBookings = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: context.groomColors.success,
              size: 26,
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(child: Text('Booking Confirmed')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: 'Code: ${created.bookingCode}',
                tone: StatusTone.accent,
              ),
              const SizedBox(height: AppSpacing.md),
              _ConfirmLine(label: 'Pet', value: created.petName),
              _ConfirmLine(
                label: 'Package',
                value: '${created.serviceName} (${created.petSizeLabel})',
              ),
              _ConfirmLine(
                label: 'When',
                value: '${created.dateLabel} at ${created.timeSlot}',
              ),
              _ConfirmLine(label: 'Mode', value: created.serviceMode),
              _ConfirmLine(label: 'Address', value: created.displayAddress),
              if (created.specialInstructions.isNotEmpty)
                _ConfirmLine(
                  label: 'Instructions',
                  value: created.specialInstructions,
                ),
              const Divider(height: AppSpacing.xl),
              Row(
                children: [
                  const Text(
                    'Total Payable',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    '${AppConstants.currencySymbol}${created.price.toStringAsFixed(0)}',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.groomColors.accent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Book Another'),
          ),
          AppButton(
            label: 'View Bookings',
            size: AppButtonSize.small,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
          ),
        ],
      ),
    );

    if (!mounted) return;
    _addressCtrl.clear();
    _landmarkCtrl.clear();
    _pincodeCtrl.clear();
    _instructionsCtrl.clear();
    _promoCtrl.clear();
    setState(() {
      _discountAmount = 0;
      _appliedPromoCode = null;
      _promoMessage = null;
      _autovalidateMode = AutovalidateMode.disabled;
    });

    if (goToBookings == true) {
      context.go('/bookings');
    }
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
        subtitle: 'Complete booking in 6 quick steps',
        showDivider: true,
        actions: [
          TextButton(
            onPressed: () => context.push('/packages'),
            child: const Text('Packages'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            // 1. Select Pet
            const SectionHeader(title: '1. Select Pet'),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < pets.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        avatar: PetAvatar.fromPet(pets[i], size: 24, isCircular: true),
                        label: Text('${pets[i].name} (${pets[i].speciesLabel})'),
                        selected: i == safePetIdx,
                        onSelected: (_) => setState(() => _petIndex = i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 2. Grooming Package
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

            // 3. Date & Time Slot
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
                      onSelected: (_) => setState(() {
                        _dateIndex = i;
                        _slotError = null;
                      }),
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
                    onSelected: (_) => setState(() {
                      _slotIndex = i;
                      _slotError = null;
                    }),
                  ),
              ],
            ),
            if (_slotError != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _slotError!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),

            // 4. Service Address
            SectionHeader(
              title: '4. Service Address',
              subtitle: _isHomeService
                  ? 'Where our groomer should arrive'
                  : 'Visit our Indiranagar studio',
              actionLabel: _isHomeService ? 'Use Saved' : null,
              onActionTap: _isHomeService ? _useSavedAddress : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppSegmentedTabs(
              labels: const ['Home Service', 'In-Studio'],
              selectedIndex: _isHomeService ? 0 : 1,
              onChanged: (i) => setState(() => _isHomeService = i == 0),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_isHomeService) ...[
              AppTextField(
                label: 'Street / Flat / Building',
                hint: 'Flat 402, Palm Grove Residency, 12th Main',
                controller: _addressCtrl,
                prefixIcon: Icons.location_on_outlined,
                maxLines: 2,
                validator: (v) {
                  if (!_isHomeService) return null;
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please enter your service address';
                  }
                  if (trimmed.length < 10) {
                    return 'Enter a complete street or flat address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: AppTextField(
                      label: 'Landmark (Optional)',
                      hint: 'Near Metro / Park',
                      controller: _landmarkCtrl,
                      prefixIcon: Icons.signpost_outlined,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: AppTextField(
                      label: 'Pincode',
                      hint: '560038',
                      controller: _pincodeCtrl,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (!_isHomeService) return null;
                        final digits =
                            (v ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.isEmpty) return 'Required';
                        if (digits.length != 6) {
                          return 'Enter 6-digit pincode';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ] else
              AppCard(
                variant: AppCardVariant.muted,
                child: Row(
                  children: [
                    Icon(Icons.storefront_rounded, color: colors.accent),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PawSpa Atelier · Indiranagar',
                            style: context.textTheme.titleSmall,
                          ),
                          Text(
                            '$_studioAddress - $_studioPincode',
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.xl),

            // 5. Special Instructions
            const SectionHeader(
              title: '5. Special Instructions',
              subtitle: 'Allergies, dryer sensitivity, gate notes (optional)',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              hint: 'e.g., Shy around loud dryers, please call on arrival...',
              controller: _instructionsCtrl,
              maxLines: 3,
              validator: (v) {
                if ((v ?? '').length > 300) {
                  return 'Keep instructions under 300 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final tip in _instructionSuggestions)
                  ActionChip(
                    label: Text(tip),
                    onPressed: () => _appendInstruction(tip),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // 6. Promo Code
            const SectionHeader(title: '6. Promo Code (Optional)'),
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

            // Summary Card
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
                    '${selectedPet.name} · ${selectedPackage.name} (${activeSize.label})\n'
                    '${_dateIndex != null ? _dates[_dateIndex!] : 'Select date'} at '
                    '${_slotIndex != null ? _slots[_slotIndex!] : 'Select time'} · '
                    '${_isHomeService ? 'Home Service' : 'In-Studio'}',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.78),
                    ),
                  ),
                  if (_discountAmount > 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Discount ($_appliedPromoCode): -${AppConstants.currencySymbol}${_discountAmount.toStringAsFixed(0)}',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: AppColors.brassLight,
                      ),
                    ),
                  ],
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
                    onPressed: () => _submitBooking(
                      selectedPet: selectedPet,
                      selectedPackage: selectedPackage,
                      activeSize: activeSize,
                      basePrice: basePrice,
                      total: total,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _ConfirmLine extends StatelessWidget {
  const _ConfirmLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: context.textTheme.labelMedium?.copyWith(
                color: context.groomColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
