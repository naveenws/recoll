import '../../core/constants/app_constants.dart';

class ItemModel {
  final String id;
  final String name;
  final ItemCategory category;
  final String locationId;
  final String locationName; // Computed / Joined for easy rendering
  final String? imagePath;
  final String? notes;
  final DateTime? reminderTime;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.locationId,
    this.locationName = '',
    this.imagePath,
    this.notes,
    this.reminderTime,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  ItemModel copyWith({
    String? id,
    String? name,
    ItemCategory? category,
    String? locationId,
    String? locationName,
    String? imagePath,
    String? notes,
    DateTime? reminderTime,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      imagePath: imagePath ?? this.imagePath,
      notes: notes ?? this.notes,
      reminderTime: reminderTime ?? this.reminderTime,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category.label,
      'location_id': locationId,
      'image_path': imagePath,
      'notes': notes,
      'reminder_time': reminderTime?.toIso8601String(),
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map, {String locationName = ''}) {
    return ItemModel(
      id: map['id'] as String,
      name: map['name'] as String,
      category: ItemCategory.fromString(map['category'] as String),
      locationId: map['location_id'] as String,
      locationName: map['location_name'] != null
          ? (map['location_name'] as String)
          : locationName,
      imagePath: map['image_path'] as String?,
      notes: map['notes'] as String?,
      reminderTime: map['reminder_time'] != null
          ? DateTime.tryParse(map['reminder_time'] as String)
          : null,
      isFavorite: (map['is_favorite'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
