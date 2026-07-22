import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/image_storage_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/models/item_model.dart';
import '../../../domain/models/location_model.dart';
import '../../providers/item_provider.dart';
import '../../providers/location_provider.dart';
import '../../widgets/location_dropdown_menu.dart';

class AddEditItemScreen extends ConsumerStatefulWidget {
  final String? itemIdToEdit;

  const AddEditItemScreen({
    super.key,
    this.itemIdToEdit,
  });

  @override
  ConsumerState<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends ConsumerState<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _notesController;

  ItemCategory _selectedCategory = ItemCategory.documents;
  LocationModel? _selectedLocation;
  File? _selectedImageFile;
  String? _existingImagePath;
  DateTime? _reminderTime;

  bool _isSaving = false;
  String? _locationError;
  ItemModel? _itemToEdit;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _notesController = TextEditingController();

    if (widget.itemIdToEdit != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadExistingItem();
      });
    }
  }

  void _loadExistingItem() {
    final itemState = ref.read(itemProvider);
    final items = itemState.items.where((i) => i.id == widget.itemIdToEdit);
    if (items.isNotEmpty) {
      final item = items.first;
      _itemToEdit = item;
      _nameController.text = item.name;
      _notesController.text = item.notes ?? '';
      _selectedCategory = item.category;
      _existingImagePath = item.imagePath;
      if (item.imagePath != null) {
        _selectedImageFile = File(item.imagePath!);
      }
      _reminderTime = item.reminderTime;

      final locations = ref.read(locationProvider).locations;
      final locs = locations.where((l) => l.id == item.locationId);
      if (locs.isNotEmpty) {
        _selectedLocation = locs.first;
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  Future<void> _selectReminderDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _reminderTime ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: _reminderTime != null
            ? TimeOfDay.fromDateTime(_reminderTime!)
            : const TimeOfDay(hour: 9, minute: 0),
      );

      if (time != null) {
        setState(() {
          _reminderTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _handleSave() async {
    setState(() {
      _locationError = null;
    });

    if (!_formKey.currentState!.validate()) return;

    if (_selectedLocation == null) {
      setState(() {
        _locationError = 'Please choose storage location.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      String? savedImagePath = _existingImagePath;

      if (_selectedImageFile != null &&
          (_existingImagePath == null ||
              _selectedImageFile!.path != _existingImagePath)) {
        savedImagePath =
            await ImageStorageService.instance.saveImage(_selectedImageFile!);
      }

      if (_itemToEdit != null) {
        final updated = _itemToEdit!.copyWith(
          name: _nameController.text.trim(),
          category: _selectedCategory,
          locationId: _selectedLocation!.id,
          locationName: _selectedLocation!.name,
          imagePath: savedImagePath,
          notes: _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
          reminderTime: _reminderTime,
        );

        await ref.read(itemProvider.notifier).updateItem(updated);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Updated "${updated.name}" successfully')),
          );
          context.pop();
        }
      } else {
        final newItem = await ref.read(itemProvider.notifier).addItem(
              name: _nameController.text.trim(),
              category: _selectedCategory,
              locationId: _selectedLocation!.id,
              locationName: _selectedLocation!.name,
              imagePath: savedImagePath,
              notes: _notesController.text.trim().isNotEmpty
                  ? _notesController.text.trim()
                  : null,
              reminderTime: _reminderTime,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Stored "${newItem.name}" successfully')),
          );
          context.pop();
        }
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving item: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.itemIdToEdit != null;

    final hasImage = _selectedImageFile != null && _selectedImageFile!.existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Item' : 'Add Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Item Photo',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  _showPhotoOptionsModal(context);
                },
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                    image: hasImage
                        ? DecorationImage(
                            image: FileImage(_selectedImageFile!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: !hasImage
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_a_photo_outlined,
                              size: 40,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to take photo or choose from gallery',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        )
                      : Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.white),
                                onPressed: () {
                                  setState(() {
                                    _selectedImageFile = null;
                                    _existingImagePath = null;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  hintText: 'e.g. Passport, Watch, Laptop Charger',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter item name.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              Text(
                'Category *',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  return DropdownMenu<ItemCategory>(
                    width: constraints.maxWidth,
                    initialSelection: _selectedCategory,
                    leadingIcon: Icon(_selectedCategory.icon, color: AppColors.primary),
                    dropdownMenuEntries: ItemCategory.values.map((cat) {
                      return DropdownMenuEntry<ItemCategory>(
                        value: cat,
                        label: cat.label,
                        leadingIcon: Icon(cat.icon, color: AppColors.primary),
                      );
                    }).toList(),
                    onSelected: (ItemCategory? val) {
                      if (val != null) {
                        setState(() {
                          _selectedCategory = val;
                        });
                      }
                    },
                  );
                },
              ),

              const SizedBox(height: 20),

              LocationDropdownMenu(
                selectedLocation: _selectedLocation,
                errorText: _locationError,
                onLocationSelected: (loc) {
                  setState(() {
                    _selectedLocation = loc;
                    _locationError = null;
                  });
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'e.g. Inside black leather pouch, second shelf',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined,
                        color: AppColors.warning),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reminder (Optional)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _reminderTime != null
                                ? DateFormatter.formatFull(_reminderTime!)
                                : 'No reminder scheduled',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (_reminderTime != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          setState(() {
                            _reminderTime = null;
                          });
                        },
                      ),
                    TextButton(
                      onPressed: _selectReminderDateTime,
                      child: Text(_reminderTime == null ? 'Set Time' : 'Change'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _handleSave,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isSaving
                        ? 'Saving Item...'
                        : (isEditing ? 'Save Changes' : 'Save Item'),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showPhotoOptionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                title: const Text('Take Photo with Camera'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
