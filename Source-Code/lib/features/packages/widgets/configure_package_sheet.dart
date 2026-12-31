import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_package.dart';

/// Modal sheet to configure a package's base price, duration, and description.
Future<void> showConfigurePackageSheet(
  BuildContext context, {
  required GroomingPackage package,
  required void Function({
    required double basePrice,
    required int durationMinutes,
    required String description,
  }) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ConfigurePackageSheetContent(
      package: package,
      onSave: onSave,
    ),
  );
}

class _ConfigurePackageSheetContent extends StatefulWidget {
  const _ConfigurePackageSheetContent({
    required this.package,
    required this.onSave,
  });

  final GroomingPackage package;
  final void Function({
    required double basePrice,
    required int durationMinutes,
    required String description,
  }) onSave;

  @override
  State<_ConfigurePackageSheetContent> createState() =>
      _ConfigurePackageSheetContentState();
}

class _ConfigurePackageSheetContentState
    extends State<_ConfigurePackageSheetContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _descCtrl;

  @override
  void initState() {
    super.initState();
    _priceCtrl =
        TextEditingController(text: widget.package.basePrice.toStringAsFixed(0));
    _durationCtrl =
        TextEditingController(text: '${widget.package.durationMinutes}');
    _descCtrl = TextEditingController(text: widget.package.description);
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parsedPrice =
        double.tryParse(_priceCtrl.text.trim()) ?? widget.package.basePrice;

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
                'Configure ${widget.package.name}',
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Customize base pricing (Small size tier) and package details.',
                style: context.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Base Price (${AppConstants.currencySymbol})',
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.payments_outlined,
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final val = double.tryParse(v?.trim() ?? '');
                        if (val == null || val <= 0 || val > 50000) {
                          return 'Enter valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppTextField(
                      label: 'Duration (min)',
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.schedule_rounded,
                      validator: (v) {
                        final val = int.tryParse(v?.trim() ?? '');
                        if (val == null || val < 10 || val > 300) {
                          return '10–300 min';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                variant: AppCardVariant.muted,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Size Pricing Preview',
                      style: context.textTheme.labelMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final size in PetSize.values)
                          StatusPill(
                            label:
                                '${size.label}: ${AppConstants.currencySymbol}${(parsedPrice + size.surcharge).toInt()}',
                            tone: StatusTone.neutral,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Description',
                controller: _descCtrl,
                maxLines: 3,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter description' : null,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Save Configuration',
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  widget.onSave(
                    basePrice: double.parse(_priceCtrl.text.trim()),
                    durationMinutes: int.parse(_durationCtrl.text.trim()),
                    description: _descCtrl.text,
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
