import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/validator.dart';
import '../../domain/models/location_model.dart';
import '../providers/location_provider.dart';

class CreateLocationDialog extends ConsumerStatefulWidget {
  final String? initialName;
  final String? locationIdToEdit;

  const CreateLocationDialog({
    super.key,
    this.initialName,
    this.locationIdToEdit,
  });

  static Future<LocationModel?> show(
    BuildContext context, {
    String? initialName,
    String? locationIdToEdit,
  }) {
    return showDialog<LocationModel?>(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateLocationDialog(
        initialName: initialName,
        locationIdToEdit: locationIdToEdit,
      ),
    );
  }

  @override
  ConsumerState<CreateLocationDialog> createState() => _CreateLocationDialogState();
}

class _CreateLocationDialogState extends ConsumerState<CreateLocationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;

    final locationState = ref.read(locationProvider);
    final existingNames = locationState.locations.map((l) => l.name).toList();

    final validationError = Validator.validateLocationName(
      _nameController.text,
      existingNames,
      currentName: widget.initialName,
    );

    if (validationError != null) {
      setState(() {
        _errorMessage = validationError;
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      if (widget.locationIdToEdit != null) {
        await ref
            .read(locationProvider.notifier)
            .renameLocation(widget.locationIdToEdit!, _nameController.text);
        if (mounted) {
          final updated = locationState.locations.firstWhere(
            (l) => l.id == widget.locationIdToEdit,
          );
          Navigator.of(context).pop(updated);
        }
      } else {
        final newLoc = await ref
            .read(locationProvider.notifier)
            .createLocation(_nameController.text);
        if (mounted) {
          Navigator.of(context).pop(newLoc);
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.locationIdToEdit != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Rename Storage Location' : 'Create Storage Location',
        style: theme.textTheme.titleLarge,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Specify the place where you store items (e.g. Bedroom Cupboard, Study Drawer, Office Bag).',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Location Name',
                  hintText: 'e.g. Bedroom Cupboard',
                  prefixIcon: const Icon(Icons.meeting_room_outlined),
                  errorText: _errorMessage,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Location name cannot be empty.';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _handleSave(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _handleSave,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(isEditing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}
