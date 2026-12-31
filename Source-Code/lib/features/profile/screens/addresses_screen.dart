import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/saved_address.dart';
import '../controllers/addresses_controller.dart';

/// Address management screen for adding, editing, deleting, and defaulting
/// home grooming service addresses.
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref, {
    SavedAddress? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddressEditorSheet(
        existing: existing,
        onSave: (draft) {
          final notifier = ref.read(addressesProvider.notifier);
          if (existing != null) {
            notifier.updateAddress(draft);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Updated "${draft.label}".')),
            );
          } else {
            notifier.addAddress(
              label: draft.label,
              street: draft.street,
              landmark: draft.landmark,
              city: draft.city,
              pincode: draft.pincode,
              makeDefault: draft.isDefault,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Added "${draft.label}".')),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);
    final controller = ref.read(addressesProvider.notifier);
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Saved Addresses',
          subtitle: '${addresses.length} addresses',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/profile'),
          ),
          actions: [
            IconButton(
              tooltip: 'Add address',
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _openEditor(context, ref),
            ),
          ],
        ),
        body: addresses.isEmpty
            ? EmptyStateView(
                icon: Icons.location_off_outlined,
                title: 'No saved addresses',
                message:
                    'Add your home or office address for quicker doorstep booking.',
                actionLabel: 'Add Address',
                onActionTap: () => _openEditor(context, ref),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                itemCount: addresses.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  if (index == addresses.length) {
                    return AppButton(
                      label: 'Add New Address',
                      variant: AppButtonVariant.outlined,
                      leadingIcon: Icons.add_location_alt_outlined,
                      isFullWidth: true,
                      onPressed: () => _openEditor(context, ref),
                    );
                  }
                  final addr = addresses[index];
                  return AppCard(
                    variant: addr.isDefault
                        ? AppCardVariant.elevated
                        : AppCardVariant.outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: colors.accent,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              addr.label,
                              style: context.textTheme.titleMedium,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            if (addr.isDefault)
                              const StatusPill(
                                label: 'DEFAULT',
                                tone: StatusTone.success,
                              ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Edit ${addr.label}',
                              icon: const Icon(Icons.edit_outlined, size: 19),
                              onPressed: () =>
                                  _openEditor(context, ref, existing: addr),
                            ),
                            IconButton(
                              tooltip: 'Delete ${addr.label}',
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: colors.error,
                              ),
                              onPressed: () {
                                controller.removeAddress(addr.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Removed "${addr.label}".'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          addr.formatted,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        if (!addr.isDefault) ...[
                          const SizedBox(height: AppSpacing.sm),
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () => controller.setDefault(addr.id),
                            child: const Text('Set as Default'),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _AddressEditorSheet extends StatefulWidget {
  const _AddressEditorSheet({this.existing, required this.onSave});

  final SavedAddress? existing;
  final ValueChanged<SavedAddress> onSave;

  @override
  State<_AddressEditorSheet> createState() => _AddressEditorSheetState();
}

class _AddressEditorSheetState extends State<_AddressEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _pinCtrl;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _labelCtrl = TextEditingController(text: e?.label ?? 'Home');
    _streetCtrl = TextEditingController(text: e?.street ?? '');
    _landmarkCtrl = TextEditingController(text: e?.landmark ?? '');
    _cityCtrl = TextEditingController(text: e?.city ?? 'Bengaluru');
    _pinCtrl = TextEditingController(text: e?.pincode ?? '');
    _isDefault = e?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _streetCtrl.dispose();
    _landmarkCtrl.dispose();
    _cityCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? 'Add Address' : 'Edit Address',
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Label',
                hint: 'Home / Office',
                controller: _labelCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Street / Flat / Building',
                hint: 'Flat 402, Palm Grove Residency',
                controller: _streetCtrl,
                maxLines: 2,
                validator: (v) => (v == null || v.trim().length < 6)
                    ? 'Enter complete address'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Landmark (Optional)',
                hint: 'Near Metro / Park',
                controller: _landmarkCtrl,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'City',
                      controller: _cityCtrl,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppTextField(
                      label: 'Pincode',
                      hint: '560038',
                      controller: _pinCtrl,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final digits =
                            (v ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.length != 6) return '6 digits';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Set as default address'),
                value: _isDefault,
                onChanged: (v) => setState(() => _isDefault = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: widget.existing == null ? 'Save Address' : 'Update Address',
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  widget.onSave(
                    SavedAddress(
                      id: widget.existing?.id ?? '',
                      label: _labelCtrl.text.trim(),
                      street: _streetCtrl.text.trim(),
                      landmark: _landmarkCtrl.text.trim(),
                      city: _cityCtrl.text.trim(),
                      pincode: _pinCtrl.text.trim(),
                      isDefault: _isDefault,
                    ),
                  );
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
