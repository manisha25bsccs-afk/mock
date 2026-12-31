import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/mock_groomers_data.dart';
import '../widgets/groomer_card.dart';

/// Directory of GroomGo pet grooming specialists with search, availability
/// filtering, and clear sample-data disclosure.
class GroomersScreen extends StatefulWidget {
  const GroomersScreen({super.key});

  @override
  State<GroomersScreen> createState() => _GroomersScreenState();
}

class _GroomersScreenState extends State<GroomersScreen> {
  String _searchQuery = '';
  bool _availableTodayOnly = false;

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = MockGroomersData.sampleGroomers.where((g) {
      if (_availableTodayOnly && !g.isAvailableToday) return false;
      if (query.isEmpty) return true;
      return g.name.toLowerCase().contains(query) ||
          g.role.toLowerCase().contains(query) ||
          g.location.toLowerCase().contains(query) ||
          g.specialties.any((s) => s.toLowerCase().contains(query));
    }).toList();

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Groomer Profiles',
          subtitle: '${filtered.length} sample specialists',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
          ),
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
                  const SampleDataBanner(
                    message: MockGroomersData.sampleDisclaimer,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppSearchBar(
                    hint: 'Search name, specialty, area...',
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: Text(
                          'All (${MockGroomersData.sampleGroomers.length})',
                        ),
                        selected: !_availableTodayOnly,
                        onSelected: (_) =>
                            setState(() => _availableTodayOnly = false),
                      ),
                      ChoiceChip(
                        label: const Text('Available Today'),
                        selected: _availableTodayOnly,
                        onSelected: (_) =>
                            setState(() => _availableTodayOnly = true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.person_search_rounded,
                      title: 'No matching groomers',
                      message:
                          'Try clearing the search query or viewing all specialists.',
                      actionLabel: 'Show All',
                      onActionTap: () => setState(() {
                        _searchQuery = '';
                        _availableTodayOnly = false;
                      }),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.pagePadding),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final groomer = filtered[index];
                        return GroomerCard(
                          groomer: groomer,
                          onTap: () => context.push('/groomers/${groomer.id}'),
                          onBookTap: () => context.go('/schedule'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
