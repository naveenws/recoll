import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../domain/models/location_model.dart';
import '../../providers/item_provider.dart';
import '../../providers/location_provider.dart';
import '../../widgets/create_location_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/item_card.dart';

class LocationItemsScreen extends ConsumerWidget {
  final LocationModel location;

  const LocationItemsScreen({super.key, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemState = ref.watch(itemProvider);
    final locationState = ref.watch(locationProvider);

    // Watch updated location state if renamed/favorited
    final currentLocList =
        locationState.locations.where((l) => l.id == location.id);
    final currentLoc = currentLocList.isNotEmpty ? currentLocList.first : location;

    final itemsInLocation =
        itemState.items.where((i) => i.locationId == currentLoc.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(currentLoc.name),
            Text(
              '${itemsInLocation.length} items stored',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              currentLoc.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: currentLoc.isFavorite ? AppColors.warning : null,
            ),
            onPressed: () {
              ref.read(locationProvider.notifier).toggleFavorite(currentLoc.id);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'rename') {
                await CreateLocationDialog.show(
                  context,
                  initialName: currentLoc.name,
                  locationIdToEdit: currentLoc.id,
                );
              } else if (value == 'delete') {
                _confirmDelete(context, ref, currentLoc);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Rename Location'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Delete Location', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: itemsInLocation.isEmpty
          ? EmptyStateWidget(
              icon: Icons.meeting_room_outlined,
              title: 'Location Empty',
              description: 'No belongings stored in "${currentLoc.name}" yet.',
              buttonLabel: 'Add Item to ${currentLoc.name}',
              onButtonPressed: () {
                context.push(AppRoutes.addItem);
              },
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: itemsInLocation.length,
              itemBuilder: (context, index) {
                return ItemCard(item: itemsInLocation[index]);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(AppRoutes.addItem);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Item Here'),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, LocationModel loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Location'),
        content: Text('Are you sure you want to delete "${loc.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(locationProvider.notifier).deleteLocation(loc.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Deleted "${loc.name}"')),
                );
                context.pop();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
