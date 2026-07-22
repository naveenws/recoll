class LocationModel {
  final String id;
  final String name;
  final bool isFavorite;
  final DateTime createdAt;
  final int itemCount;

  const LocationModel({
    required this.id,
    required this.name,
    this.isFavorite = false,
    required this.createdAt,
    this.itemCount = 0,
  });

  LocationModel copyWith({
    String? id,
    String? name,
    bool? isFavorite,
    DateTime? createdAt,
    int? itemCount,
  }) {
    return LocationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory LocationModel.fromMap(Map<String, dynamic> map, {int itemCount = 0}) {
    return LocationModel(
      id: map['id'] as String,
      name: map['name'] as String,
      isFavorite: (map['is_favorite'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      itemCount: map['item_count'] != null
          ? (map['item_count'] as int)
          : itemCount,
    );
  }
}
