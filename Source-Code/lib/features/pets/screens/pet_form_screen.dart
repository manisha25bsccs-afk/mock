import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/pet_breeds.dart';
import '../../../models/pet.dart';
import '../../home/controllers/home_controller.dart';
import '../widgets/pet_avatar.dart';

/// Full-screen Create / Edit Pet profile form supporting dogs, cats, breeds,
/// age, weight, gender, notes, accent color, and uploaded profile photo.
class PetFormScreen extends ConsumerStatefulWidget {
  const PetFormScreen({super.key, this.petId});

  /// Null for creating a new pet; non-null when editing an existing pet.
  final String? petId;

  bool get isEditing => petId != null;

  @override
  ConsumerState<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends ConsumerState<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _customBreedCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _picker = ImagePicker();

  Pet? _existingPet;
  PetSpecies _species = PetSpecies.dog;
  PetGender _gender = PetGender.male;
  String _selectedBreed = PetCatalog.dogBreeds.first;
  int _accentColorHex = PetCatalog.accentColors.first;
  String? _photoBase64;
  Uint8List? _photoBytes;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      final pet = ref.read(homeControllerProvider).petById(widget.petId!);
      if (pet != null) {
        _existingPet = pet;
        _nameCtrl.text = pet.name;
        _species = pet.species;
        _gender = pet.gender;
        _ageCtrl.text = pet.ageLabel;
        _weightCtrl.text = pet.weightKg.toStringAsFixed(1);
        _notesCtrl.text = pet.notes;
        _accentColorHex = pet.accentColorHex;
        _photoBase64 = pet.photoBase64;
        _photoBytes = pet.photoBytes;

        final breeds = PetCatalog.breedsFor(pet.species);
        if (breeds.contains(pet.breed)) {
          _selectedBreed = pet.breed;
        } else {
          _selectedBreed = 'Other';
          _customBreedCtrl.text = pet.breed;
        }
      }
    } else {
      _ageCtrl.text = '2 yrs';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _customBreedCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _onSpeciesChanged(PetSpecies next) {
    if (next == _species) return;
    setState(() {
      _species = next;
      _selectedBreed = PetCatalog.breedsFor(next).first;
    });
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoBase64 = base64Encode(bytes);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open photo picker on this device.'),
        ),
      );
    }
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    final resolvedBreed = _selectedBreed == 'Other'
        ? _customBreedCtrl.text.trim()
        : _selectedBreed;
    final weight = double.parse(_weightCtrl.text.trim());
    final controller = ref.read(homeControllerProvider.notifier);

    if (_existingPet != null) {
      controller.updatePet(
        _existingPet!.copyWith(
          name: _nameCtrl.text.trim(),
          species: _species,
          breed: resolvedBreed,
          ageLabel: _ageCtrl.text.trim(),
          weightKg: weight,
          gender: _gender,
          accentColorHex: _accentColorHex,
          photoBase64: _photoBase64,
          clearPhoto: _photoBase64 == null,
          notes: _notesCtrl.text.trim(),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated ${_nameCtrl.text.trim()}!')),
      );
    } else {
      controller.addPet(
        name: _nameCtrl.text,
        species: _species,
        breed: resolvedBreed,
        ageLabel: _ageCtrl.text,
        weightKg: weight,
        gender: _gender,
        accentColorHex: _accentColorHex,
        photoBase64: _photoBase64,
        notes: _notesCtrl.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_nameCtrl.text.trim()} added to My Pets!')),
      );
    }

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pets');
    }
  }

  Future<void> _confirmDelete() async {
    final pet = _existingPet;
    if (pet == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Remove ${pet.name}?'),
        content: const Text(
          'This removes the pet profile from My Pets. Existing booking history is preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          AppButton(
            label: 'Delete',
            variant: AppButtonVariant.destructive,
            size: AppButtonSize.small,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      ref.read(homeControllerProvider.notifier).removePet(pet.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed ${pet.name}.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/pets');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final breeds = PetCatalog.breedsFor(_species);
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: widget.isEditing ? 'Edit Pet' : 'Add Pet',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/pets');
              }
            },
          ),
          actions: [
            if (_existingPet != null)
              IconButton(
                tooltip: 'Delete pet',
                icon: Icon(Icons.delete_outline_rounded, color: colors.error),
                onPressed: _confirmDelete,
              ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PetPhotoPicker(
                    name: _nameCtrl.text.isEmpty ? 'P' : _nameCtrl.text,
                    accentColorHex: _accentColorHex,
                    photoBytes: _photoBytes,
                    onPickPhoto: _pickPhoto,
                    onRemovePhoto: () => setState(() {
                      _photoBytes = null;
                      _photoBase64 = null;
                    }),
                    onSelectColor: (hex) =>
                        setState(() => _accentColorHex = hex),
                    colorOptions: PetCatalog.accentColors,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  Text(
                    'Species',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  AppSegmentedTabs(
                    labels: const ['Dog', 'Cat'],
                    selectedIndex: _species == PetSpecies.dog ? 0 : 1,
                    onChanged: (i) => _onSpeciesChanged(
                      i == 0 ? PetSpecies.dog : PetSpecies.cat,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppTextField(
                    label: 'Pet Name',
                    hint: 'e.g., Coco',
                    controller: _nameCtrl,
                    prefixIcon: Icons.pets_rounded,
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) return 'Please enter your pet name';
                      if (trimmed.length < 2) {
                        return 'Name must be at least 2 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    'Breed',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  DropdownButtonFormField<String>(
                    initialValue: breeds.contains(_selectedBreed)
                        ? _selectedBreed
                        : breeds.first,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.badge_outlined, size: 19),
                    ),
                    items: [
                      for (final breed in breeds)
                        DropdownMenuItem(value: breed, child: Text(breed)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedBreed = value);
                    },
                  ),
                  if (_selectedBreed == 'Other') ...[
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Custom Breed',
                      hint: 'Enter breed name',
                      controller: _customBreedCtrl,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Enter custom breed'
                              : null,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    'Gender',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  AppSegmentedTabs(
                    labels: const ['Male', 'Female', 'Other'],
                    selectedIndex: switch (_gender) {
                      PetGender.male => 0,
                      PetGender.female => 1,
                      PetGender.unknown => 2,
                    },
                    onChanged: (i) => setState(() {
                      _gender = switch (i) {
                        0 => PetGender.male,
                        1 => PetGender.female,
                        _ => PetGender.unknown,
                      };
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Age',
                          hint: 'e.g., 2 yrs',
                          controller: _ageCtrl,
                          prefixIcon: Icons.cake_outlined,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter age'
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          label: 'Weight (kg)',
                          hint: 'e.g., 10.5',
                          controller: _weightCtrl,
                          prefixIcon: Icons.monitor_weight_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed <= 0 || parsed > 120) {
                              return 'Enter valid kg';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppTextField(
                    label: 'Grooming & Health Notes (Optional)',
                    hint: 'Allergies, sensitive skin, coat preferences...',
                    controller: _notesCtrl,
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  AppButton(
                    label: widget.isEditing ? 'Save Changes' : 'Save Pet',
                    isFullWidth: true,
                    size: AppButtonSize.large,
                    onPressed: _save,
                  ),
                  if (_existingPet != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: 'Delete Pet Profile',
                      variant: AppButtonVariant.ghost,
                      isFullWidth: true,
                      onPressed: _confirmDelete,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
