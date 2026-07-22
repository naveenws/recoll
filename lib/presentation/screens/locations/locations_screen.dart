import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/location_provider.dart';
import '../../widgets/create_location_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/location_card.dart';

class LocationsScreen extends ConsumerWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationState = ref.watch(locationProvider);
    final locationNotifier = ref.read(locationProvider.notifier);

    final filteredLocations = locationState.filteredAndSortedLocations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Storage Locations'),
        actions: [
          PopupMenuButton<LocationSortMode>(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Sort Locations',
            onSelected: (mode) {
              locationNotifier.setSortMode(mode);
            },
            itemBuilder: (context) => LocationSortMode.values.map((mode) {
              return PopupMenuItem<LocationSortMode>(
                value: mode,
                child: Row(
                  children: [
                    Icon(
                      locationState.sortMode == mode
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(mode.label),
                  ],
                ),
              );
            }).toList(),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Create Location',
            onPressed: () async {
              await CreateLocationDialog.show(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search locations (e.g. Bedroom, Drawer)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: locationState.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => locationNotifier.setSearchQuery(''),
                      )
                    : null,
              ),
              onChanged: (query) => locationNotifier.setSearchQuery(query),
            ),
          ),

          // Locations List
          Expanded(
            child: locationState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredLocations.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.meeting_room_outlined,
                        title: 'No Locations Yet',
                        description: locationState.searchQuery.isNotEmpty
                            ? 'No location found matching "${locationState.searchQuery}"'
                            : 'Create storage locations like "Bedroom Cupboard", "Study Drawer", etc.',
                        buttonLabel: '+ Create New Location',
                        onButtonPressed: () async {
                          await CreateLocationDialog.show(context);
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredLocations.length,
                        itemBuilder: (context, index) {
                          return LocationCard(
                            location: filteredLocations[index],
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
