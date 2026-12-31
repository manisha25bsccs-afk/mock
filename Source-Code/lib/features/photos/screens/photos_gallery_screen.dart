import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/mock_grooming_photos_data.dart';
import '../../groomers/widgets/groomer_card.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/grooming_photos_controller.dart';
import '../widgets/before_after_slider.dart';

/// Gallery of all before-and-after grooming transformations filterable by pet.
class PhotosGalleryScreen extends ConsumerStatefulWidget {
  const PhotosGalleryScreen({super.key, this.initialPetId});

  final String? initialPetId;

  @override
  ConsumerState<PhotosGalleryScreen> createState() =>
      _PhotosGalleryScreenState();
}

class _PhotosGalleryScreenState extends ConsumerState<PhotosGalleryScreen> {
  String? _selectedPetId;

  @override
  void initState() {
    super.initState();
    _selectedPetId = widget.initialPetId;
  }

  @override
  Widget build(BuildContext context) {
    final allSets = ref.watch(groomingPhotosProvider);
    final pets = ref.watch(homeControllerProvider).pets;
    final filtered = _selectedPetId == null
        ? allSets
        : allSets.where((p) => p.petId == _selectedPetId).toList();
    final hasSamples = filtered.any((p) => p.isSampleData);

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Grooming Photos',
          subtitle: '${filtered.length} before & after sets',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
          ),
          actions: [
            IconButton(
              tooltip: 'Upload photos',
              icon: const Icon(Icons.add_a_photo_outlined),
              onPressed: () => context.push(
                _selectedPetId == null
                    ? '/photos/upload'
                    : '/photos/upload?petId=$_selectedPetId',
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.lg,
                AppSpacing.pagePadding,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasSamples) ...[
                    const SampleDataBanner(
                      message: MockGroomingPhotosData.sampleDisclaimer,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: ChoiceChip(
                            label: Text('All (${allSets.length})'),
                            selected: _selectedPetId == null,
                            onSelected: (_) =>
                                setState(() => _selectedPetId = null),
                          ),
                        ),
                        for (final pet in pets)
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.sm),
                            child: ChoiceChip(
                              label: Text(pet.name),
                              selected: _selectedPetId == pet.id,
                              onSelected: (_) =>
                                  setState(() => _selectedPetId = pet.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.photo_library_outlined,
                      title: 'No grooming photos yet',
                      message:
                          'Upload a before-and-after pair to track your pet’s transformation.',
                      actionLabel: 'Upload Photos',
                      onActionTap: () => context.push(
                        _selectedPetId == null
                            ? '/photos/upload'
                            : '/photos/upload?petId=$_selectedPetId',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.pagePadding),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final set = filtered[index];
                        return PhotoSetCard(
                          photoSet: set,
                          onTap: () => context.push('/photos/${set.id}'),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(
            _selectedPetId == null
                ? '/photos/upload'
                : '/photos/upload?petId=$_selectedPetId',
          ),
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Upload'),
        ),
      ),
    );
  }
}
