import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/models/item_model.dart';
import '../../domain/models/location_model.dart';
import '../providers/item_provider.dart';
import '../providers/location_provider.dart';
import 'create_location_dialog.dart';

class MoveItemDialog extends ConsumerStatefulWidget {
  final ItemModel item;

  const MoveItemDialog({super.key, required this.item});

  static Future<bool?> show(BuildContext context, ItemModel item) {
    return showDialog<bool>(
      context: context,
      builder: (context) => MoveItemDialog(item: item),
    );
  }

  @override
  ConsumerState<MoveItemDialog> createState() => _MoveItemDialogState();
}

class _MoveItemDialogState extends ConsumerState<MoveItemDialog> {
  LocationModel? _selectedLocation;
  final _notesController = TextEditingController();
  bool _isMoving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final locations = ref.read(locationProvider).locations;
    if (locations.isNotEmpty) {
      final currentLocs = locations.where((l) => l.id == widget.item.locationId);
      if (currentLocs.isNotEmpty) {
        _selectedLocation = currentLocs.first;
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleMove() async {
    if (_selectedLocation == null) {
      setState(() {
        _error = 'Please choose a destination location.';
      });
      return;
    }

    if (_selectedLocation!.id == widget.item.locationId) {
      setState(() {
        _error = 'Item is already in this location.';
      });
      return;
    }

    setState(() {
      _isMoving = true;
      _error = null;
    });

    try {
      await ref.read(itemProvider.notifier).moveItem(
            itemId: widget.item.id,
            newLocationId: _selectedLocation!.id,
            newLocationName: _selectedLocation!.name,
            notes: _notesController.text.trim().isNotEmpty
                ? _notesController.text.trim()
                : null,
          );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isMoving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locations = ref.watch(locationProvider).locations;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.drive_file_move_outlined, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Move "${widget.item.name}"',
              style: theme.textTheme.titleLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Location: ',
              style: theme.textTheme.bodySmall,
            ),
            Container(
              margin: const EdgeInsets.only(top: 4, bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.place, size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    widget.item.locationName.isNotEmpty
                        ? widget.item.locationName
                        : 'Unassigned',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select New Location',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final newLoc = await CreateLocationDialog.show(context);
                    if (newLoc != null) {
                      setState(() {
                        _selectedLocation = newLoc;
                      });
                    }
                  },
                  child: const Text('+ Create Location'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<LocationModel>(
              initialValue: _selectedLocation,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: 'Select Location',
                prefixIcon: const Icon(Icons.location_searching),
                errorText: _error,
              ),
              items: locations.map((loc) {
                return DropdownMenuItem<LocationModel>(
                  value: loc,
                  child: Text(loc.name),
                );
              }).toList(),
              onChanged: (loc) {
                setState(() {
                  _selectedLocation = loc;
                  _error = null;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Reason / Note (Optional)',
                hintText: 'e.g. Relocated to study table for temporary work',
                prefixIcon: Icon(Icons.note_alt_outlined),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isMoving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isMoving ? null : _handleSaveMove,
          child: _isMoving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Confirm Move'),
        ),
      ],
    );
  }

  void _handleSaveMove() {
    _handleMove();
  }
}
