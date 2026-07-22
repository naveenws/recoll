import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/models/location_model.dart';
import '../providers/location_provider.dart';
import 'create_location_dialog.dart';

class LocationDropdownMenu extends ConsumerWidget {
  final LocationModel? selectedLocation;
  final ValueChanged<LocationModel?> onLocationSelected;
  final String? errorText;

  const LocationDropdownMenu({
    super.key,
    required this.selectedLocation,
    required this.onLocationSelected,
    this.errorText,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationState = ref.watch(locationProvider);
    final theme = Theme.of(context);
    final locations = locationState.locations;

    final controller = TextEditingController(
      text: selectedLocation?.name ?? '',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Storage Location *',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                final newLoc = await CreateLocationDialog.show(context);
                if (newLoc != null) {
                  onLocationSelected(newLoc);
                }
              },
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('+ Create New Location'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                foregroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (locations.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: errorText != null ? AppColors.error : theme.dividerColor,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No locations yet',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap below to create your first storage location',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final newLoc = await CreateLocationDialog.show(context);
                    if (newLoc != null) {
                      onLocationSelected(newLoc);
                    }
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Location'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              return DropdownMenu<LocationModel?>(
                width: width,
                controller: controller,
                enableSearch: true,
                requestFocusOnTap: true,
                hintText: 'Select or Search Storage Location',
                leadingIcon: const Icon(Icons.place_outlined),
                dropdownMenuEntries: [
                  ...locations.map((loc) {
                    return DropdownMenuEntry<LocationModel?>(
                      value: loc,
                      label: loc.name,
                      leadingIcon: Icon(
                        loc.isFavorite
                            ? Icons.star_rounded
                            : Icons.meeting_room_outlined,
                        color: loc.isFavorite ? AppColors.warning : null,
                      ),
                      trailingIcon: Text(
                        '${loc.itemCount} items',
                        style: theme.textTheme.bodySmall,
                      ),
                    );
                  }),
                  DropdownMenuEntry<LocationModel?>(
                    value: null,
                    label: '+ Create New Location',
                    leadingIcon: const Icon(Icons.add, color: AppColors.primary),
                    style: MenuItemButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ],
                onSelected: (LocationModel? value) async {
                  if (value == null) {
                    final newLoc = await CreateLocationDialog.show(context);
                    if (newLoc != null) {
                      onLocationSelected(newLoc);
                    }
                  } else {
                    onLocationSelected(value);
                  }
                },
              );
            },
          ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: Text(
              errorText!,
              style: TextStyle(
                color: theme.colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}
